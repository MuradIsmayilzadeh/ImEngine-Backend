-- Notes Pad: free-text notes, saved as you type.
local text = engine.storage.get("text", "")

engine.ui.window("Notes", function(ui)
  local updated = ui.multiline("##notes", text)
  if updated ~= text then
    text = updated
    engine.storage.set("text", text)
  end
end)
