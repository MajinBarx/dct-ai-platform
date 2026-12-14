-- Loads the packaged mod with the real ModKit outside the game. Started by modkit.py.
local scripts,mods=arg[1],arg[2]
package.path=scripts.."/?.lua;"..package.path
local lines={}
print=function(text) lines[#lines+1]=text end
local function none() end
ExecuteInGameThreadWithDelay=function() return 1 end
LoopInGameThreadWithDelay=ExecuteInGameThreadWithDelay
CancelDelayedAction,FindFirstOf,FindAllOf,StaticFindObject=none,none,none,none
NotifyOnNewObject,RegisterLoadMapPostHook,RegisterKeyBind,RegisterHook=none,none,none,none
Key,ModifierKey=setmetatable({},{__index=function() return 1 end}),{}
local patches,kit=require("dctmk.patches"),require("dctmk.kit")
patches.init(scripts.."/native",mods)
kit.load_all(mods)
for _,group in ipairs(patches.groups) do
  for _,item in ipairs(group.items) do assert(item.replace==item.expect,"patches must stay inert outside the game") end
end
local file=assert(io.open(mods.."/../result.txt","wb"))
file:write(table.concat(lines).."\n"..kit.status_text())
file:close()
