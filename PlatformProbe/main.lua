local function try(f)
  local ok, x = pcall(f)
  if ok then return x end
end

local function valid(x)
  return x and try(function() return x:IsValid() end)
end

local function scan()
  if not valid(DCT.game_state()) then
    DCT.log("Load a test save and try Ctrl+F3 again.")
    return
  end

  for _, name in ipairs({
    "DCTGameState", "DCTServerRack", "DCTPlayerController", "DCTPlatformState",
    "DCTPlatformFeature", "DCTAIModel", "DCTModelLab", "EDCTRackMode", "EDCTTokenSource"
  }) do
    local object = StaticFindObject("/Script/AITycoon." .. name)
    if not valid(object) then
      DCT.log("%s: not found at candidate path", name)
    else
      DCT.log("%s", name)
      try(function()
        object:ForEachProperty(function(p) DCT.log("  property %s", p:GetFName():ToString()) end)
      end)
      try(function()
        object:ForEachFunction(function(f)
          local fn = f:GetFName():ToString()
          if name == "DCTPlayerController" and not (fn:find("Rack") or fn:find("Model") or fn:find("Platform")) then return end
          DCT.log("  function %s", fn)
          f:ForEachProperty(function(p) DCT.log("    param %s", p:GetFName():ToString()) end)
        end)
      end)
      if name:sub(1, 1) == "E" then
        try(function()
          object:ForEachName(function(n, v) DCT.log("  enum %s %s", n:ToString(), tostring(v)) end)
        end)
      end
    end
  end
  local totals, count = {}, 0
  for _, rack in ipairs(DCT.find_all("DCTServerRack")) do
    local mode = try(function() return rack.RackMode end)
    local tps = try(function() return rack:GetTokensPerSecond() end)
    if type(mode) == "number" and type(tps) == "number" then
      local row = totals[mode] or { count = 0, tps = 0 }
      row.count, row.tps = row.count + 1, row.tps + tps
      totals[mode], count = row, count + 1
    end
  end
  local company = try(function() return DCT.game_state():GetCompanyTokens() end)
  DCT.log("SNAPSHOT total observed racks=%d company tokens=%s", count, tostring(company))
  for mode, row in pairs(totals) do
    DCT.log("SNAPSHOT mode=%s racks=%d effective TPS=%.2f", tostring(mode), row.count, row.tps)
  end
  DCT.log("Probe complete. No game data changed.")
end

DCT.key("F3", { "CONTROL" }, scan)

local credit_hook
local credit_calls = 0
local function trace_credit()
  if credit_hook then
    local stopped = pcall(UnregisterHook, credit_hook.path, credit_hook.pre, credit_hook.post)
    if not stopped then DCT.log("Could not unregister credit trace; restart the game.") return end
    credit_hook = nil
    DCT.log("Credit trace stopped; %d calls observed.", credit_calls)
    return
  end
  if not valid(DCT.game_state()) then DCT.log("Load a test save first.") return end

  local class = try(function() return DCT.game_state():GetClass() end)
  local path
  while valid(class) do
    local name = try(function() return class:GetFName():ToString() end)
    if name then
      local candidate = "/Script/AITycoon." .. name .. ":AddTokens"
      if valid(StaticFindObject(candidate)) then path = candidate break end
    end
    class = try(function() return class:GetSuperStruct() end)
  end
  if not path then DCT.log("No reflected AddTokens found on game-state class chain.") return end

  credit_calls = 0
  local ok, pre, post = pcall(RegisterHook, path, function(_, ...)
    credit_calls = credit_calls + 1
    if credit_calls <= 25 then
      local args = {}
      for index = 1, select("#", ...) do
        local wrapped = select(index, ...)
        local value = try(function() return wrapped:get() end)
        local kind = type(value)
        args[index] = (kind == "number" or kind == "boolean") and tostring(value) or ("<" .. kind .. ">")
      end
      local balance = try(function() return DCT.game_state():GetCompanyTokens() end)
      DCT.log("CREDIT #%d args=[%s] balance_before=%s", credit_calls, table.concat(args, ", "), tostring(balance))
    end
  end, function()
    if credit_calls <= 25 then
      local balance = try(function() return DCT.game_state():GetCompanyTokens() end)
      DCT.log("CREDIT #%d balance_after=%s", credit_calls, tostring(balance))
    end
  end)
  if not ok then DCT.log("Could not hook %s: %s", path, tostring(pre)) return end
  credit_hook = {path = path, pre = pre, post = post}
  DCT.log("Tracing %s. First 25 calls logged. Ctrl+F2 stops the trace.", path)
end

DCT.key("F2", { "CONTROL" }, trace_credit)
