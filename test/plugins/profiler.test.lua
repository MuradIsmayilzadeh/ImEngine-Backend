load_plugin()
mock.frame(0.01)
assert(mock.count("text") == 1, "overlay should draw once per frame")
for _ = 1, 9 do mock.frame(0.01) end
local t = mock.drawn[1]
assert(t.text:find("FPS 100", 1, true), t.text)

mock.frame(0.02)
assert(mock.drawn[1].text:find("max 20.00", 1, true), mock.drawn[1].text)

mock.key("F3")
mock.frame(0.01)
assert(#mock.drawn == 0, "F3 should hide the overlay")
mock.key("F3")
mock.frame(0.01)
assert(#mock.drawn == 1, "F3 should show it again")
