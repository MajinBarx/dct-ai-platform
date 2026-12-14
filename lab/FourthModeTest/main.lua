-- Lab test for docs/fourth-mode.md. Moves the rack whose name starts with "AI-TEST" from
-- Projects to the unused rack mode 3 and logs what the company earns before and after.
local MODE, PREFIX, SECONDS = 3, "AI-TEST", 15
local NAMES = { [0] = "Projects", [1] = "Mining", [2] = "Cloud", [3] = "AI test" }

local function test_racks()
  local out = {}
  for _, rack in ipairs(DCT.find_all("DCTServerRack") or {}) do
    if tostring(DCT.value(rack.CustomRackName)):sub(1, #PREFIX):upper() == PREFIX then out[#out + 1] = rack end
  end
  return out
end

local function describe(rack)
  return ("%s: mode=%s pending=%s project=%s powered=%s output=%.2f/s"):format(
    tostring(DCT.value(rack.CustomRackName)), NAMES[rack.RackMode] or tostring(rack.RackMode),
    NAMES[rack.PendingRackMode] or tostring(rack.PendingRackMode), tostring(rack.AssignedProjectId),
    tostring(rack.bPoweredOn), rack:GetTokensPerSecond())
end

local last -- previous measurement
local running = false

local function measure()
  if running then return end
  local state = DCT.game_state()
  local racks = state and test_racks() or {}
  if #racks == 0 then last = nil; return end
  local now = { tokens = state.CompanyTokens, time = os.clock(), world = state:GetAddress() }
  local projects = 0
  for _, rack in ipairs(DCT.find_all("DCTServerRack")) do
    if rack.RackMode == 0 then projects = projects + rack:GetTokensPerSecond() end
  end
  for _, rack in ipairs(racks) do DCT.log("%s", describe(rack)) end
  if last and last.world == now.world and now.time > last.time then
    DCT.log("company tokens %+.2f/s, output of all Projects racks %.2f/s",
      (now.tokens - last.tokens) / (now.time - last.time), projects)
  end
  last = now
end

-- Logs why a key press did nothing, or returns the test rack and the player.
local function ready()
  if DCT.is_loaded("PlatformProbe") then
    DCT.warn("Turn off AI Platform Control first. It replaces the rack menu and would spoil the test.")
    return
  end
  if not DCT.has_authority() then DCT.warn("Only works in single player or for the host."); return end
  local player, racks = DCT.player(), test_racks()
  if not player or not DCT.game_state() then DCT.warn("Load the copied test save first."); return end
  if #racks ~= 1 then
    DCT.warn("Found %d racks named %s..., need exactly one. Rename one rack in the game.", #racks, PREFIX)
    return
  end
  return racks[1], player
end

local function step(fn)
  return function(...)
    local ok, e = pcall(fn, ...)
    if not ok then running = false; DCT.warn("RESULT test stopped: %s", tostring(e)) end
  end
end

-- A full token store hides what the racks earn. So half of it is emptied before each window.
local function window(rack, done)
  local state = DCT.game_state()
  local start = math.floor(math.min(state.CompanyTokens, state.TokenStorage / 2))
  DCT.set(state, "CompanyTokens", start)
  local time = os.clock()
  DCT.after(SECONDS * 1000, step(function()
    local now = DCT.game_state()
    if not now or now:GetAddress() ~= state:GetAddress() or not rack:IsValid() then error("the save was changed", 0) end
    if now.CompanyTokens >= now.TokenStorage then error("the token store is full again", 0) end
    done((now.CompanyTokens - start) / (os.clock() - time))
  end))
end

local function run()
  if running then DCT.log("The test is already running."); return end
  local rack, player = ready()
  if not rack then return end
  if rack.RackMode ~= 0 or rack.PendingRackMode ~= 0 or rack.AssignedProjectId ~= -1 then
    DCT.log("Nothing to do: %s", describe(rack))
    return
  end
  if rack:GetTokensPerSecond() <= 0 then DCT.warn("The test rack has no output."); return end
  running, last = true, nil
  DCT.log("test started: %s", describe(rack))
  step(function()
    window(rack, step(function(before)
      player:ServerSetRackMode(rack, MODE)
      DCT.after(1000, step(function()
        DCT.log("after: %s", describe(rack))
        if rack.RackMode ~= MODE then error("the game refused mode 3. Are the code patches active (Ctrl+F9)?", 0) end
        window(rack, step(function(after)
          running, last = false, nil
          DCT.log("RESULT company tokens %+.2f/s in Projects, %+.2f/s in mode 3, test rack output %.2f/s",
            before, after, rack:GetTokensPerSecond())
        end))
      end))
    end))
  end)()
end

local function back()
  if running then DCT.log("The test is still running."); return end
  local rack, player = ready()
  if not rack then return end
  player:ServerSetRackMode(rack, 0)
  DCT.after(1000, function() DCT.log("RESULT switched back: %s", describe(rack)) end)
end

DCT.key("F11", { "CONTROL" }, run)
DCT.key("F12", { "CONTROL" }, back)
DCT.every(SECONDS * 1000, function()
  local ok, e = pcall(measure)
  if not ok then last = nil; DCT.warn("measurement skipped: %s", tostring(e)) end
end)
DCT.on("map_loaded", function() last = nil end)
DCT.on("game_ready", function()
  last = nil
  local racks = test_racks()
  if #racks == 0 then DCT.log("No rack is named %s... yet.", PREFIX) end
  for _, rack in ipairs(racks) do DCT.log("RESULT after loading: %s", describe(rack)) end
end)
