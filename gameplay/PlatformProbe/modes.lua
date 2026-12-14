-- Only the three game-defined values may cross the RPC boundary.
return function(assign,current,player,groups,share)
  local M={names={"Projects","Mining","Cloud","AI Platform"}}
  local waiting={}
  DCT.on("map_loaded",function() waiting={} end)
  local function scope(rack,id)
    if rack then
      assert(current(rack),"Rack no longer available")
      return {rack}
    end
    local _,byId=groups()
    return assert(byId[id],"Group no longer available")
  end
  local function cancel(list)
    for _,r in ipairs(list) do
      local request=waiting[r:GetAddress()]
      if request then
        for _,addr in ipairs(request.keys) do waiting[addr]=nil end
      end
    end
  end
  function M.selected(list)
    local selected
    for _,r in ipairs(list) do
      if not current(r) then return end
      local mode=r.PendingRackMode
      if waiting[r:GetAddress()] then mode=4
      elseif assign.read(r)~=nil and r.bAssignmentPinned and assign.eligible(r) then mode=3 end
      if selected and mode~=selected then return end
      selected=mode
    end
    return selected
  end
  function M.choose(rack,id,mode)
    local list=scope(rack,id)
    local pc=player()
    assert(current(pc),"Controller unavailable")
    local function stock(value)
      if rack then pc:ServerSetRackMode(rack,value)
      else pc:ServerSetRackGroupMode(id,value) end
    end
    if mode~=3 then
      assert(mode==0 or mode==1 or mode==2,"Unknown workload")
      local wasAI=M.selected(list)==3
      if not (mode==0 and wasAI) then stock(mode) end
      cancel(list)
      local release={}
      for _,r in ipairs(list) do
        if current(r) and assign.read(r)~=nil and (mode==0 or r.PendingRackMode==mode or r.RackMode==mode) then
          table.insert(release,r)
        end
      end
      assign.change(release,nil)
      return "Requested "..M.names[mode+1]
    end
    local transition=false
    if M.selected(list)==3 then return "AI Platform already active" end
    for _,r in ipairs(list) do
      assert(r.AssignedProjectId==-1,"Clear active projects first.")
      assert(r.RackMode==r.PendingRackMode,"Wait for the current mode switch.")
      assert(r.RackMode~=0 or assign.available(r),"No output. Check the group or rack.")
      if r.RackMode~=0 then transition=true end
    end
    cancel(list)
    if not transition then
      assign.change(list,share())
      return "Selected AI Platform"
    end
    -- The game owns warmup. Do not reserve any output until all members
    -- have completed the handoff and are eligible together.
    stock(0)
    local request={keys={},list=list,id=id,expires=os.time()+120}
    for _,r in ipairs(list) do
      local addr=r:GetAddress()
      table.insert(request.keys,addr)
      waiting[addr]=request
    end
    return "Switching to AI Platform"
  end
  function M.advance(enabled,run)
    if not next(waiting) then return end
    if not enabled then waiting={}; return end
    local seen={}
    for _,request in pairs(waiting) do
      if not seen[request] then
        seen[request]=true
        local ready,stale=true,os.time()>=request.expires
        for _,r in ipairs(request.list) do
          if not current(r) or r.AssignedProjectId~=-1 or
             (request.id and r.RackGroup~=request.id) then stale=true; break end
          if not assign.eligible(r) or not assign.available(r) then ready=false end
        end
        if ready and not stale and request.id then
          local _,byId=groups()
          stale=#(byId[request.id] or {})~=#request.list
        end
        if ready or stale then
          for _,addr in ipairs(request.keys) do waiting[addr]=nil end
          if not stale then
            run(function()
              assign.change(request.list,share())
              return "Selected AI Platform"
            end)
          end
        end
      end
    end
  end
  function M.pending() return next(waiting)~=nil end
  return M
end
