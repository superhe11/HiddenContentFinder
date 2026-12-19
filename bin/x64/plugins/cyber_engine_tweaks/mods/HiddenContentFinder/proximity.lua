-- Proximity is evidence of being nearby, not of looting or completing content.
local M = {}
function M.scan(items, position, elapsed, timers, read, write)
  if not position or type(position.x) ~= 'number' or type(position.y) ~= 'number' then return end
  elapsed = math.max(0, math.min(tonumber(elapsed) or 0, 5))
  for _, item in ipairs(items) do
    if item.x and item.y and not item.anchorRecord and not item.navigationOnly then
      local dx, dy = item.x - position.x, item.y - position.y
      local near = dx * dx + dy * dy <= 15 * 15
      if item.z then
        near = near and type(position.z) == 'number' and math.abs(item.z - position.z) <= 10
      end
      if near then
        local t = timers[item.id] == nil and 0 or timers[item.id] + elapsed
        if t >= 10 then
          if read(item.id) == 0 and write(item.id, 1) then t = 0 end
        end
        timers[item.id] = t
      else
        timers[item.id] = nil
      end
    end
  end
end
return M
