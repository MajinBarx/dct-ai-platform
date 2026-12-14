-- Lab test mod with simulated racks. patched=false behaves like the untouched game.
local keys, timer, events, queue, logs, loaded = {}, nil, {}, {}, {}, {}
local patched, racks, calls, clock = true, {}, 0, 0
os.clock = function() return clock end
local state = { CompanyTokens = 100000, TokenStorage = 100000 }
function state:GetAddress() return 1 end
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
  if mode <= (patched and 3 or 2) then r.PendingRackMode, r.RackMode = mode, mode end
end
local function log(fmt, ...) logs[#logs + 1] = string.format(fmt, ...) end
DCT = { log = log, warn = log, value = function(v) return v end, set = function(o, k, v) o[k] = v end,
  find_all = function() return racks end, game_state = function() return state end,
  player = function() return player end, has_authority = function() return true end,
  is_loaded = function(id) return loaded[id] end,
  after = function(ms, f) queue[#queue + 1] = { ms / 1000, f } end,
  every = function(_, f) timer = f end, key = function(k, _, f) keys[k] = f end, on = function(n, f) events[n] = f end }
dofile("lab/FourthModeTest/main.lua")
local function advance()
  while #queue > 0 do
    local item = table.remove(queue, 1)
    clock = clock + item[1]
    local rate = 0
    for _, r in ipairs(racks) do if r.RackMode == 0 then rate = rate + r:GetTokensPerSecond() end end
    state.CompanyTokens = math.min(state.TokenStorage, state.CompanyTokens + rate * item[1])
    item[2]()
  end
end
local function press(key) keys[key or "F11"](); advance(); return logs[#logs] end
local function has(text, part) assert(text:find(part, 1, true), text) end

has(press(), "Found 0 racks")
local other, test = rack("Node 1", 0), rack("AI-Test", 0)
loaded.PlatformProbe = true; has(press(), "Turn off"); loaded = {}
test.AssignedProjectId = 7; has(press(), "Nothing to do"); test.AssignedProjectId = -1
assert(calls == 0 and state.CompanyTokens == 100000, "nothing may change before the test starts")
keys.F11(); has(press(), "RESULT company tokens +20.00/s in Projects, +10.00/s in mode 3")
assert(test.RackMode == 3 and other.RackMode == 0 and calls == 1, "a second press must not matter")
has(press(), "Nothing to do"); assert(test.RackMode == 3)
timer(); clock = clock + 15; timer(); has(logs[#logs], "Projects racks 10.00/s")
events.game_ready(); has(logs[#logs], "RESULT after loading: AI-Test: mode=AI test")
has(press("F12"), "RESULT switched back: AI-Test: mode=Projects")
state.TokenStorage = 100; has(press(), "token store is full again"); assert(test.RackMode == 0)
state.TokenStorage = 100000
patched = false; has(press(), "the game refused"); assert(test.RackMode == 0)
rack("AI-TEST 2", 0); has(press(), "Found 2 racks")
print("PASS fourth mode lab test")
