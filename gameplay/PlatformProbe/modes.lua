-- Rack modes through the game's own requests. Mode 3 exists only while the code changes are active.
return function(assign,current,player)
  local M={}
  local AI=assign.MODE
  local function controller()
    local pc=player()
    assert(current(pc),"Controller unavailable")
    return pc
  end
  -- Returns how many racks the game accepted.
  function M.assign(list)
    local pc,accepted=controller(),0
    for _,r in ipairs(list) do
      assert(current(r),"Rack no longer available")
      if not assign.assigned(r) then pc:ServerSetRackMode(r,AI) end
      if assign.assigned(r) then accepted=accepted+1 end
    end
    return accepted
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
  return M
end
