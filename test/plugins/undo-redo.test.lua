mock.set_entities({ { id = 1, name = "Hero" } })
load_plugin()
local function x() return mock.entity(1).x end

mock.drag(1, 10, 10)
mock.drag(1, 20, 20)
local t = mock.ui("History")
assert(mock.has_text(t, "Undo steps: 2") and mock.has_text(t, "Redo steps: 0"))

mock.key("z", { ctrl = true })
assert(x() == 10, "undo")
mock.key("z", { ctrl = true })
assert(x() == 0, "undo to start")
mock.key("z", { ctrl = true })
assert(x() == 0, "nothing left to undo")
mock.key("z")
assert(x() == 0, "plain z does nothing")

mock.key("y", { ctrl = true })
assert(x() == 10, "redo with ctrl+y")
mock.key("z", { ctrl = true, shift = true })
assert(x() == 20, "redo with ctrl+shift+z")

mock.key("z", { ctrl = true })
mock.drag(1, 99, 99)
mock.key("y", { ctrl = true })
assert(x() == 99, "a new edit clears the redo stack")
t = mock.ui("History")
assert(mock.has_text(t, "Redo steps: 0"))

mock.ui("History", { pressed = { Undo = true } })
assert(x() == 10, "undo button")
mock.ui("History", { pressed = { Redo = true } })
assert(x() == 99, "redo button")

for i = 1, 70 do mock.drag(1, i + 100, 0) end
t = mock.ui("History")
assert(mock.has_text(t, "Undo steps: 50"), "history is capped at 50 steps")
