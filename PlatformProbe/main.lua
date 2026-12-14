local cfg = DCT.config({ show_tab_panel = false, trace_seconds = 15, detailed_credits = 10 })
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

local world,worldKey
local function state()
  if not valid(world) then world=DCT.game_state() end
  if valid(world) then
    if worldKey then
      local w=try(function() return world:GetWorld() end)
      if not valid(w) or w:GetAddress()~=worldKey then
        world=nil
        for _,candidate in ipairs(DCT.find_all("DCTGameState")) do
          local owner=valid(candidate) and try(function() return candidate:GetWorld() end)
          if valid(owner) and owner:GetAddress()==worldKey then world=candidate; break end
        end
      end
    end
    return world
  end
end
local function scan()
  if not state() then
    DCT.log("Load a test save and try Ctrl+F3 again.")
    return
  end

  for _, name in ipairs({
    "DCTGameState", "DCTServerRack", "DCTPlayerController", "DCTPlatformState",
    "DCTPlatformFeature", "DCTAIModel", "EDCTRackMode", "EDCTTokenSource"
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
    local mode = valid(rack) and try(function() return rack.RackMode end)
    local tps = valid(rack) and try(function() return rack:GetTokensPerSecond() end)
    if type(mode) == "number" and type(tps) == "number" then
      local row = totals[mode] or { count = 0, tps = 0 }
      row.count, row.tps = row.count + 1, row.tps + tps
      totals[mode], count = row, count + 1
    end
  end
  local company = try(function() return state():GetCompanyTokens() end)
  DCT.log("SNAPSHOT total observed racks=%d reported stock tokens=%s", count, tostring(company))
  for mode, row in pairs(totals) do
    DCT.log("SNAPSHOT mode=%s racks=%d effective TPS=%.2f", tostring(mode), row.count, row.tps)
  end
  DCT.log("Probe complete. No game data changed.")
end

DCT.key("F3", { "CONTROL" }, scan)

local active,last,blocked
local function balance(gs)
  if not valid(gs) then return end
  local value=try(function() return gs.CompanyTokens end)
  if type(value)=="number" then return value end
  value=try(function() return gs:GetCompanyTokens() end)
  if type(value)=="number" then return value end
end

local function finish(reason)
  local sample=active
  if not sample then return end
  active,last=nil,sample
  sample.reason=reason
  if sample.pre then
    local ok,result=pcall(UnregisterHook,sample.path,sample.pre,sample.post)
    if not ok or result==false then
      blocked=true
      sample.reason="Hook removal failed. Restart to trace again."
      DCT.warn("%s",sample.reason)
    end
  end
  sample.last=balance(sample.gs) or sample.last
  sample.gs=nil
  DCT.log("TRACE end reason=%s calls=%d balance_start=%s balance_end=%s",
    sample.reason,sample.calls,tostring(sample.start),tostring(sample.last))
end

local function credit(sample,amount,source)
  local value,category=amount:get(),source:get()
  assert(type(category)=="number" or type(category)=="string","Invalid AddTokens category")
  assert(type(value)=="number","Invalid AddTokens amount")
  sample.calls=sample.calls+1
  local event={number=sample.calls,amount=value,category=tostring(category)}
  sample.events[(sample.calls-1)%10+1]=event
  if sample.calls<=detailed_credits then sample.log[#sample.log+1]=event end
end

local function flush(sample)
  for _,event in ipairs(sample.log) do
    DCT.log("CREDIT #%d amount=%s source=%s",event.number,tostring(event.amount),event.category)
  end
  sample.log={}
end

local function toggle()
  if active then
    local sample=active
    finish("manual stop")
    flush(sample)
    return
  end
  local gs=state()
  if not gs or blocked then return end
  local sample={gs=gs,start=balance(gs),tick=0,calls=0,events={},log={},
    path="/Script/AITycoon.DCTGameState:AddTokens"}
  sample.last=sample.start
  if valid(try(function() return StaticFindObject(sample.path) end)) then
    local ok,pre,post=pcall(RegisterHook,sample.path,function(context,amount,source)
      if sample~=active or sample.error then return end
      local success,err=pcall(credit,sample,amount,source)
      -- Never unregister from inside a running UE4SS hook.
      if not success then sample.error=tostring(err) end
    end,function() end)
    if ok and type(pre)=="number" and type(post)=="number" and pre>=0 and post>=0 then
      sample.pre,sample.post=pre,post
    end
  end
  active=sample
  DCT.log("TRACE start duration=%ds hook=%s balance=%s",trace_seconds,
    sample.pre and sample.path or "unavailable",tostring(sample.start))
end

-- ModKit 0.2.1 ignores callback return values. Install exactly one timer.
DCT.every(1000,function()
  local sample=active
  if not sample then return end
  local ok,err=pcall(function()
    if sample.error then error(sample.error) end
    if not valid(sample.gs) then finish("world changed"); return end
    sample.tick=sample.tick+1
    sample.last=balance(sample.gs)
    flush(sample)
    if sample.tick>=trace_seconds then finish("capture complete") end
  end)
  if not ok then
    finish("trace error")
    DCT.warn("AddTokens trace stopped: %s",tostring(err))
  end
end)
DCT.key("F2",{"CONTROL"},toggle)
DCT.on("map_loaded",function(w)
  worldKey=valid(w) and w:GetAddress() or nil
  finish("world changed")
  last,world=nil,nil
end)
DCT.on("game_ready",function(gs)
  if not valid(gs) then return end
  if active and (not valid(active.gs) or active.gs:GetAddress()~=gs:GetAddress()) then
    finish("world changed")
    last=nil
  end
  world=gs
  local w=try(function() return gs:GetWorld() end)
  worldKey=valid(w) and w:GetAddress() or nil
end)

local categories={}
local function categoryLabel(category)
  local value=tonumber(category)
  if not value then return category end
  if not categories[value] then
    local enum=try(function() return StaticFindObject("/Script/AITycoon.EDCTTokenSource") end)
    local name=valid(enum) and try(function() return enum:GetNameByValue(value):ToString() end)
    categories[value]=name and name~="None" and name:match("([^:]+)$") or category
  end
  return categories[value]
end

local function report()
  local rows={}
  local function row(style,...) rows[#rows+1]={style=style,cells={...}} end
  local gs=state()
  local sample=active or last
  local count=sample and sample.calls or 0
  local status=active and ("Recording  %d / %d s"):format(active.tick,trace_seconds)
    or last and last.reason or "Ready"
  row("section",status)
  row("detail","Company tokens   "..tostring(balance(gs) or "Unavailable").."      Observed calls   "..count)
  if not gs then
    row("detail","Load a save to observe token credits.")
  elseif not sample then
    row("detail","Select Trace or press Ctrl+F2 to observe AddTokens. Repeat to stop.")
  elseif not sample.pre then
    row("detail","AddTokens hook unavailable. Only the company balance is available.")
  elseif count==0 then
    row("detail","No AddTokens calls observed. Balance changes alone are not counted.")
  else
    row("heading","Source category","Tokens","Call","","")
    for i=count,math.max(1,count-9),-1 do
      local e=sample.events[(i-1)%10+1]
      row("stage",categoryLabel(e.category),tostring(e.amount),tostring(i),"","")
    end
  end
  if sample and sample.start and sample.last then
    row("detail",("Balance during trace   %s to %s     Net change   %+.0f"):format(
      tostring(sample.start),tostring(sample.last),sample.last-sample.start))
  end
  row("detail","AddTokens reports a source category without a rack ID.")
  return {supply=rows,action=active and "Stop trace" or "Trace"}
end

if cfg.show_tab_panel==true then
  require("company_panel").start({
    order=2,title="AI Token Diagnostics",subtitle="Read-only AddTokens activity",glyph=0xE322,
    first="Credits",second="Trace",refresh=1000,action=toggle,render=report,
  })
end
