// End-to-end plugin test: serve the registry, install every plugin through the real installer,
// then run each installed plugin in a sandboxed Lua 5.3 VM (fengari) against test/mock_engine.lua.
const fs = require("fs");
const os = require("os");
const path = require("path");
const { lua, lauxlib, lualib, to_luastring, to_jsstring } = require("fengari");

const app = require("../server");
const { install, uninstall, writeBundle, readInstalled } = require("../scripts/install");

const root = path.join(__dirname, "..");
let failures = 0;
const check = (ok, label, detail = "") => {
  console.log(`${ok ? "PASS" : "FAIL"}  ${label}${ok ? "" : "\n      " + String(detail).split("\n").join("\n      ")}`);
  if (!ok) failures++;
};

function runChunk(L, source, chunkName) {
  const bytes = to_luastring(source);
  let status = lauxlib.luaL_loadbuffer(L, bytes, bytes.length, to_luastring("=" + chunkName));
  if (status === lua.LUA_OK) status = lua.lua_pcall(L, 0, 0, 0);
  if (status !== lua.LUA_OK) {
    const msg = to_jsstring(lua.lua_tolstring(L, -1));
    lua.lua_pop(L, 1);
    return msg;
  }
  return null;
}

// Fresh VM per plugin. The sandbox removes everything the API doc says plugins must not use.
function testPlugin(slug, dir) {
  const manifest = JSON.parse(fs.readFileSync(path.join(dir, slug, "plugin.json"), "utf8"));
  const testFile = path.join(__dirname, "plugins", `${slug}.test.lua`);
  if (!fs.existsSync(testFile)) return "no test file test/plugins/" + slug + ".test.lua";

  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  let err = runChunk(L, fs.readFileSync(path.join(__dirname, "mock_engine.lua"), "utf8"), "mock_engine.lua");
  if (err) return err;
  err = runChunk(L, "io=nil os=nil require=nil dofile=nil loadfile=nil package=nil debug=nil", "sandbox");
  if (err) return err;

  const entry = fs.readFileSync(path.join(dir, slug, manifest.entry), "utf8");
  globalThis.__entry = entry;
  // load_plugin() runs the installed entry script once (tests call it when their scene is ready).
  lua.lua_pushjsfunction(L, (state) => {
    const bytes = to_luastring(globalThis.__entry);
    let status = lauxlib.luaL_loadbuffer(state, bytes, bytes.length, to_luastring(`=${slug}/${manifest.entry}`));
    if (status === lua.LUA_OK) status = lua.lua_pcall(state, 0, 0, 0);
    if (status !== lua.LUA_OK) return lua.lua_error(state);
    return 0;
  });
  lua.lua_setglobal(L, to_luastring("load_plugin"));

  return runChunk(L, fs.readFileSync(testFile, "utf8"), `${slug}.test.lua`);
}

async function main() {
  const server = app.listen(0);
  const base = `http://127.0.0.1:${server.address().port}`;
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "imengine-plugins-"));

  try {
    const registry = await (await fetch(`${base}/plugins`)).json();
    const packages = fs.readdirSync(path.join(root, "packages"));

    // Registry <-> packages consistency
    for (const p of registry.filter((x) => x.slug)) {
      const manifest = JSON.parse(fs.readFileSync(path.join(root, "packages", p.slug, "plugin.json"), "utf8"));
      const same = manifest.slug === p.slug && manifest.name === p.name && manifest.version === p.version && manifest.description === p.description;
      check(same && p.installable, `registry entry "${p.name}" matches its manifest and is installable`, JSON.stringify({ manifest, p }));
    }
    for (const slug of packages) check(registry.some((p) => p.slug === slug), `package "${slug}" is listed in the registry`);

    // Install everything with the real installer
    const installed = await install("--all", { server: base, dir });
    check(installed.length === packages.length, `installed ${installed.length}/${packages.length} packages via --all`);
    check(Object.keys(readInstalled(dir)).length === packages.length, "installed.json records every plugin");

    // Install by numeric id and by slug
    check((await install("2", { server: base, dir }))[0].slug === "profiler", "install by numeric id");
    check((await install("notes-pad", { server: base, dir }))[0].slug === "notes-pad", "install by slug");

    // Run each installed plugin
    for (const slug of packages) {
      const err = testPlugin(slug, dir);
      check(!err, `plugin "${slug}" works in the sandboxed VM`, err);
    }

    // Installer safety
    const good = await (await fetch(`${base}/plugins/profiler/package`)).json();
    const rejects = (bundle, label) => {
      try {
        writeBundle(bundle, dir);
        check(false, label);
      } catch {
        check(true, label);
      }
    };
    rejects({ ...good, files: { ...good.files, "main.lua": good.files["main.lua"] + "\nevil()" } }, "tampered bundle (checksum mismatch) is rejected");
    rejects({ ...good, slug: "../escape" }, "path-traversal slug is rejected");
    const { hashFiles } = require("../lib/bundle");
    const evil = { ...good, files: { ...good.files, "../../evil.lua": "x" } };
    evil.sha256 = hashFiles(evil.files);
    rejects(evil, "path-traversal file name is rejected even with a valid checksum");
    check(!fs.existsSync(path.join(dir, "..", "evil.lua")), "nothing was written outside the install dir");

    // Server edge cases
    check((await fetch(`${base}/plugins/1/package`)).status === 404, "non-packaged plugin has no package");
    check((await fetch(`${base}/plugins/..%2F..%2Fserver/package`)).status === 404, "traversal in package route is a 404");

    // Uninstall
    uninstall("notes-pad", { dir });
    check(!fs.existsSync(path.join(dir, "notes-pad")) && !readInstalled(dir)["notes-pad"], "uninstall removes files and record");
  } finally {
    server.close();
    fs.rmSync(dir, { recursive: true, force: true });
  }

  console.log(failures ? `\n${failures} check(s) FAILED` : "\nAll checks passed");
  process.exit(failures ? 1 : 0);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
