mock.set_entities({ { id = 1, name = "A", x = 0, y = 0, w = 20, h = 20 }, { id = 2, name = "B", x = 50, y = 50 } })
mock.selected = 2
load_plugin()

mock.frame(0.016)
assert(#mock.drawn == 0, "off by default")

mock.key("F1")
mock.frame(0.016)
assert(mock.count("rect") == 2 and mock.count("text") == 2 and mock.count("line") == 4)
local selected_rects = 0
for _, d in ipairs(mock.drawn) do
  if d.kind == "rect" and d.color == "#ffd000" then selected_rects = selected_rects + 1 end
end
assert(selected_rects == 1, "selected entity is highlighted")

mock.key("F1")
mock.frame(0.016)
assert(#mock.drawn == 0, "F1 toggles off")
