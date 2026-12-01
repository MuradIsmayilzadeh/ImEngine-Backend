load_plugin()
engine.log("info", "hello")
engine.log("warn", "careful")
engine.log("error", "boom")

local t = mock.ui("Console")
assert(mock.has_text(t, "[INFO] hello") and mock.has_text(t, "[WARN] careful") and mock.has_text(t, "[ERROR] boom"))
assert(mock.has_text(t, "3 / 3 shown"))

t = mock.ui("Console", { values = { Warn = false } })
assert(not mock.has_text(t, "careful"), "warn hidden")
assert(mock.has_text(t, "2 / 3 shown"))

t = mock.ui("Console", { values = { Warn = true, Filter = "BOOM" } })
assert(mock.has_text(t, "[ERROR] boom") and not mock.has_text(t, "hello"))
assert(mock.has_text(t, "1 / 3 shown"))

t = mock.ui("Console", { pressed = { Clear = true } })
t = mock.ui("Console", { values = { Filter = "" } })
assert(mock.has_text(t, "0 / 0 shown"))

for i = 1, 600 do engine.log("info", "line " .. i) end
t = mock.ui("Console")
assert(mock.has_text(t, "500 / 500 shown"), "log is capped at 500")
assert(not mock.has_text(t, "line 1 ") and mock.has_text(t, "line 600"))
