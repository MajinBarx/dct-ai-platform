-- Lab test mod with simulated racks. patched=false behaves like the untouched game.
local key, timer, events, after, logs, loaded = nil, nil, {}, nil, {}, {}
local patched, racks, calls = true, {}, 0
local state = { CompanyTokens = 1000, GetAddress = function() return 1 end }
local function rack(name, mode)
  local r = { CustomRackName = name, RackMode = mode, PendingRackMode = mode, AssignedProjectId = -1, bPoweredOn = true }
  function r:GetTokensPerSecond() return 10 end
  function r:IsValid() return true end
  racks[#racks + 1] = r
  return r
end
local player = {}
function player:ServerSetRackMode(r, mode)
  calls = calls + 1
  if mode > (patched and 3 or 2) then return end
  r.PendingRackMode = mode
  if r.AssignedProjectId == -1 then r.RackMode = mode end
end
local function log(fmt, ...) logs[#logs + 1] = string.format(fmt, ...) end
DCT = { log = log, warn = log, value = function(v) return v end,
  find_all = function() return racks end, game_state = function() return state end,
  player = function() return player end, has_authority = function() return true end,
  is_loaded = function(id) return loaded[id] end, after = function(_, f) after = f end,
  every = function(_, f) timer = f end, key = function(_, _, f) key = f end, on = function(n, f) events[n] = f end }
dofile("lab/FourthModeTest/main.lua")
local function press() after = nil; key(); if after then after() end; return logs[#logs] end
local function has(text, part) assert(text:find(part, 1, true), text) end

has(press(), "Found 0 racks")
local other, test = rack("Node 1", 0), rack("AI-TEST", 0)
loaded.PlatformProbe = true; has(press(), "Turn off"); loaded = {}
assert(calls == 0)
has(press(), "RESULT switched to AI test")
assert(test.RackMode == 3 and other.RackMode == 0, "only the test rack may change")
timer(); state.CompanyTokens = 1200
local t = os.clock(); while os.clock() - t < 0.05 do end
timer(); has(logs[#logs], "Projects racks 10.00/s")
events.game_ready(); has(logs[#logs], "RESULT after loading: AI-TEST: mode=AI test")
has(press(), "RESULT switched to Projects")
test.AssignedProjectId = 7; has(press(), "waiting for the running project")
has(press(), "RESULT switched to Projects")
test.AssignedProjectId, patched = -1, false
has(press(), "the game refused"); assert(test.RackMode == 0)
rack("AI-TEST 2", 0); has(press(), "Found 2 racks")
print("PASS fourth mode lab test")
