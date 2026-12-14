-- Rack modes through the game's own requests. Mode 3 exists only while the code changes are active.
return function(assign,current,player,groups)
  local M={names={"Projects","Mining","Cloud","AI Platform"}}
  local AI=assign.MODE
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
    local pc,accepted,waiting=controller(),0,0
    for _,r in ipairs(list) do
      assert(current(r),"Rack no longer available")
      if not assign.assigned(r) then pc:ServerSetRackMode(r,AI) end
      if assign.assigned(r) then
        accepted=accepted+1
        if r.RackMode~=AI then waiting=waiting+1 end
      end
    end
    return accepted,waiting
  end
  function M.release(list)
    local pc,released=controller(),0
    for _,r in ipairs(list) do
      assert(current(r),"Rack no longer available")
      if assign.assigned(r) then
        pc:ServerSetRackMode(r,0)
        if not assign.assigned(r) then released=released+1 end
      end
    end
    return released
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
    return "Requested "..M.names[mode+1]
  end
  return M
end
