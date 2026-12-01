-- Entity Search: case-insensitive name filter; click a result to select it.
local query = ""

engine.ui.window("Entities", function(ui)
  query = ui.input("Search", query)
  local needle = query:lower()
  local all = engine.scene.entities()
  local matches = 0
  for _, e in ipairs(all) do
    if needle == "" or e.name:lower():find(needle, 1, true) then
      matches = matches + 1
      if ui.button(string.format("%s##%s", e.name, tostring(e.id))) then
        engine.scene.select(e.id)
      end
      ui.text(string.format("  at (%s, %s)", tostring(e.x), tostring(e.y)))
    end
  end
  if matches == 0 then ui.text("No matches") end
  ui.separator()
  ui.text(string.format("%d of %d", matches, #all))
end)
