-- Mock ImEngine host implementing docs/PLUGIN_API.md (v1), used to test plugins without the engine.
-- Defines globals: `engine` (what plugins see) and `mock` (what tests drive).
local mock = {
  now = 0, stamp = "20261201-120000",
  storage = {}, files = {}, shots = {}, drawn = {}, selected = nil, entities = {},
}
local handlers, windows = {}, {}

local function emit(event, ...)
  local list = {}
  for i, fn in ipairs(handlers[event] or {}) do list[i] = fn end
  for _, fn in ipairs(list) do fn(...) end
end
mock.emit = emit

engine = { api_version = 1 }

function engine.on(event, fn)
  handlers[event] = handlers[event] or {}
  table.insert(handlers[event], fn)
end
function engine.log(level, msg) emit("log", { level = level, msg = msg, time = mock.now }) end
function engine.time() return mock.now end
function engine.datestamp() return mock.stamp end
function engine.screen() return 1280, 720 end
function engine.capture_screenshot(path) mock.shots[#mock.shots + 1] = path end

engine.draw = {}
function engine.draw.text(x, y, text, size, color)
  mock.drawn[#mock.drawn + 1] = { kind = "text", x = x, y = y, text = text, size = size, color = color }
end
function engine.draw.rect(x, y, w, h, color, filled)
  mock.drawn[#mock.drawn + 1] = { kind = "rect", x = x, y = y, w = w, h = h, color = color, filled = filled }
end
function engine.draw.line(x1, y1, x2, y2, color)
  mock.drawn[#mock.drawn + 1] = { kind = "line", x1 = x1, y1 = y1, x2 = x2, y2 = y2, color = color }
end

engine.ui = {}
function engine.ui.window(title, fn) windows[title] = fn end

engine.storage = {}
function engine.storage.get(key, default)
  local v = mock.storage[key]
  if v == nil then return default end
  return v
end
function engine.storage.set(key, value) mock.storage[key] = value end

engine.fs = {}
function engine.fs.write(path, s) mock.files[path] = s end
function engine.fs.read(path) return mock.files[path] end
function engine.fs.remove(path) mock.files[path] = nil end
function engine.fs.list(dir)
  local out, prefix = {}, dir .. "/"
  for path in pairs(mock.files) do
    if path:sub(1, #prefix) == prefix and not path:sub(#prefix + 1):find("/") then
      out[#out + 1] = path:sub(#prefix + 1)
    end
  end
  table.sort(out)
  return out
end

engine.scene = {}
local function find(id)
  for _, e in ipairs(mock.entities) do if e.id == id then return e end end
end
local function copy(e)
  return { id = e.id, name = e.name, x = e.x, y = e.y, w = e.w, h = e.h, selected = (mock.selected == e.id) }
end
function engine.scene.entities()
  local out = {}
  for i, e in ipairs(mock.entities) do out[i] = copy(e) end
  return out
end
function engine.scene.get(id)
  local e = find(id)
  return e and copy(e) or nil
end
function engine.scene.set_position(id, x, y)
  local e = find(id)
  if e then e.x, e.y = x, y end
end
function engine.scene.select(id) mock.selected = id end
function engine.scene.serialize()
  local lines = {}
  for i, e in ipairs(mock.entities) do
    lines[i] = table.concat({ e.id, e.name, e.x, e.y, e.w, e.h }, "|")
  end
  return table.concat(lines, "\n")
end
function engine.scene.restore(s)
  mock.entities = {}
  for line in s:gmatch("[^\n]+") do
    local id, name, x, y, w, h = line:match("^(%d+)|([^|]*)|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)$")
    mock.entities[#mock.entities + 1] =
      { id = tonumber(id), name = name, x = tonumber(x), y = tonumber(y), w = tonumber(w), h = tonumber(h) }
  end
  emit("scene_changed", "restore")
end

-- ---- test drivers ----
function mock.set_entities(list)
  mock.entities = {}
  for i, e in ipairs(list) do
    mock.entities[i] = { id = e.id, name = e.name, x = e.x or 0, y = e.y or 0, w = e.w or 10, h = e.h or 10 }
  end
end
function mock.entity(id) return find(id) end
function mock.key(name, mods) emit("key", name, mods or {}) end
function mock.frame(dt)
  mock.now = mock.now + dt
  mock.drawn = {}
  emit("update", dt)
  emit("draw")
end
function mock.drag(id, x, y)
  engine.scene.set_position(id, x, y)
  emit("entity_moved", id)
  emit("scene_changed", "edit")
end
function mock.unload() emit("unload") end

function mock.has_text(texts, sub)
  for _, t in ipairs(texts) do
    if t:find(sub, 1, true) then return true end
  end
  return false
end
function mock.count(kind)
  local n = 0
  for _, d in ipairs(mock.drawn) do if d.kind == kind then n = n + 1 end end
  return n
end

-- Run one frame of a window. input = { pressed = {label=true}, values = {label=value} }.
-- Returns texts, buttons (labels seen), fields (default value passed per input label).
function mock.ui(title, input)
  input = input or {}
  local pressed, values = input.pressed or {}, input.values or {}
  local texts, buttons, fields, ui = {}, {}, {}, {}
  local function display(label) return (label:gsub("##.*$", "")) end
  function ui.text(s) texts[#texts + 1] = s end
  function ui.button(label)
    buttons[#buttons + 1] = label
    return pressed[label] == true
  end
  local function field(label, v)
    fields[label] = v
    if values[label] ~= nil then return values[label] end
    return v
  end
  ui.checkbox, ui.input, ui.multiline = field, field, field
  function ui.separator() end
  local fn = windows[title]
  assert(fn, "no window titled '" .. title .. "'")
  fn(ui)
  return texts, buttons, fields
end
function mock.has_window(title) return windows[title] ~= nil end

_G.mock = mock
