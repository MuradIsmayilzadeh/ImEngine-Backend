-- Autosave: writes autosave/<datestamp>.scene when the scene changed, keeps the newest 5.
local KEEP = 5
local MIN_INTERVAL = 5
local enabled = engine.storage.get("enabled", true)
local interval = engine.storage.get("interval", 120)
local interval_text = tostring(interval)
local dirty = false
local elapsed = 0
local last_saved = "never"

local function save()
  local path = "autosave/" .. engine.datestamp() .. ".scene"
  engine.fs.write(path, engine.scene.serialize())
  dirty = false
  elapsed = 0
  last_saved = path

  local files = {}
  for _, name in ipairs(engine.fs.list("autosave")) do
    if name:match("%.scene$") then files[#files + 1] = name end
  end
  table.sort(files)
  while #files > KEEP do
    engine.fs.remove("autosave/" .. table.remove(files, 1))
  end
  engine.log("info", "Autosaved " .. path)
end

engine.on("scene_changed", function() dirty = true end)

engine.on("update", function(dt)
  if not enabled or not dirty then
    elapsed = 0
    return
  end
  elapsed = elapsed + dt
  if elapsed >= interval then save() end
end)

engine.ui.window("Autosave", function(ui)
  local now_enabled = ui.checkbox("Enabled", enabled)
  if now_enabled ~= enabled then
    enabled = now_enabled
    engine.storage.set("enabled", enabled)
  end

  interval_text = ui.input("Interval (s)", interval_text)
  local n = tonumber(interval_text)
  if n and n >= MIN_INTERVAL and n ~= interval then
    interval = n
    engine.storage.set("interval", interval)
  end

  if ui.button("Save now") then save() end
  ui.text("Last save: " .. last_saved)
end)
