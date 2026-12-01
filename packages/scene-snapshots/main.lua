-- Scene Snapshots: named, persistent scene snapshots (newest 20 are kept).
local MAX_SNAPSHOTS = 20
local pending = ""

local function names()
  local list = {}
  for name in engine.storage.get("index", ""):gmatch("[^\n]+") do list[#list + 1] = name end
  return list
end

local function save_names(list)
  engine.storage.set("index", table.concat(list, "\n"))
end

local function clean(name)
  name = name:gsub("%c", "")
  return (name:match("^%s*(.-)%s*$"))
end

local function remove(list, name)
  for i, n in ipairs(list) do
    if n == name then table.remove(list, i) return end
  end
end

local function save(name)
  name = clean(name)
  if name == "" then name = engine.datestamp() end
  local list = names()
  remove(list, name)
  list[#list + 1] = name
  engine.storage.set("snap:" .. name, engine.scene.serialize())
  while #list > MAX_SNAPSHOTS do
    engine.storage.set("snap:" .. table.remove(list, 1), nil)
  end
  save_names(list)
  engine.log("info", "Saved snapshot '" .. name .. "'")
end

local function restore(name)
  local data = engine.storage.get("snap:" .. name, nil)
  if not data then
    engine.log("warn", "Snapshot '" .. name .. "' not found")
    return
  end
  engine.scene.restore(data)
  engine.log("info", "Restored snapshot '" .. name .. "'")
end

local function delete(name)
  local list = names()
  remove(list, name)
  engine.storage.set("snap:" .. name, nil)
  save_names(list)
end

engine.ui.window("Snapshots", function(ui)
  pending = ui.input("Name", pending)
  if ui.button("Save snapshot") then
    save(pending)
    pending = ""
  end
  ui.separator()
  for _, name in ipairs(names()) do
    ui.text(name)
    if ui.button("Restore##" .. name) then restore(name) end
    if ui.button("Delete##" .. name) then delete(name) end
  end
end)
