-- Debug Draw: entity bounds overlay. F1 toggles.
local enabled = false

engine.on("key", function(name)
  if name == "F1" then enabled = not enabled end
end)

engine.on("draw", function()
  if not enabled then return end
  for _, e in ipairs(engine.scene.entities()) do
    local color = e.selected and "#ffd000" or "#00e5ff"
    engine.draw.rect(e.x, e.y, e.w, e.h, color, false)
    engine.draw.text(e.x, e.y - 14, e.name, 12, color)
    local cx, cy = e.x + e.w / 2, e.y + e.h / 2
    engine.draw.line(cx - 4, cy, cx + 4, cy, color)
    engine.draw.line(cx, cy - 4, cx, cy + 4, color)
  end
end)
