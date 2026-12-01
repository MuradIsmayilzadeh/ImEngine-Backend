mock.set_entities({ { id = 1, name = "Hero" } })
load_plugin()
local function count() return #engine.fs.list("autosave") end

mock.frame(500)
assert(count() == 0, "nothing to save while the scene is unchanged")

mock.drag(1, 5, 5)
mock.frame(119)
assert(count() == 0, "interval not reached")
mock.frame(2)
assert(count() == 1, "saved after the interval")
assert(mock.files["autosave/20261201-120000.scene"] == engine.scene.serialize())
mock.frame(500)
assert(count() == 1, "no repeat save while clean")

for i = 1, 7 do
  mock.stamp = "20261201-12000" .. i
  mock.drag(1, i, i)
  mock.frame(121)
end
local files = engine.fs.list("autosave")
assert(#files == 5, "keeps newest 5, got " .. #files)
assert(files[1] == "20261201-120003.scene" and files[5] == "20261201-120007.scene")

mock.stamp = "20261201-130000"
mock.ui("Autosave", { values = { Enabled = false } })
mock.drag(1, 77, 77)
mock.frame(500)
assert(not mock.files["autosave/20261201-130000.scene"], "disabled")
mock.ui("Autosave", { pressed = { ["Save now"] = true } })
assert(mock.files["autosave/20261201-130000.scene"], "save now works while disabled")
assert(mock.storage.enabled == false, "setting persisted")

mock.ui("Autosave", { values = { Enabled = true, ["Interval (s)"] = "30" } })
assert(mock.storage.interval == 30)
mock.stamp = "20261201-140000"
mock.drag(1, 1, 1)
mock.frame(31)
assert(mock.files["autosave/20261201-140000.scene"], "shorter interval applies")

mock.ui("Autosave", { values = { ["Interval (s)"] = "abc" } })
mock.ui("Autosave", { values = { ["Interval (s)"] = "1" } })
assert(mock.storage.interval == 30, "invalid or too-small intervals are ignored")
