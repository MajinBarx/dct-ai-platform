-- The player approves two things: code patches and this exact DLL. ModKit owns
-- validation, activation and reversal of both. Disk replacements are inert.
local patches=require("dctmk.patches")
local util=require("dctmk.util")
local M={message="Waiting for ModKit"}
-- Size and offset of every entry in production.json. The first four call platform.dll,
-- the others raise the highest rack mode the game accepts from 2 to 3.
local SITES={{25,0},{62,0},{12,6},{12,10},{1,2},{1,1},{1,3},{1,3}}
-- One DLL call takes several milliseconds, so one answer serves for two seconds.
local KEEP=2
local lib,prepared,group,state,confirmed

local function patchesApproved()
  local text=util.read_file(util.join(patches.mods_dir,"code_patches.txt")) or ""
  for line in text:gmatch("[^\r\n]+") do
    if util.trim((line:gsub("#.*","")))==DCT.mod.id then return true end
  end
  return false
end

local function call(name,text)
  local answer,reason=lib.call(name,text)
  return assert(answer,name..": "..tostring(reason or "refused"))
end

local function prepare()
  -- Ask for the DLL first: its line for dll_mods.txt is then in the log
  -- even while code patches are still off.
  local reason
  lib,reason=DCT.dll("platform.dll")
  if not patchesApproved() then
    M.message="Enable code changes for AI Platform Control in the launcher and restart."
    return
  end
  if not lib then
    M.message=reason=="not approved"
      and "Approve platform.dll: copy its line from UE4SS.log to DCTMods/dll_mods.txt and restart."
      or "platform.dll not loaded: "..tostring(reason)
    return
  end
  local answer,failure=lib.call("ai_bind")
  assert(answer,failure or "Unsupported executable. Requires DCT build 27358307.")
  local replacements={}
  for line in answer:gmatch("[^\n]+") do replacements[#replacements+1]=line end
  assert(#replacements==#SITES,"Unexpected platform.dll answer")
  for i,site in ipairs(SITES) do
    assert(#replacements[i]==site[1]*3-1,"Unexpected platform.dll answer")
  end
  prepared=replacements
end
-- Hash the executable before ModKit registers this mod's patch group.
-- Other mods may request a sync as soon as mods_loaded starts.
local ready,failure=pcall(prepare)

local function bind()
  assert(ready,failure)
  if not prepared then return end
  local target
  for _,g in ipairs(patches.groups) do
    if g.mod==DCT.mod.id and g.file=="production.json" then target=g end
  end
  assert(target and target.state=="loaded" and #target.items==#SITES,"Missing production patch group")
  for i,site in ipairs(SITES) do
    local item=target.items[i]
    assert(item.offset==site[2] and item.expect==item.replace and #item.expect==site[1]*3-1 and
      item.find:sub(site[2]*3+1,(site[2]+site[1])*3-1)==item.expect,
      "Unexpected platform patch layout")
  end
  call("ai_reset")
  for i,bytes in ipairs(prepared) do target.items[i].replace=bytes end
  group=target
  DCT.log("platform.dll bound for build 27358307")
  M.message="Waiting for the host to load a save"
  -- ModKit applies patches at the first map load it sees. A save opened right after the
  -- start is read before that, and its platform racks would turn into Projects racks.
  -- Later syncs keep these patches, or undo them for guests.
  patches.sync(function(id) return id==DCT.mod.id end)
end
DCT.on("mods_loaded",function()
  local ok,err=pcall(bind)
  if not ok then M.message=tostring(err); DCT.warn("%s",M.message) end
end)
function M.newSave()
  state=nil
  if group then call("ai_reset") end
end
DCT.on("map_loaded",M.newSave)
DCT.on("data_reloaded",function()
  group,state=nil,nil
  M.message="Code changes unloaded. Restart the game to resume AI routing."
end)

function M.active()
  if not group then return false end
  if group.state=="failed" then M.message="ModKit rejected the production changes. Check UE4SS.log." end
  local applied=group.state=="active"
  for _,item in ipairs(group.items) do applied=applied and item.active end
  if not applied then
    confirmed,state=nil,nil
    return false
  end
  if not DCT.has_authority() then return false end
  local now=os.time()
  if not state or now-state.at>=KEEP or now<state.at then
    local ok,answer=pcall(call,"ai_state")
    local live,reserved,spent=tostring(answer):match("^([01]) ([%d%.]+) (%d+)$")
    state={at=now,live=ok and live=="1",reserved=tonumber(reserved),spent=tonumber(spent)}
  end
  if not state.live then
    M.message="Routing disabled. Live patch mismatch. Restart the game."
    if confirmed~=false then DCT.warn("%s",M.message) end
    confirmed=false
    return false
  end
  if not confirmed then DCT.log("Verified live rack mode, token split and platform payment instructions") end
  confirmed=true
  return true
end

-- Reserve, spent, and the time these values were read.
function M.read()
  assert(M.active(),M.message)
  return state.reserved,state.spent,state.at
end

function M.setShare(percent)
  assert(M.active(),M.message)
  call("ai_share",("%d"):format(percent))
end

-- Adds a saved balance to whatever has been produced since the load.
function M.restore(reserved,spent)
  call("ai_restore",("%.3f %.0f"):format(reserved,spent))
  state=nil
end
return M
