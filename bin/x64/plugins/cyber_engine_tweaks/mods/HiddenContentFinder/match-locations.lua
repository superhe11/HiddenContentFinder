-- Association is only a spatial inference, not proof of shared identity.
-- Reject any local or reference point with multiple neighbours in the radius.
local M = {}
function M.unique(localPoints, referencePoints, radius)
  local localHits, referenceHits = {}, {}
  local r2 = radius * radius
  for _, a in ipairs(localPoints) do
    for _, b in ipairs(referencePoints) do
      local dx, dy = a.x - b.x, a.y - b.y
      if dx * dx + dy * dy <= r2 then
        localHits[a] = localHits[a] or {}
        referenceHits[b] = referenceHits[b] or {}
        localHits[a][#localHits[a] + 1] = b
        referenceHits[b][#referenceHits[b] + 1] = a
      end
    end
  end
  local result = {}
  for a, hits in pairs(localHits) do
    if #hits == 1 and #referenceHits[hits[1]] == 1 then result[a] = hits[1] end
  end
  return result
end
return M
