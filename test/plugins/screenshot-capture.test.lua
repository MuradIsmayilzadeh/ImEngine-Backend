load_plugin()

mock.key("F12")
assert(mock.shots[1] == "screenshots/shot-20261201-120000.png")
mock.key("F12")
assert(mock.shots[2] == "screenshots/shot-20261201-120000-1.png", "same-second shots do not collide")
mock.stamp = "20261201-120001"
mock.key("F12")
assert(mock.shots[3] == "screenshots/shot-20261201-120001.png")

mock.key("F11")
assert(#mock.shots == 3, "other keys ignored")

mock.frame(0.5)
assert(mock.count("text") == 1 and mock.drawn[1].text:find("shot-20261201-120001.png", 1, true), "toast shown")
mock.frame(3)
assert(mock.count("text") == 0, "toast expires")
