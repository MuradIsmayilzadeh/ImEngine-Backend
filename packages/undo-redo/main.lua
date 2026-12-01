-- Undo/Redo History: whole-scene snapshots, up to 50 steps.
-- Ctrl+Z undo, Ctrl+Y or Ctrl+Shift+Z redo.
local MAX_STEPS = 50
local undo_stack = { engine.scene.serialize() }
local redo_stack = {}
local applying = false

local function apply(state)
  applying = true
  engine.scene.restore(state)
  applying = false
end

local function undo()
  if #undo_stack <= 1 then return end
  redo_stack[#redo_stack + 1] = table.remove(undo_stack)
  apply(undo_stack[#undo_stack])
end

local function redo()
  if #redo_stack == 0 then return end
  local state = table.remove(redo_stack)
  undo_stack[#undo_stack + 1] = state
  apply(state)
end

engine.on("scene_changed", function()
  if applying then return end
  local state = engine.scene.serialize()
  if state == undo_stack[#undo_stack] then return end
  undo_stack[#undo_stack + 1] = state
  redo_stack = {}
  if #undo_stack > MAX_STEPS + 1 then table.remove(undo_stack, 1) end
end)

engine.on("key", function(name, mods)
  mods = mods or {}
  if not mods.ctrl then return end
  if name == "z" and not mods.shift then undo()
  elseif name == "y" or (name == "z" and mods.shift) then redo() end
end)

engine.ui.window("History", function(ui)
  ui.text(string.format("Undo steps: %d", #undo_stack - 1))
  ui.text(string.format("Redo steps: %d", #redo_stack))
  if ui.button("Undo") then undo() end
  if ui.button("Redo") then redo() end
end)
