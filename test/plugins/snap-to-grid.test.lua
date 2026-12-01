mock.set_entities({ { id = 1, name = "Hero" } })
load_plugin()
local e = function() return mock.entity(1) end

mock.drag(1, 23, 40)
assert(e().x == 16 and e().y == 48, "snaps to 16: " .. e().x .. "," .. e().y)
mock.drag(1, -7, -9)
assert(e().x == 0 and e().y == -16, "negatives snap too: " .. e().x .. "," .. e().y)

mock.ui("Snap to Grid", { values = { ["Grid size"] = "10" } })
assert(mock.storage.grid == 10)
mock.drag(1, 23, 44)
assert(e().x == 20 and e().y == 40)

mock.ui("Snap to Grid", { values = { ["Grid size"] = "0" } })
mock.ui("Snap to Grid", { values = { ["Grid size"] = "abc" } })
assert(mock.storage.grid == 10, "invalid sizes ignored")

mock.ui("Snap to Grid", { values = { Enabled = false } })
mock.drag(1, 23, 44)
assert(e().x == 23 and e().y == 44, "disabled leaves positions alone")
assert(mock.storage.enabled == false)
