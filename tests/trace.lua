local searches=0
local keys, logs, unregisters = {}, {}, 0
local timer, pre, post
local timers,hooks,events=0,0,{}
local hook_available = true
local class = {IsValid=function() return true end}
function class:GetFName() return {ToString=function() return "DCTGameState" end} end
local state = {CompanyTokens=100, IsValid=function() return true end, GetClass=function() return class end}
local rack = {IsValid=function() return true end,GetTokensPerSecond=function() return 2 end}
local function param(value) return {get=function() return value end} end
function StaticFindObject() return hook_available and class or nil end
function RegisterHook(_, p, q) hooks=hooks+1; assert(hooks==1); pre, post = p, q; return 1, 2 end
function UnregisterHook(_, a, b) assert(a==1 and b==2); hooks=hooks-1; unregisters=unregisters+1 end
local config, panel = {}, nil
package.loaded.company_panel = { start = function(options) panel = options end }
DCT = {
  config=function(defaults)
    for key,value in pairs(config) do defaults[key]=value end
    return defaults
  end,
  on=function(name,fn) events[name]=fn end,
  key=function(key,_,fn) keys[key]=fn end,
  log=function(fmt,...) logs[#logs+1]=fmt:format(...) end,
  warn=function(fmt,...) logs[#logs+1]=fmt:format(...) end,
  game_state=function() return state end,
  find_all=function() searches=searches+1; return {rack} end,
  every=function(ms, fn) assert(ms==1000); timer=fn; timers=timers+1 end,
}
local function saw(value)
  for _,log in ipairs(logs) do if log:find(value,1,true) then return true end end
  return false
end
dofile("PlatformProbe/main.lua")
assert(not panel and timers==1)
keys.F2()
pre(param(state),param(4),param(0))
state.CompanyTokens=104
post(param(state))
for i=1,15 do timer() end
assert(saw("CREDIT #1 amount=4 source=0") and saw("balance_end=104"))
assert(hooks==0 and unregisters==1 and searches==0)
for i=1,20 do keys.F2(); keys.F2(); timer() end
assert(timers==1 and hooks==0 and unregisters==21)

config={show_tab_panel=true,trace_seconds=5,detailed_credits=0}
logs={}
dofile("PlatformProbe/main.lua")
assert(panel.title=="AI Token Diagnostics" and panel.glyph and timers==2)
assert(panel.render().supply[3].cells[1]:find("Ctrl+F2",1,true))
panel.action()
for i=1,12 do pre(param(state),param(i),param(3)); post(param(state)) end
local rows=panel.render().supply
assert(rows[4].cells[1]=="3" and rows[4].cells[2]=="12" and rows[13].cells[2]=="3")
keys.F2()
assert(hooks==0 and saw("calls=12") and not saw("CREDIT #"))
keys.F2(); panel.action()
assert(hooks==0 and timers==2)
hook_available=false
panel.action()
state.CompanyTokens=200
for i=1,5 do timer() end
assert(hooks==0 and saw("capture complete calls=0") and panel.render().supply[3].cells[1]:find("unavailable"))
assert(panel.render().supply[4].cells[1]:find("Net change   +96",1,true))
hook_available=true
panel.action()
pre(param(state),nil,param(0))
timer()
assert(hooks==0 and saw("trace error"))
keys.F2(); events.map_loaded()
assert(hooks==0 and not saw("CREDIT #") and timers==2)
config={trace_seconds=1,detailed_credits="bad"}
logs={}
dofile("PlatformProbe/main.lua")
keys.F2(); pre(param(state),param(1),param(0)); timer()
assert(saw("duration=15s") and saw("CREDIT #1"))
keys.F2()
assert(hooks==0)
print("Opt-in page, shared timer, 20 restarts, simulated callback arguments, expiry, missing hook, error and map cleanup passed.")
