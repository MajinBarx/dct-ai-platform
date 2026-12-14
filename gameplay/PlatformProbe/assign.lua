-- AI Platform is rack mode 3. The game saves it with the rack, see docs/fourth-mode.md.
local M={MODE=3}
function M.group(id)
  if not id or id==0 then return "Ungrouped" end
  return "Group "..(id>=1 and id<=26 and string.char(64+id) or tostring(id))
end
-- Platform racks, including those still finishing a project.
function M.assigned(r) return r.PendingRackMode==M.MODE end
function M.available(r) return r:GetTokensPerSecond()>0 or M.assigned(r) end
function M.eligible(r)
  return r.RackMode==0 and r.PendingRackMode==0 and r.AssignedProjectId==-1
end
return M
