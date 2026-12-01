mock.set_entities({
  { id = 1, name = "Hero" }, { id = 2, name = "Goblin", x = 5, y = 6 },
  { id = 3, name = "goblin king" }, { id = 4, name = "Tree" },
})
load_plugin()

local t = mock.ui("Entities")
assert(mock.has_text(t, "4 of 4"))

local t2, buttons = mock.ui("Entities", { values = { Search = "GOB" } })
assert(mock.has_text(t2, "2 of 4") and mock.has_text(t2, "at (5, 6)"))
assert(#buttons == 2 and buttons[1] == "Goblin##2", "case-insensitive match")

mock.ui("Entities", { pressed = { ["Goblin##2"] = true } })
assert(mock.selected == 2, "clicking selects the entity")

t = mock.ui("Entities", { values = { Search = "zzz" } })
assert(mock.has_text(t, "No matches") and mock.has_text(t, "0 of 4"))

t = mock.ui("Entities", { values = { Search = "g.b" } })
assert(mock.has_text(t, "No matches"), "search is a plain substring, not a pattern")
