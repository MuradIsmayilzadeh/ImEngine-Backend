# ImEngine Plugin API (v1)

Plugins are Lua 5.3 scripts. A package is a folder with:

- `plugin.json` – manifest: `{ "slug", "name", "version", "description", "api": 1, "entry": "main.lua" }`
- the entry script (and any other files it needs)

The engine runs the entry script once when the plugin loads, with one global, `engine`.
Plugins should be run **sandboxed**: no `io`, `os`, `require`, `dofile`, `loadfile`, `package` or `debug`.
All file and persistence access goes through `engine.fs` and `engine.storage`.
Each plugin gets its own `engine.storage` namespace and its own `engine.fs` root (the project folder).
When a plugin is unloaded, the engine drops all of its handlers and windows.

## Events – `engine.on(event, fn)`

| Event | Arguments | When |
|---|---|---|
| `update` | `dt` (seconds) | every frame, before drawing |
| `draw` | – | every frame, after the scene is drawn (overlay) |
| `key` | `name`, `mods` | key pressed. `name` is `"F1"`, `"z"`, … (letters lowercase). `mods` is always a table: `{ctrl=,shift=,alt=}` |
| `scene_changed` | `reason` (`"edit"`, `"restore"`, `"load"`) | the scene was modified. Emitted synchronously, including by `scene.restore` |
| `entity_moved` | `id` | the user moved an entity. Emitted *before* `scene_changed`. Not emitted by `scene.set_position` |
| `log` | `{level, msg, time}` | something called `engine.log` |
| `unload` | – | the plugin is about to be unloaded |

## Functions

- `engine.api_version` – `1`
- `engine.log(level, msg)` – `level` is `"info"`, `"warn"` or `"error"`
- `engine.time()` – seconds since the engine started
- `engine.datestamp()` – sortable local timestamp, `"YYYYMMDD-HHMMSS"`
- `engine.screen()` – `width, height` of the game view
- `engine.capture_screenshot(relpath)` – save the game view as a PNG under the project folder

### `engine.draw` (only valid inside a `draw` handler; colours are `"#rrggbb"` or `"#rrggbbaa"`)
- `text(x, y, str, size, color)`
- `rect(x, y, w, h, color, filled)`
- `line(x1, y1, x2, y2, color)`

### `engine.ui`
- `window(title, fn)` – registers a window. `fn(ui)` is called every frame while the window is open.

`ui` widgets (ImGui style; a label may carry an id suffix `"Text##id"` – the `##id` part is hidden):
- `ui.text(str)`
- `ui.button(label)` → `true` on the frame it is clicked
- `ui.checkbox(label, value)` → current value
- `ui.input(label, value)` → current string
- `ui.multiline(label, value)` → current string
- `ui.separator()`

### `engine.storage` (persistent, per plugin; values are strings, numbers or booleans)
- `get(key, default)`
- `set(key, value)` – `nil` deletes the key

### `engine.fs` (project-relative paths, no `..`)
- `write(relpath, str)`
- `read(relpath)` → string or `nil`
- `list(dir)` → sorted array of file names directly inside `dir`
- `remove(relpath)`

### `engine.scene`
- `entities()` → array of copies `{id, name, x, y, w, h, selected}`
- `get(id)` → one entity or `nil`
- `set_position(id, x, y)`
- `select(id)`
- `serialize()` → string
- `restore(str)` – replaces the scene; emits `scene_changed("restore")`

## Registry & installing

The registry (`GET /plugins`) lists plugins; entries with a `slug` are installable:

- `GET /plugins/:id/package` (id or slug) → `{ slug, name, version, entry, files, sha256 }`
- `sha256` is computed with `lib/bundle.js` (`hashFiles`) over the sorted file paths and contents.

Install with the CLI: `node scripts/install.js install <id|slug|--all>`.
It verifies the checksum and rejects unsafe paths before writing.
