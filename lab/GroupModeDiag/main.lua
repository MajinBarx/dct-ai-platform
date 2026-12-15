-- Changes nothing. Logs who asks for a group or rack mode and how each rack's mode changes.
local PC="/Script/AITycoon.DCTPlayerController:"
local function get(p) local ok,v=pcall(function() return p:get() end); return ok and v or p end
local function n(v) local ok,r=pcall(function() return tostring(v) end); return ok and r or "?" end
local t0=os.clock()
local function stamp() return ("%7.2f"):format(os.clock()-t0) end

DCT.hook(PC.."ServerSetRackGroupMode",function(_,group,mode)
  DCT.log("%s REQUEST group=%s mode=%s",stamp(),n(get(group)),n(get(mode)))
end)
DCT.hook(PC.."ServerSetRackMode",function(_,rack,mode)
  local r=get(rack)
  local name=pcall(function() return r:GetFName():ToString() end) and r:GetFName():ToString() or "?"
  DCT.log("%s REQUEST rack=%s mode=%s",stamp(),name,n(get(mode)))
end)

local seen={}
DCT.every(250,function()
  for _,r in ipairs(DCT.find_all("DCTServerRack") or {}) do
    local ok,line=pcall(function()
      return ("mode=%d pending=%d group=%d project=%d"):format(r.RackMode,r.PendingRackMode,r.RackGroup,r.AssignedProjectId)
    end)
    if ok then
      local key=r:GetAddress()
      if seen[key]~=line then
        if seen[key] then DCT.log("%s RACK %s %s (was %s)",stamp(),r:GetFName():ToString(),line,seen[key]) end
        seen[key]=line
      end
    end
  end
end)
DCT.on("map_loaded",function() seen={}; DCT.log("%s map loaded, watching racks",stamp()) end)
DCT.log("watching group and rack mode requests")
