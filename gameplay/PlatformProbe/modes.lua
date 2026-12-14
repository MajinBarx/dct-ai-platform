-- Rack modes through the game's own requests. Mode 3 exists only while the code changes are active.
return function(assign,current,player,groups,share)
  local M={names={"Projects","Mining","Cloud","AI Platform"}}
  local AI=assign.MODE
  local refused={}
  DCT.on("map_loaded",function() refused={} end)
  local function scope(rack,id)
    if rack then
      assert(current(rack),"Rack no longer available")
      return {rack}
    end
    local _,byId=groups()
    return assert(byId[id],"Group no longer available")
  end
  local function controller()
    local pc=player()
    assert(current(pc),"Controller unavailable")
    return pc
  end
  -- The mode shown for these racks, 4 while one still finishes a project before
  -- AI Platform, or nil when they differ.
  function M.selected(list)
    local selected
    for _,r in ipairs(list) do
      if not current(r) then return end
      local mode=r.PendingRackMode
      if mode==AI and r.RackMode~=AI then mode=4 end
      if selected==3 and mode==4 or selected==4 and mode==3 then mode=4
      elseif selected and mode~=selected then return end
      selected=mode
    end
    return selected
  end
  -- Returns how many racks the game accepted and how many wait for a project.
  function M.assign(list)
    local pc,pct=controller(),share()
    local accepted,waiting={},0
    for _,r in ipairs(list) do
      assert(current(r),"Rack no longer available")
      if not assign.assigned(r) then pc:ServerSetRackMode(r,AI) end
      if assign.assigned(r) then
        accepted[#accepted+1]=r
        if r.RackMode~=AI then waiting=waiting+1 end
      end
    end
    assign.label(accepted,pct)
    return #accepted,waiting
  end
  function M.release(list)
    local pc,released=controller(),{}
    for _,r in ipairs(list) do
      assert(current(r),"Rack no longer available")
      if assign.assigned(r) then pc:ServerSetRackMode(r,0) end
      if not assign.assigned(r) then released[#released+1]=r end
    end
    assign.label(released,nil)
    return #released
  end
  function M.choose(rack,id,mode)
    local list=scope(rack,id)
    if mode==AI then
      local accepted,waiting=M.assign(list)
      assert(accepted>0,"The game refused AI Platform for "..(rack and "this rack." or "this group."))
      if accepted<#list then return ("AI Platform: %d of %d racks"):format(accepted,#list) end
      return waiting>0 and "AI Platform starts after the running project" or "Selected AI Platform"
    end
    assert(mode==0 or mode==1 or mode==2,"Unknown workload")
    local pc=controller()
    if rack then pc:ServerSetRackMode(rack,mode) else pc:ServerSetRackGroupMode(id,mode) end
    -- Only racks the game really switched lose their assignment.
    local released={}
    for _,r in ipairs(list) do
      if current(r) and not assign.assigned(r) then released[#released+1]=r end
    end
    assign.label(released,nil)
    return "Requested "..M.names[mode+1]
  end
  -- Keeps name and mode of one rack in step: assignments from 0.3.0 and from saves opened
  -- without the mod, renamed or copied racks, and modes changed outside this mod.
  function M.repair(r)
    local pct=assign.read(r)
    if assign.assigned(r) then
      if not pct then assign.label({r},share()) end
    elseif pct and r.RackMode==0 and r.PendingRackMode==0 then
      local key=r:GetAddress()
      if refused[key] then return end
      controller():ServerSetRackMode(r,AI)
      if assign.assigned(r) then
        assign.label({r},pct)
        return true
      end
      refused[key]=true
      DCT.warn("The game refused AI Platform for rack %s",tostring(select(3,assign.read(r))))
    elseif pct then
      assign.label({r},nil)
    end
  end
  return M
end
