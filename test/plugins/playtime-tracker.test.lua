mock.storage.total = 3600
load_plugin()

for _ = 1, 10 do mock.frame(1) end
assert(mock.storage.total == 3610, "flushed every 10s")
local t = mock.ui("Playtime")
assert(mock.has_text(t, "Session: 00:00:10") and mock.has_text(t, "Total: 01:00:10"))

mock.frame(65)
t = mock.ui("Playtime")
assert(mock.has_text(t, "Session: 00:01:15"), "session time formats as h:m:s")

mock.ui("Playtime", { pressed = { ["Reset total"] = true } })
assert(mock.storage.total == 0, "reset")
mock.frame(3)
mock.unload()
assert(mock.storage.total == 3, "unload flushes")
