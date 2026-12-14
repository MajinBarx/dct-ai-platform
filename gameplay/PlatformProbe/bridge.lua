-- The launcher approves the whole mod. ModKit owns validation, activation
-- and reversal of both entries together. Disk replacements are inert.
local patches=require("dctmk.patches")
local util=require("dctmk.util")
local M={message="Waiting for ModKit"}
local group,stats,digit,reset,verify,prepared,confirmed
local function approved()
  local text=util.read_file(util.join(patches.mods_dir,"code_patches.txt")) or ""
  for line in text:gmatch("[^\r\n]+") do
    if util.trim((line:gsub("#.*","")))==DCT.mod.id then return true end
  end
  return false
end
local function byte()
  local function nibble()
    local n=select("#",digit(0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15))
    assert(n>0 and n<=16,"Missing platform data")
    return n-1
  end
  local high=nibble()
  return high*16+nibble()
end
local function prepare()
  if not approved() then
    M.message="Enable code changes for AI Platform Control in the launcher and restart."
    return
  end
  local dll=util.join(DCT.mod.dir,"platform.dll"):gsub("/","\\")
  local function entry(name)
    return assert(package.loadlib(dll,name))
  end
  local bindNative=entry("ai_bind")
  assert(bindNative(true),"Unsupported executable. Requires DCT build 27358307.")
  digit,stats,reset=entry("ai_digit"),entry("ai_stats"),entry("ai_reset")
  verify=entry("ai_active")
  local replacements={}
  for i,size in ipairs({33,62}) do
    local bytes={}
    for j=1,size do bytes[j]=("%02X"):format(byte()) end
    replacements[i]=table.concat(bytes," ")
  end
  prepared=replacements
end
-- Hash the executable before ModKit registers this mod's patch group.
-- Other mods may request a sync as soon as mods_loaded starts.
local ready,reason=pcall(prepare)
local function bind()
  assert(ready,reason)
  if not prepared then return end
  local target
  for _,g in ipairs(patches.groups) do
    if g.mod==DCT.mod.id and g.file=="production.json" then target=g end
  end
  assert(target and target.state=="loaded" and #target.items==2,"Missing production patch group")
  for i,size in ipairs({33,62}) do
    local item=target.items[i]
    assert(item.offset==0 and item.expect==item.find and item.expect==item.replace and #item.expect==size*3-1,
      "Unexpected platform patch layout")
  end
  local replacements=prepared
  reset()
  target.items[1].replace,target.items[2].replace=replacements[1],replacements[2]
  group=target
  DCT.log("platform.dll bound for build 27358307")
  M.message="Waiting for the host to load a save"
end
DCT.on("mods_loaded",function()
  local ok,err=pcall(bind)
  if not ok then M.message=tostring(err); DCT.warn("%s",M.message) end
end)
function M.newSave() if reset then reset() end end
DCT.on("map_loaded",M.newSave)
DCT.on("data_reloaded",function()
  group=nil
  M.message="Code changes unloaded. Restart the game to resume AI routing."
end)
function M.active()
  if not group then return false end
  if group.state=="failed" then M.message="ModKit rejected the production changes. Check UE4SS.log." end
  if group.state~="active" or not group.items[1].active or not group.items[2].active then
    confirmed=nil
    return false
  end
  if not DCT.has_authority() then return false end
  if not verify(true) then
    M.message="Routing disabled. Live patch mismatch. Restart the game."
    if confirmed~=false then DCT.warn("%s",M.message) end
    confirmed=false
    return false
  end
  if not confirmed then DCT.log("Verified live rack split and platform payment instructions") end
  confirmed=true
  return true
end
function M.read()
  assert(M.active(),M.message)
  stats()
  local function number()
    local n=0
    for i=0,7 do n=n+byte()*256^i end
    return n
  end
  return number(),number()
end
return M
