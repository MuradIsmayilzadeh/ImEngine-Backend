const crypto = require("crypto");
const fs = require("fs");
const path = require("path");

const SLUG_RE = /^[a-z0-9][a-z0-9-]{0,63}$/;
// Relative, forward-slash paths made of safe segments; no "..", no absolute paths.
const SAFE_PATH_RE = /^(?!\.{1,2}(\/|$))[A-Za-z0-9_.-]+(\/(?!\.{1,2}(\/|$))[A-Za-z0-9_.-]+)*$/;

const isSafePath = (p) => typeof p === "string" && SAFE_PATH_RE.test(p);

// Deterministic checksum over sorted file paths and contents.
function hashFiles(files) {
  const hash = crypto.createHash("sha256");
  for (const name of Object.keys(files).sort()) {
    hash.update(name).update("\0").update(files[name]).update("\0");
  }
  return hash.digest("hex");
}

function readTree(dir, prefix = "", out = {}) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const rel = prefix ? `${prefix}/${entry.name}` : entry.name;
    if (entry.isDirectory()) readTree(path.join(dir, entry.name), rel, out);
    else if (entry.isFile()) out[rel] = fs.readFileSync(path.join(dir, entry.name), "utf8");
  }
  return out;
}

// Build the installable bundle for packages/<slug>, or null if it doesn't exist.
function buildBundle(packagesDir, slug) {
  if (!SLUG_RE.test(slug)) return null;
  const dir = path.join(packagesDir, slug);
  const manifestPath = path.join(dir, "plugin.json");
  if (!fs.existsSync(manifestPath)) return null;
  const manifest = JSON.parse(fs.readFileSync(manifestPath, "utf8"));
  const files = readTree(dir);
  return {
    slug,
    name: manifest.name,
    version: manifest.version,
    entry: manifest.entry,
    files,
    sha256: hashFiles(files),
  };
}

module.exports = { SLUG_RE, isSafePath, hashFiles, buildBundle };
