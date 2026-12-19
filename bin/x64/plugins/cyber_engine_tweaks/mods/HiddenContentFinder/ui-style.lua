-- Overlay look: palette, rounding, coloured wrapped text, progress bar, collapsible sections.
-- Every call degrades to plain ImGui when a styling function is missing (older CET, test mocks).
local i18n = require('i18n')
local M = {}
local C = {
  text   = {0.92, 0.93, 0.95, 1.00},
  muted  = {0.60, 0.63, 0.68, 1.00},
  accent = {0.90, 0.72, 0.18, 1.00},
  ok     = {0.40, 0.78, 0.55, 1.00},
  warn   = {0.95, 0.45, 0.38, 1.00},
}
M.colors = C
-- CET binds overloaded ImGui functions (PushStyleColor, ProgressBar, ...) as callable userdata,
-- not Lua functions, so presence is checked, not the Lua type.
local function has(name) return ImGui ~= nil and ImGui[name] ~= nil end
local function enum(t) return t ~= nil end

-- Push the window theme; returns a token for M.finish.
function M.begin()
  local colors, vars = 0, 0
  if has('PushStyleColor') and enum(ImGuiCol) then
    local function c(index, r, g, b, a) if index then ImGui.PushStyleColor(index, r, g, b, a); colors = colors + 1 end end
    c(ImGuiCol.WindowBg, 0.07, 0.08, 0.10, 0.97)
    c(ImGuiCol.TitleBg, 0.10, 0.11, 0.14, 1); c(ImGuiCol.TitleBgActive, 0.13, 0.14, 0.18, 1)
    c(ImGuiCol.Border, 0.20, 0.22, 0.27, 1); c(ImGuiCol.Separator, 0.20, 0.22, 0.27, 1)
    c(ImGuiCol.Button, 0.16, 0.18, 0.23, 1); c(ImGuiCol.ButtonHovered, 0.24, 0.27, 0.34, 1); c(ImGuiCol.ButtonActive, 0.30, 0.34, 0.42, 1)
    c(ImGuiCol.Header, 0.13, 0.15, 0.19, 1); c(ImGuiCol.HeaderHovered, 0.19, 0.22, 0.28, 1); c(ImGuiCol.HeaderActive, 0.24, 0.27, 0.34, 1)
    c(ImGuiCol.FrameBg, 0.12, 0.13, 0.17, 1); c(ImGuiCol.PlotHistogram, 0.90, 0.72, 0.18, 1)
  end
  if has('PushStyleVar') and enum(ImGuiStyleVar) then
    local function v(index, x, y)
      if not index then return end
      if y then ImGui.PushStyleVar(index, x, y) else ImGui.PushStyleVar(index, x) end
      vars = vars + 1
    end
    v(ImGuiStyleVar.WindowRounding, 8); v(ImGuiStyleVar.FrameRounding, 5)
    v(ImGuiStyleVar.WindowPadding, 14, 12); v(ImGuiStyleVar.FramePadding, 10, 5); v(ImGuiStyleVar.ItemSpacing, 8, 7)
  end
  return { colors, vars }
end
function M.finish(token)
  if token[1] > 0 and has('PopStyleColor') then ImGui.PopStyleColor(token[1]) end
  if token[2] > 0 and has('PopStyleVar') then ImGui.PopStyleVar(token[2]) end
end

-- CET's Cyrillic font covers Basic Latin, Latin-1 and Cyrillic only: anything else renders as "?".
local GLYPHS = { ['—'] = '-', ['–'] = '-', ['−'] = '-', ['’'] = "'", ['‘'] = "'", ['“'] = '"', ['”'] = '"',
  ['№'] = 'N', ['→'] = '->', ['…'] = '...' }
function M.clean(s)
  s = tostring(s or '')
  for from, to in pairs(GLYPHS) do s = s:gsub(from, to) end
  return s
end

-- Wrapped text in a palette colour.
function M.text(color, s)
  s = M.clean(i18n.t(s))
  local c = C[color]
  if c and has('PushStyleColor') and enum(ImGuiCol) and ImGuiCol.Text then
    ImGui.PushStyleColor(ImGuiCol.Text, c[1], c[2], c[3], c[4]); ImGui.TextWrapped(s); ImGui.PopStyleColor(1)
  else
    ImGui.TextWrapped(s)
  end
end

function M.separator() if has('Separator') then ImGui.Separator() end end
function M.spacing() if has('Spacing') then ImGui.Spacing() end end

function M.progress(fraction, overlay)
  if has('ProgressBar') then ImGui.ProgressBar(fraction, -1, 0, overlay) else ImGui.Text(overlay) end
end

-- Collapsible section (closed by default); a toggle button where CollapsingHeader is missing.
local open = {}
function M.section(label, id)
  -- '###': ImGui hashes only the id, so a changing count in the label keeps the section open.
  if has('CollapsingHeader') then return ImGui.CollapsingHeader(label .. '###' .. id) == true end
  if ImGui.Button(label .. '###' .. id) then open[id] = not open[id] end
  return open[id] == true
end
function M.reset() open = {} end

-- The selected tab: accent fill, dark text.
function M.selected(label)
  if has('PushStyleColor') and enum(ImGuiCol) and ImGuiCol.Button then
    ImGui.PushStyleColor(ImGuiCol.Button, C.accent[1], C.accent[2], C.accent[3], 1)
    ImGui.PushStyleColor(ImGuiCol.ButtonHovered, C.accent[1], C.accent[2], C.accent[3], 1)
    ImGui.PushStyleColor(ImGuiCol.Text, 0.07, 0.08, 0.10, 1)
    local clicked = ImGui.Button(label)
    ImGui.PopStyleColor(3)
    return clicked
  end
  return ImGui.Button(label)
end

return M
