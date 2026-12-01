-- Playtime Tracker: session and lifetime time spent in the engine.
local FLUSH_EVERY = 10
local session = 0
local total = engine.storage.get("total", 0)
local since_flush = 0

local function flush()
  engine.storage.set("total", total)
  since_flush = 0
end

local function fmt(seconds)
  seconds = math.floor(seconds)
  return string.format("%02d:%02d:%02d", seconds // 3600, (seconds % 3600) // 60, seconds % 60)
end

engine.on("update", function(dt)
  session = session + dt
  total = total + dt
  since_flush = since_flush + dt
  if since_flush >= FLUSH_EVERY then flush() end
end)

engine.on("unload", flush)

engine.ui.window("Playtime", function(ui)
  ui.text("Session: " .. fmt(session))
  ui.text("Total: " .. fmt(total))
  if ui.button("Reset total") then
    total = 0
    flush()
  end
end)
