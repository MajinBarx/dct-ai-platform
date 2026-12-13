local cfg = DCT.config({ trace_seconds = 15, detailed_credits = 10 })
local function whole(value, min, max, step, fallback)
  if type(value) ~= "number" or value < min or value > max or (value - min) % step ~= 0 then
    return fallback
  end
  return math.floor(value)
end
local trace_seconds = whole(cfg.trace_seconds, 5, 60, 5, 15)
local detailed_credits = whole(cfg.detailed_credits, 0, 25, 1, 10)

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
  DCT.log("SNAPSHOT total observed racks=%d reported stock tokens=%s", count, tostring(company))
  for mode, row in pairs(totals) do
    DCT.log("SNAPSHOT mode=%s racks=%d effective TPS=%.2f", tostring(mode), row.count, row.tps)
  end
  DCT.log("Probe complete. No game data changed.")
end

DCT.key("F3", { "CONTROL" }, scan)

local active, last_capture
local inventory, inventoryAt, world
local function racks()
  if not inventory or os.time()-inventoryAt>=15 then
    inventory=DCT.find_all("DCTServerRack")
    inventoryAt=os.time()
  end
  return inventory
end
if DCT.on_spawn then DCT.on_spawn("DCTServerRack",function() inventory=nil end) end

local function balance(state)
  local value = try(function() return state.CompanyTokens end)
  if type(value) == "number" then return value end
  value = try(function() return state:GetCompanyTokens() end)
  return type(value) == "number" and value or nil
end

local function object_class(value)
  return try(function() return value:GetClass():GetFName():ToString() end)
end

local function finish(sample, reason)
  if active ~= sample then return end
  active = nil
  last_capture = sample
  sample.reason = reason
  if sample.path and sample.pre then
    if not pcall(UnregisterHook, sample.path, sample.pre, sample.post) then
      DCT.warn("Credit trace could not unregister; callbacks disabled, restart to unload.")
    end
  end
  DCT.log("TRACE end reason=%s calls=%d balance_start=%s balance_end=%s",
    reason, sample.calls, tostring(sample.start), tostring(sample.last))
end

local function trace_credit()
  if active then finish(active, "manual stop") return end
  local state = DCT.game_state()
  if not valid(state) then DCT.log("Load a disposable test save first.") return end

  local class = try(function() return state:GetClass() end)
  local path
  while valid(class) do
    local name = try(function() return class:GetFName():ToString() end)
    if name then
      local candidate = "/Script/AITycoon." .. name .. ":AddTokens"
      if valid(StaticFindObject(candidate)) then path = candidate break end
    end
    class = try(function() return class:GetSuperStruct() end)
  end

  local sample = { calls = 0, start = balance(state), tick = 0, stack = {} }
  sample.last = sample.start
  active = sample
  if path then
    local ok, pre, post = pcall(RegisterHook, path, function(context, ...)
      if active ~= sample then return end
      sample.calls = sample.calls + 1
      local current = sample.calls
      sample.stack[#sample.stack + 1] = current
      if current <= detailed_credits then
        local args = {}
        for index = 1, select("#", ...) do
          local param = select(index, ...)
          local value = try(function() return param:get() end)
          local kind = type(value)
          args[index] = (kind == "number" or kind == "boolean") and tostring(value)
            or ("<" .. (object_class(value) or kind) .. ">")
        end
        local target = try(function() return context:get() end)
        DCT.log("CREDIT #%d args=[%s] balance_before=%s",
          current, table.concat(args, ", "), tostring(balance(target or state)))
      end
    end, function(context)
      if active ~= sample then return end
      local current = table.remove(sample.stack)
      if current and current <= detailed_credits then
        local target = try(function() return context:get() end)
        DCT.log("CREDIT #%d balance_after=%s", current, tostring(balance(target or state)))
      end
    end)
    if ok and type(pre) == "number" then
      sample.path, sample.pre, sample.post = path, pre, post
    else
      DCT.warn("Could not observe AddTokens: %s", tostring(pre))
    end
  end

  DCT.log("TRACE start duration=%ds hook=%s balance=%s", trace_seconds, sample.path or "unavailable", tostring(sample.start))
  DCT.every(1000, function()
    if active ~= sample then return true end
    if not valid(state) then finish(sample, "world changed") return true end
    sample.tick = sample.tick + 1
    sample.last = balance(state)
    if sample.tick == 1 or sample.tick % 5 == 0 then
      local producing, total_tps = 0, 0
      for _, rack in ipairs(racks()) do
        local tps = try(function() return rack:GetTokensPerSecond() end)
        if type(tps) == "number" and tps > 0 then
          producing, total_tps = producing + 1, total_tps + tps
        end
      end
      DCT.log("TRACE tick=%d balance=%s calls=%d producing=%d effective_tps=%.2f",
        sample.tick, tostring(sample.last), sample.calls, producing, total_tps)
    end
    if sample.tick >= trace_seconds then finish(sample, "capture complete") return true end
  end)
end

DCT.key("F2", { "CONTROL" }, trace_credit)

local function num(value)
  return type(value) == "number" and string.format("%.0f", value) or "not exposed"
end
local function panel_report(pause)
  if not valid(world) then world=DCT.game_state() end
  local rows={}
  local function row(style,...)
    rows[#rows+1]={style=style,cells={...}}
  end
  if not valid(world) then
    row("detail","Load a save to see token activity.")
    return {supply=rows}
  end
  local platform=try(function() return world.Platform.State end)
  row("section","AI Platform diagnostics")
  row("heading","Active model","Users","Demand","Served / s","Capacity")
  local model=try(function() return platform.ModelName:ToString() end)
  row("stage",model and model~="" and model or "not exposed",
    num(try(function() return platform.Users end)),num(try(function() return platform.Demand end)),
    num(try(function() return platform.ServedPerSecond end)),num(try(function() return platform.Capacity end)))
  if pause then pause() end
  local count,producing,tps=0,0,0
  for i,rack in ipairs(racks()) do
    if pause and i%12==0 then pause() end
    if valid(rack) then
      count=count+1
      local rate=try(function() return rack:GetTokensPerSecond() end)
      if type(rate)=="number" and rate>0 then producing,tps=producing+1,tps+rate end
    end
  end
  row("section","Company production")
  row("heading","Token balance","Racks","Producing","Tokens / s","")
  row("stage",num(balance(world)),tostring(count),tostring(producing),num(tps),"")
  local capture=active or last_capture
  if capture then
    row("section",active and ("Recording %ds / %ds"):format(capture.tick,trace_seconds)
      or "Last recording  /  "..capture.reason)
    row("heading","Credit hook","Calls","Start","End","")
    row("stage",capture.path and "Available" or "Unavailable",num(capture.calls),num(capture.start),num(capture.last),"")
  else
    row("detail","Start a credit trace with Ctrl+F2 or the trace button.")
  end
  return {supply=rows}
end

DCT.on("map_loaded",function()
  if active then finish(active,"world changed") end
  last_capture,inventory,world=nil,nil,nil
end)
require("company_panel").start({
  order=2,title="AI Platform",first="Diagnostics",second="Start / stop trace",
  refresh=1500,render=panel_report,action=trace_credit,
})
