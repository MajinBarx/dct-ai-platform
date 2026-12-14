-- Use the stock saved rack label and pin. A real project, pending
-- transition, mining or cloud reservation always takes precedence.
local M={}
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
function M.available(r)
  -- A zero rate alone cannot distinguish storage from disconnected compute.
  return r:GetTokensPerSecond()>0 or M.read(r)~=nil
end
function M.eligible(r)
  return r.RackMode==0 and r.PendingRackMode==0 and r.AssignedProjectId==-1
end
local function write(r,name,pin)
  if not pcall(function() r.CustomRackName=FString(name) end) then r.CustomRackName=name end
  r.bAssignmentPinned=pin
  assert(getName(r)==name and r.bAssignmentPinned==pin,"Rack rejected the change")
end
function M.change(list,pct)
  assert(pct==nil or (pct>=0 and pct<=100 and pct%1==0),"Invalid percentage")
  local changes={}
  for _,r in ipairs(list) do
    assert(r:IsValid(),"Rack removed. Refresh the list.")
    local old,pin,name=M.read(r)
    if pct~=nil then
      assert(M.available(r),"No token output. Connect a producing rack first.")
      assert(M.eligible(r),"Clear active projects, Mining or Cloud and wait for mode changes first.")
    end
    if pct~=nil or old then
      local newName=pct and ("[AI%s%03d%%] %s"):format(pin and ":" or " ",pct,name) or name
      local nextPin=pin
      if pct then nextPin=true end
      changes[#changes+1]={rack=r,old=getName(r),oldPin=r.bAssignmentPinned,name=newName,pin=nextPin}
    end
  end
  for i,item in ipairs(changes) do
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
