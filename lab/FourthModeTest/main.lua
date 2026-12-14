-- Lab test for docs/fourth-mode.md. Moves racks whose name starts with "AI-TEST"
-- between Projects and the unused rack mode 3, and logs what the game does with them.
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

local function measure()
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

local function toggle()
  if DCT.is_loaded("PlatformProbe") then
    DCT.warn("Turn off AI Platform Control first. It replaces the rack menu and would spoil the test.")
    return
  end
  if not DCT.has_authority() then DCT.warn("Only works in single player or for the host."); return end
  local player, racks = DCT.player(), test_racks()
  if not player then DCT.warn("Load the copied test save first."); return end
  if #racks ~= 1 then
    DCT.warn("Found %d racks named %s..., need exactly one. Rename one rack in the game.", #racks, PREFIX)
    return
  end
  local rack = racks[1]
  local target = (rack.RackMode == MODE or rack.PendingRackMode == MODE) and 0 or MODE
  DCT.log("before: %s", describe(rack))
  player:ServerSetRackMode(rack, target)
  DCT.after(1000, function()
    if not rack:IsValid() then return end
    last = nil
    DCT.log("after: %s", describe(rack))
    if rack.RackMode == target then DCT.log("RESULT switched to %s", NAMES[target])
    elseif rack.PendingRackMode == target then DCT.log("RESULT %s is waiting for the running project", NAMES[target])
    else DCT.warn("RESULT the game refused %s. Are the code patches active (Ctrl+F9)?", NAMES[target]) end
  end)
end

DCT.key("F11", { "CONTROL" }, toggle)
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
