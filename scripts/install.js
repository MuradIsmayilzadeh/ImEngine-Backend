#!/usr/bin/env node
// Plugin installer.
//   node scripts/install.js install <id|slug|--all> [--server URL] [--dir DIR]
//   node scripts/install.js uninstall <slug> [--dir DIR]
//   node scripts/install.js list [--dir DIR]
const fs = require("fs");
const path = require("path");
const { SLUG_RE, isSafePath, hashFiles } = require("../lib/bundle");

const DEFAULT_SERVER = "http://localhost:8000";
const DEFAULT_DIR = path.join(__dirname, "..", "installed-plugins");

const readInstalled = (dir) => {
  try {
    return JSON.parse(fs.readFileSync(path.join(dir, "installed.json"), "utf8"));
  } catch {
    return {};
  }
};

async function getJson(url) {
  const res = await fetch(url);
  if (!res.ok) throw new Error(`${url} -> HTTP ${res.status}`);
  return res.json();
}

// Validates a downloaded bundle and writes it under <dir>/<slug>. Throws on anything suspicious.
function writeBundle(bundle, dir) {
  if (!bundle || !SLUG_RE.test(bundle.slug || "")) throw new Error("Invalid plugin slug");
  if (!bundle.files || typeof bundle.files !== "object") throw new Error("Bundle has no files");
  for (const [name, content] of Object.entries(bundle.files)) {
    if (!isSafePath(name)) throw new Error(`Unsafe file path in bundle: ${name}`);
    if (typeof content !== "string") throw new Error(`File is not text: ${name}`);
  }
  if (!bundle.entry || !(bundle.entry in bundle.files)) throw new Error("Entry file missing from bundle");
  if (hashFiles(bundle.files) !== bundle.sha256) throw new Error(`Checksum mismatch for ${bundle.slug}`);

  const target = path.join(dir, bundle.slug);
  fs.rmSync(target, { recursive: true, force: true });
  for (const [name, content] of Object.entries(bundle.files)) {
    const file = path.join(target, ...name.split("/"));
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, content, "utf8");
  }
  const installed = readInstalled(dir);
  installed[bundle.slug] = { version: bundle.version, sha256: bundle.sha256, installedAt: new Date().toISOString() };
  fs.writeFileSync(path.join(dir, "installed.json"), JSON.stringify(installed, null, 2));
  return installed[bundle.slug];
}

async function install(target, { server = DEFAULT_SERVER, dir = DEFAULT_DIR } = {}) {
  fs.mkdirSync(dir, { recursive: true });
  let refs = [target];
  if (target === "--all") {
    const plugins = await getJson(`${server}/plugins`);
    refs = plugins.filter((p) => p.installable).map((p) => p.slug);
  }
  const results = [];
  for (const ref of refs) {
    const bundle = await getJson(`${server}/plugins/${encodeURIComponent(ref)}/package`);
    const info = writeBundle(bundle, dir);
    results.push({ slug: bundle.slug, version: info.version });
  }
  return results;
}

function uninstall(slug, { dir = DEFAULT_DIR } = {}) {
  if (!SLUG_RE.test(slug)) throw new Error("Invalid plugin slug");
  const installed = readInstalled(dir);
  if (!installed[slug]) throw new Error(`${slug} is not installed`);
  fs.rmSync(path.join(dir, slug), { recursive: true, force: true });
  delete installed[slug];
  fs.writeFileSync(path.join(dir, "installed.json"), JSON.stringify(installed, null, 2));
}

module.exports = { install, uninstall, writeBundle, readInstalled };

if (require.main === module) {
  const args = process.argv.slice(2);
  const opt = (flag, fallback) => {
    const i = args.indexOf(flag);
    if (i === -1) return fallback;
    const [, value] = args.splice(i, 2);
    return value;
  };
  const opts = { server: opt("--server", DEFAULT_SERVER), dir: path.resolve(opt("--dir", DEFAULT_DIR)) };
  const [cmd, target] = args;

  (async () => {
    if (cmd === "install" && target) {
      for (const r of await install(target, opts)) console.log(`installed ${r.slug}@${r.version}`);
    } else if (cmd === "uninstall" && target) {
      uninstall(target, opts);
      console.log(`removed ${target}`);
    } else if (cmd === "list") {
      const installed = readInstalled(opts.dir);
      for (const [slug, info] of Object.entries(installed)) console.log(`${slug}@${info.version}`);
      if (!Object.keys(installed).length) console.log("(nothing installed)");
    } else {
      console.error("usage: install.js install <id|slug|--all> | uninstall <slug> | list  [--server URL] [--dir DIR]");
      process.exit(1);
    }
  })().catch((err) => {
    console.error("error:", err.message);
    process.exit(1);
  });
}
