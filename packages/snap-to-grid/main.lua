-- Snap to Grid: rounds an entity's position to the nearest grid cell after a move.
local enabled = engine.storage.get("enabled", true)
local grid = engine.storage.get("grid", 16)
local grid_text = tostring(grid)

local function snap(v)
  return math.floor(v / grid + 0.5) * grid
end

engine.on("entity_moved", function(id)
  if not enabled then return end
  local e = engine.scene.get(id)
  if not e then return end
  local nx, ny = snap(e.x), snap(e.y)
  if nx ~= e.x or ny ~= e.y then engine.scene.set_position(id, nx, ny) end
end)

engine.ui.window("Snap to Grid", function(ui)
  local now_enabled = ui.checkbox("Enabled", enabled)
  if now_enabled ~= enabled then
    enabled = now_enabled
    engine.storage.set("enabled", enabled)
  end

  grid_text = ui.input("Grid size", grid_text)
  local n = tonumber(grid_text)
  if n and n > 0 and n ~= grid then
    grid = n
    engine.storage.set("grid", grid)
  end
end)
