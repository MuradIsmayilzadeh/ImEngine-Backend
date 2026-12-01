-- Console Log Viewer: collects engine.log output in a filterable window.
local MAX_ENTRIES = 500
local entries = {}
local show = { info = true, warn = true, error = true }
local needle = ""

engine.on("log", function(entry)
  entries[#entries + 1] = entry
  if #entries > MAX_ENTRIES then table.remove(entries, 1) end
end)

engine.ui.window("Console", function(ui)
  show.info = ui.checkbox("Info", show.info)
  show.warn = ui.checkbox("Warn", show.warn)
  show.error = ui.checkbox("Error", show.error)
  needle = ui.input("Filter", needle)
  if ui.button("Clear") then entries = {} end
  ui.separator()

  local lowered = needle:lower()
  local shown = 0
  for _, e in ipairs(entries) do
    local level_ok = show[e.level] ~= false
    if level_ok and (lowered == "" or e.msg:lower():find(lowered, 1, true)) then
      ui.text(string.format("[%s] %s", e.level:upper(), e.msg))
      shown = shown + 1
    end
  end
  ui.text(string.format("%d / %d shown", shown, #entries))
end)
