-- Keeps the reserve across save, load and game restarts. See ledger.lua.
local ledger=require("ledger")
local patches=require("dctmk.patches")
local util=require("dctmk.util")
local INTERVAL=10    -- seconds between checkpoints
local MAX_LINES=3000

-- share() returns the percentage for the platform, share(n) sets it.
return function(bridge,gameState,hasRacks,share)
  -- Next to the mod folders, because updating a mod replaces its folder.
  local path=util.join(patches.mods_dir,"_"..DCT.mod.id.."_reserve.txt")
  local sessions=ledger.decode(util.read_file(path))
  local session,decided,nextWrite,last,written,warned

  local lines=0
  for _,s in ipairs(sessions) do lines=lines+#s end
  if lines>MAX_LINES then
    sessions=ledger.compact(sessions)
    util.write_file(path,ledger.dump(sessions))
  end

  local function restart() session,decided,nextWrite,last=nil,false,0,nil end
  restart()

  local function counters(gs)
    local platform=gs.Platform
    local state=platform and platform:IsValid() and platform.State
    local name=state and DCT.value(state.Name)
    return {costs=gs.TotalRunningCosts,income=gs.TotalAutomaticIncome,resale=gs.TotalTokenResale,
      earned=state and state.TotalEarned or 0,
      name=type(name)=="string" and name:gsub("%c"," ") or ""}
  end

  local function tick()
    local gs=gameState()
    if not gs or not bridge.active() then return end
    local now=counters(gs)
    if not decided then
      -- All zero: the save is not loaded yet, or the company is brand new.
      if now.costs+now.income+now.resale+now.earned==0 then return end
      decided=true
      local found=ledger.find(sessions,now)
      if found then
        bridge.restore(found.reserved,found.spent)
        share(found.share)
        DCT.log("Restored the platform reserve: %.0f tokens, %.0f spent, %d%% for the platform",
          found.reserved,found.spent,found.share)
      end
    end
    local time=os.time()
    now.share=share()
    -- A new percentage is written at once, so a save made right after it finds it.
    if time<nextWrite and now.share==written then return end
    nextWrite,written=time+INTERVAL,now.share
    now.reserved,now.spent=bridge.read()
    if now.reserved+now.spent<1 and now.share==50 and not last and not hasRacks() then return end
    if not session then
      session={id=("%d-%d"):format(time,#sessions+1)}
      sessions[#sessions+1]=session
    end
    local line=ledger.encode(session.id,now)
    if line==last then return end
    local file=assert(io.open(path,"a"))
    file:write(line,"\n")
    file:close()
    last=line
    table.insert(session,now)
  end
  DCT.every(500,function()
    local ok,err=pcall(tick)
    if not ok and not warned then
      warned=true
      DCT.warn("The platform reserve is not being saved: %s",tostring(err))
    end
  end)
  return restart
end
