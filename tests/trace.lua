local keys, logs, unregisters = {}, {}, 0
local timer, pre, post
local hook_available = true
local class = {IsValid=function() return true end}
function class:GetFName() return {ToString=function() return "DCTGameState" end} end
local state = {CompanyTokens=100, IsValid=function() return true end, GetClass=function() return class end}
local rack = {IsValid=function() return true end,GetTokensPerSecond=function() return 2 end}
local function param(value) return {get=function() return value end} end
function StaticFindObject() return hook_available and class or nil end
function RegisterHook(_, p, q) pre, post = p, q; return 1, 2 end
function UnregisterHook(_, a, b) assert(a==1 and b==2); unregisters=unregisters+1 end
local config, panel = {}, nil
package.loaded.company_panel = { start = function(options) panel = options end }
DCT = {
  config=function(defaults)
    for key,value in pairs(config) do defaults[key]=value end
    return defaults
  end,
  on=function() end,
  key=function(key,_,fn) keys[key]=fn end,
  log=function(fmt,...) logs[#logs+1]=fmt:format(...) end,
  warn=function(fmt,...) error(fmt:format(...)) end,
  game_state=function() return state end,
  find_all=function() return {rack} end,
  every=function(ms, fn) assert(ms==1000); timer=fn end,
}
local function saw(value)
  for _,log in ipairs(logs) do if log:find(value,1,true) then return true end end
  return false
end
dofile("PlatformProbe/main.lua")
assert(panel==nil,"Release mode must leave the Company header alone")
local file=assert(io.open("PlatformProbe/main.lua","r"))
local source=file:read("*a")
file:close()
local dev,count=source:gsub('local BUILD_MODE = "release"','local BUILD_MODE = "dev-test"')
assert(count==1)
assert((loadstring or load)(dev))()
assert(panel.render():find("Company token balance: 100",1,true))
panel.action()
pre(param(state),param(4),param(0))
state.CompanyTokens=104
post(param(state))
for i=1,14 do assert(not timer()) end
assert(timer())
assert(saw("args=[4, 0] balance_before=100"))
assert(saw("CREDIT #1 balance_after=104"))
assert(saw("TRACE end reason=capture complete calls=1 balance_start=100 balance_end=104"))
assert(unregisters==1)
assert(panel.render():find("Balance: 100 to 104",1,true))
hook_available=false
keys.F2()
state.CompanyTokens=112
for i=1,14 do assert(not timer()) end
assert(timer())
assert(saw("TRACE end reason=capture complete calls=0 balance_start=104 balance_end=112"))
assert(unregisters==1)
hook_available=true
keys.F2(); keys.F2()
assert(saw("reason=manual stop"))
assert(unregisters==2 and timer())
print("Trace tests passed: credits, balance-only production, timed cleanup and manual stop.")

logs = {}
config = {trace_seconds=5, detailed_credits=0}
dofile("PlatformProbe/main.lua")
keys.F2()
pre(param(state),param(1),param(0))
post(param(state))
for i=1,4 do assert(not timer()) end
assert(timer())
assert(saw("duration=5s") and saw("calls=1") and not saw("CREDIT #"))

logs = {}
config = {trace_seconds=1, detailed_credits="bad"}
dofile("PlatformProbe/main.lua")
keys.F2()
pre(param(state),param(1),param(0))
post(param(state))
assert(saw("duration=15s") and saw("CREDIT #1"))
keys.F2()
print("AI diagnostics config: custom timer, quiet credits and invalid-value fallback passed.")
