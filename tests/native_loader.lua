-- Run with the Windows x64 Lua host outside DCT. No patch is applied.
local root=assert(arg[1])
local function entry(name) return assert(package.loadlib(root.."/platform.dll",name)) end
local bind,reset,stats,digit=entry("ai_bind"),entry("ai_reset"),entry("ai_stats"),entry("ai_digit")
assert(not bind(true),"foreign host must reject gameplay")
reset()
stats()
for i=1,32 do assert(select("#",digit(0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15))==1) end
print("Packaged DLL loaded. Non-game host rejected, stats and reset exports callable.")
if not arg[2] then return end
package.path=arg[2].."/?.lua;"..root.."/?.lua;"..package.path
local util=require("dctmk.util")
local patches=require("dctmk.patches")
local function read(path)
  local f=assert(io.open(path,"rb"))
  local text=f:read("*a")
  f:close()
  return text
end
-- Lua 5.1 compatibility for the offline runner only.
math.tointeger=math.tointeger or function(x) return x end
util.read_file=read
local json
if _VERSION=="Lua 5.1" then
  -- These patch entries are ASCII. Reject escaped Unicode in this runner
  -- because the installed decoder uses Lua 5.3 bit operators for it.
  local source=read(arg[2].."/dctmk/json.lua")
  source=source:gsub("local function utf8_char.-local parse_value","local function utf8_char() error('ASCII only') end local parse_value")
  source=source:gsub("<< 10","* 1024")
  json=assert(loadstring(source))()
else
  json=require("dctmk.json")
end
assert(patches.load_file("PlatformProbe",root.."/patches/production.json",json)==2)
local group=patches.groups[1]
assert(group.file=="production.json" and group.state=="loaded")
local approved=false
patches.mods_dir=root
util.read_file=function(path)
  assert(path==root.."/code_patches.txt")
  return approved and "PlatformProbe\n" or "# PlatformProbe"
end
local handlers={}
DCT={mod={id="PlatformProbe",dir=root},on=function(n,f) handlers[n]=f end,warn=function() end}
local b=require("bridge")
handlers.mods_loaded()
assert(not b.active() and b.message:find("Enable code changes"))
approved=true
handlers.mods_loaded()
assert(not b.active() and b.message:find("Unsupported executable"),b.message)
for _,item in ipairs(group.items) do assert(item.replace==item.expect) end
print("Installed ModKit decoded the two-site group. Both guards left stock bytes intact.")
