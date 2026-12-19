local M={}
function M.next(items,state,done,blocked,resolved)
 for _,previous in ipairs(items)do
  if tostring(previous.id):find('c_ironclad_',1,true)==1 and state(previous.id)==1 and done(previous) then
   for _,candidate in ipairs(items)do
    if candidate.followPrev==previous.id and state(candidate.id)==0 and not blocked(candidate) and not resolved(candidate) then
     return previous,candidate
    end
   end
  end
 end
end
return M
