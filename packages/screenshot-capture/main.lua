-- Screenshot Capture: F12 saves screenshots/shot-<datestamp>[-n].png and shows a toast.
local TOAST_SECONDS = 2
local toast, toast_until = nil, 0
local last_stamp, repeat_count = nil, 0

engine.on("key", function(name)
  if name ~= "F12" then return end
  local stamp = engine.datestamp()
  if stamp == last_stamp then
    repeat_count = repeat_count + 1
  else
    last_stamp, repeat_count = stamp, 0
  end
  local suffix = repeat_count > 0 and ("-" .. repeat_count) or ""
  local path = "screenshots/shot-" .. stamp .. suffix .. ".png"
  engine.capture_screenshot(path)
  toast, toast_until = "Saved " .. path, engine.time() + TOAST_SECONDS
end)

engine.on("draw", function()
  if toast and engine.time() < toast_until then
    local _, h = engine.screen()
    engine.draw.text(8, h - 28, toast, 16, "#ffffff")
  end
end)
