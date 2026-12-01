mock.storage.text = "saved earlier"
load_plugin()

local _, _, fields = mock.ui("Notes")
assert(fields["##notes"] == "saved earlier", "loads persisted notes")

mock.ui("Notes", { values = { ["##notes"] = "remember milk\nfix bug" } })
assert(mock.storage.text == "remember milk\nfix bug", "saves edits")

_, _, fields = mock.ui("Notes")
assert(fields["##notes"] == "remember milk\nfix bug")
