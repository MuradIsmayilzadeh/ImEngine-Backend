-- Profiler Tool: rolling FPS / frame-time overlay. F3 toggles it.
local MAX_SAMPLES = 120
local samples = {}
local visible = true

engine.on("update", function(dt)
  samples[#samples + 1] = dt
  if #samples > MAX_SAMPLES then table.remove(samples, 1) end
end)

engine.on("key", function(name)
  if name == "F3" then visible = not visible end
end)

local function stats()
  local n = #samples
  if n == 0 then return 0, 0, 0, 0 end
  local sum, lo, hi = 0, math.huge, 0
  for _, d in ipairs(samples) do
    sum = sum + d
    if d < lo then lo = d end
    if d > hi then hi = d end
  end
  local avg = sum / n
  return (avg > 0) and (1 / avg) or 0, avg * 1000, lo * 1000, hi * 1000
end

engine.on("draw", function()
  if not visible or #samples == 0 then return end
  local fps, avg, lo, hi = stats()
  engine.draw.text(8, 8, string.format("FPS %.0f | %.2f ms (min %.2f, max %.2f)", fps, avg, lo, hi), 16, "#00ff88")
end)
