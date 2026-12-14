-- Rack modes through the game's own requests. Mode 3 exists only while the code changes are active.
-- In co-op a guest can only ask: the host decides, and the game sends the new mode back.
return function(assign,current,player,host)
  local M={}
  local AI=assign.MODE
  -- The game closes a connection that gets too many requests at once.
  local BATCH,PATIENCE,SHOWN=5,6,12
  local queue,asked,at={},{},0
  local function controller()
    local pc=player()
    assert(current(pc),"Controller unavailable")
    return pc
  end
  local function settled(r,on) return assign.assigned(r)==on end
  local function ask(list,on)
    at=os.time()
    for _,r in ipairs(list) do
      -- The last wish for a rack counts.
      local address=r:GetAddress()
      for _,items in ipairs({queue,asked}) do
        for i=#items,1,-1 do if items[i].address==address then table.remove(items,i) end end
      end
      local item={r=r,address=address,on=on}
      queue[#queue+1],asked[#asked+1]=item,item
    end
    return #list
  end
  local function change(list,on)
    local pc,open=controller(),{}
    for _,r in ipairs(list) do
      assert(current(r),"Rack no longer available")
      if not settled(r,on) then open[#open+1]=r end
    end
    if not host() then return ask(open,on) end
    local done=on and #list-#open or 0
    for _,r in ipairs(open) do
      pc:ServerSetRackMode(r,on and AI or 0)
      if settled(r,on) then done=done+1 end
    end
    return done
  end
  -- Both return how many racks the game accepted, or for a guest, how many it was asked for.
  function M.assign(list) return change(list,true) end
  function M.release(list) return change(list,false) end
  -- Sends the next requests of a guest.
  function M.tick()
    if #queue==0 then return end
    local pc=player()
    if not current(pc) then queue={}; return end
    for _=1,math.min(BATCH,#queue) do
      local item=table.remove(queue,1)
      if current(item.r) then pc:ServerSetRackMode(item.r,item.on and AI or 0) end
    end
    at=os.time()
  end
  -- What became of a guest's request, or nil.
  function M.status()
    for i=#asked,1,-1 do
      local item=asked[i]
      if not current(item.r) or settled(item.r,item.on) then table.remove(asked,i) end
    end
    local waited=os.time()-at
    if #queue==0 and waited>SHOWN then asked={} end
    if #asked==0 then return end
    if #queue>0 or waited<PATIENCE then return "Waiting for the host: "..#asked.." racks" end
    return "The host did not switch "..#asked.." racks. Does the host use the same version of this mod?"
  end
  function M.clear() queue,asked={},{} end
  return M
end
