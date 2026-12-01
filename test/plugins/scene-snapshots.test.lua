mock.set_entities({ { id = 1, name = "Hero" } })
load_plugin()

mock.ui("Snapshots", { values = { Name = "  start  " }, pressed = { ["Save snapshot"] = true } })
mock.drag(1, 50, 60)
local t = mock.ui("Snapshots")
assert(mock.has_text(t, "start"), "snapshot listed under its trimmed name")

mock.ui("Snapshots", { pressed = { ["Restore##start"] = true } })
assert(mock.entity(1).x == 0 and mock.entity(1).y == 0, "restore brings the scene back")

mock.ui("Snapshots", { pressed = { ["Save snapshot"] = true } })
assert(mock.storage["snap:20261201-120000"], "empty name falls back to a timestamp")

mock.ui("Snapshots", { pressed = { ["Delete##start"] = true } })
t = mock.ui("Snapshots")
assert(not mock.has_text(t, "start") and mock.storage["snap:start"] == nil, "delete removes it")

for i = 1, 25 do
  mock.ui("Snapshots", { values = { Name = "n" .. i }, pressed = { ["Save snapshot"] = true } })
end
local _, buttons = mock.ui("Snapshots")
local restores = 0
for _, b in ipairs(buttons) do if b:find("^Restore##") then restores = restores + 1 end end
assert(restores == 20, "only 20 snapshots kept, got " .. restores)
assert(mock.storage["snap:n1"] == nil and mock.storage["snap:n25"], "oldest dropped, newest kept")
