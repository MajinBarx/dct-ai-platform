-- AI Platform is rack mode 3. The share of its output that goes to the platform is kept in
-- the saved rack name: "[AI 050%] Name". A ":" instead of the first space means that the
-- rack was pinned before. The name also brings the assignment back after the save was
-- opened without this mod, because the game then turns mode 3 into Projects.
local M={MODE=3}
local function getName(r)
  return r.CustomRackName:ToString()
end
function M.read(r)
  local original=getName(r)
  local pin,pct,name=original:match("^%[AI([ :])(%d%d%d)%%%] (.*)$")
  pct=tonumber(pct)
  if not pct or pct>100 then return nil,r.bAssignmentPinned,original end
  return pct,pin==":",name
end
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
local function write(r,name,pin)
  if not pcall(function() r.CustomRackName=FString(name) end) then r.CustomRackName=name end
  r.bAssignmentPinned=pin
  assert(getName(r)==name and r.bAssignmentPinned==pin,"Rack rejected the change")
end
-- Writes the share into the names, or restores name and pin when pct is nil.
function M.label(list,pct)
  assert(pct==nil or (pct>=0 and pct<=100 and pct%1==0),"Invalid percentage")
  local changes={}
  for _,r in ipairs(list) do
    assert(r:IsValid(),"Rack removed. Refresh the list.")
    local old,pin,name=M.read(r)
    if pct and pct~=old then
      changes[#changes+1]={rack=r,name=("[AI%s%03d%%] %s"):format(pin and ":" or " ",pct,name),pin=r.bAssignmentPinned}
    elseif not pct and old then
      changes[#changes+1]={rack=r,name=name,pin=pin}
    end
  end
  for i,item in ipairs(changes) do
    item.old,item.oldPin=getName(item.rack),item.rack.bAssignmentPinned
    local ok,err=pcall(write,item.rack,item.name,item.pin)
    if not ok then
      local restored=true
      for j=i,1,-1 do
        local previous=changes[j]
        if not pcall(write,previous.rack,previous.old,previous.oldPin) then restored=false end
      end
      assert(restored,"Could not restore every rack. Reload without saving.")
      error(err)
    end
  end
  return #changes
end
return M
