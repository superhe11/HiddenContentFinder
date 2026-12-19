-- Only previously selected/marked cards. Never reveal untouched catalog entries.
local M={}
function M.page(items,read,resolved,page,doneByGame)
  local closed={}
  for _,item in ipairs(resolved or {})do closed[item.id]=true end
  local rows,counts={},{auto=0,postponed=0,closed=0}
  for _,item in ipairs(items)do
    local ok,state=pcall(read,item.id)
    local kind=ok and ((doneByGame and doneByGame[item.id]) and 'auto' or state==3 and 'postponed' or state==1 and closed[item.id] and 'closed')
    if kind then rows[#rows+1]={item=item,kind=kind};counts[kind]=counts[kind]+1 end
  end
  local rank={auto=1,postponed=2,closed=3}
  table.sort(rows,function(a,b)
    if rank[a.kind]~=rank[b.kind] then return rank[a.kind]<rank[b.kind] end
    return tostring(a.item.id)<tostring(b.item.id)
  end)
  local pages=math.max(1,math.ceil(#rows/8))
  page=type(page)=='number' and page%1==0 and page or 1
  page=math.max(1,math.min(page,pages))
  local visible={}
  for i=(page-1)*8+1,math.min(page*8,#rows)do visible[#visible+1]=rows[i] end
  return visible,counts,page,pages,#rows
end
return M
