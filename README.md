# ImEngine Backend

Plugin registry API for [ImEngine](https://github.com/MuradIsmayilzadeh/ImEngine), built with Express and JSON-file storage. Open `/` in a browser for a web UI to browse, publish and remove plugins.

## API
| Method | Route | Description |
|---|---|---|
| GET | `/plugins?q=` | List plugins, with optional search |
| GET | `/plugins/:id` | Get one plugin (id or slug) |
| GET | `/plugins/:id/package` | Installable bundle `{ slug, version, entry, files, sha256 }` |
| POST | `/plugins` | Create a plugin: `{ name, description, version }` |
| DELETE | `/plugins/:id` | Remove a plugin |
| GET | `/health` | Health check |

## Running
```bash
npm install
npm start   # http://localhost:8000 (set PORT to change)
```

## Installable plugins
Plugins with a `slug` are real Lua packages in `packages/<slug>/` (manifest `plugin.json` + `main.lua`), written against the host API in [docs/PLUGIN_API.md](docs/PLUGIN_API.md). Entries in `GET /plugins` carry `installable: true`.

```bash
node scripts/install.js install --all            # or an id / slug, e.g. snap-to-grid
node scripts/install.js list
node scripts/install.js uninstall snap-to-grid   # --server URL / --dir DIR to override
```
The installer verifies the bundle checksum and rejects unsafe paths. Plugins land in `installed-plugins/<slug>/`.

Bundled: Profiler Tool, Console Log Viewer, Scene Snapshots, Debug Draw, Undo/Redo History, Autosave, Playtime Tracker, Entity Search, Snap to Grid, Screenshot Capture, Notes Pad.

## Tests
`npm test` starts the server, installs every plugin with the real installer, and runs each in a sandboxed Lua VM against a mock engine host (`test/mock_engine.lua`, tests in `test/plugins/`).
