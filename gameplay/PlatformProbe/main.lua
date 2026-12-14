local bridge=require("bridge")
local assign=require("assign")
local panel=require("company_panel")
local function try(fn)
  local ok,v=pcall(fn)
  if ok then return v end
end
local function valid(o) return o and try(function() return o:IsValid() end)==true end
local helpers=try(function() return require("UEHelpers") end)
local function player()
  local pc=helpers and try(helpers.GetPlayerController)
  if not valid(pc) then pc=DCT.player() end
  if valid(pc) and pc:IsLocalController() then return pc end
end
local function hud()
  local pc=player()
  if pc then
    local h=try(function() return pc:GetHUD() end)
    return valid(h) and h or pc.MyHUD
  end
end
local gs,world,inventory,expires
local priorSpend,priorTime
local share,notice,picker,version=50,nil,nil,0
local restartReserve,modes
local page={order=2,title="AI Platform",first="Racks",second="Groups",glyph=0xE322,
  subtitle="Serving and rack assignments",headers=2,refresh=1500}
local function reset()
  gs,world,inventory,expires=nil,nil,nil,nil
  share,notice,picker=50,nil,nil
  priorSpend,priorTime=nil,nil
  version=version+1
  if restartReserve then restartReserve() end
end
DCT.on("map_loaded",reset)
DCT.on("game_ready",function(state)
  if not valid(state) then return end
  local w=state:GetWorld()
  if not valid(w) then return end
  if world~=w:GetAddress() or not valid(gs) or gs:GetAddress()~=state:GetAddress() then
    reset()
    if bridge.newSave then bridge.newSave() end
  end
  gs,world=state,w:GetAddress()
end)
DCT.on_spawn("DCTServerRack",function() inventory=nil end)
local function current(o)
  if not world or not valid(o) then return false end
  local w=o:GetWorld()
  return valid(w) and w:GetAddress()==world
end
local function racks()
  if not inventory or os.time()>=expires then
    inventory={}
    for _,r in ipairs(DCT.find_all("DCTServerRack")) do
      if current(r) then table.insert(inventory,r) end
    end
    table.sort(inventory,function(x,y) return x:GetAddress()<y:GetAddress() end)
    expires=os.time()+15
  end
  return inventory
end
local function members(group)
  local list={}
  for _,r in ipairs(racks()) do
    if current(r) and (group~=nil and r.RackGroup==group and assign.available(r) or group==nil and assign.assigned(r)) then
      list[#list+1]=r
    end
  end
  return list
end
local function run(fn)
  local ok,result=pcall(function()
    assert(bridge.active() and current(gs),"Load a host save with code changes enabled.")
    return fn()
  end)
  if not ok then
    DCT.warn("AI Platform: %s",tostring(result))
    result=tostring(result):gsub("^.-%.lua:%d+: ","")
  end
  notice=result
  page.refresh=25
  return ok,notice
end
local function routingShare()
  for _,r in ipairs(members()) do
    local pct=assign.read(r)
    if pct then share=pct; break end
  end
  return share
end
local function toggle(list)
  assert(#list>0,"No racks in this group")
  local release=false
  for _,r in ipairs(list) do
    assert(current(r),"Rack no longer available")
    if assign.assigned(r) then release=true end
  end
  if release then return "Released "..modes.release(list).." racks" end
  for _,r in ipairs(list) do
    assert(assign.eligible(r),"Clear active projects, Mining or Cloud and wait for mode changes first.")
  end
  local n=modes.assign(list)
  assert(n>0,"The game refused AI Platform.")
  return "Assigned "..n.." racks"
end
local function setShare(pct)
  assign.label(members(),pct)
  share,picker=pct,nil
  return ("Platform %d%%    Company %d%%"):format(share,100-share)
end
local function val(n) return type(n)=="number" and ("%.1f"):format(n) or "Unavailable" end
local function models()
  local lab=gs.ModelLab
  if not valid(lab) then return {},nil end
  local list={}
  lab.Models:ForEach(function(_,entry)
    local m=entry:get()
    if type(m.Id)=="number" then
      list[#list+1]={id=m.Id,name=m.Name:ToString(),quality=m.Quality,speed=m.Speed}
    end
  end)
  return list,lab.ActiveModelId
end
local function choose(id)
  for _,model in ipairs(models()) do
    if model.id==id then
      local pc=player()
      assert(current(pc),"No local controller")
      pc:ServerSetActiveModel(id)
      picker=nil
      return "Requested "..model.name
    end
  end
  error("Model no longer available")
end
local function snapshot(data,selected)
  local result={supply={},drain={}}
  local function row(list,style,fn,title,...)
    local item={style=style,cells={title,...}}
    if fn then
      item.key=title
      item.style="control"
      item.onClick=function() run(fn) end
    end
    list[#list+1]=item
  end
  local single,groups=result.supply,result.drain
  if not bridge.active() or not current(gs) then
    row(single,"fault",nil,bridge.message)
    return result
  end
  local list,active=models()
  local model="Choose trained model"
  for _,m in ipairs(list) do if m.id==active then model=m.name end end
  if selected.share then share=selected.share end
  local reserved,spent,now=bridge.read()
  local paid="Sampling"
  if priorTime and now>priorTime and now-priorTime<=10 and spent>=priorSpend then
    paid=val((spent-priorSpend)/(now-priorTime)).." tok/s"
  end
  if now~=priorTime then priorSpend,priorTime=spent,now end
  local platform=gs.Platform
  local state=valid(platform) and platform.State
  local serving=state and val(state.ServedPerSecond) or "Unavailable"
  local info=notice or (state and state.bFounded and "Select an idle rack or group to route its output." or "Found your platform in the game to start serving.")
  notice=nil
  local function controls(rows)
    row(rows,"heading",nil,"Production","Reserve","Spent","Paid / real sec","Game serving")
    row(rows,"section",nil,("%d assigned racks with output"):format(selected.count),
      ("%.0f tok"):format(reserved),("%.0f tok"):format(spent),paid,serving.." tok/s")
    row(rows,"detail",nil,info)
    row(rows,"stage",function() picker=picker~="model" and "model" or nil end,
      "Model    "..model,"","","",picker=="model" and "Back" or "Choose")
    row(rows,"stage",function() picker=picker~="split" and "split" or nil end,
      "Assigned production",share.."% AI",(100-share).."% company","",picker=="split" and "Back" or "Change")
    if selected.assigned then
      row(rows,"stage",function()
        return "Released "..modes.release(members()).." racks"
      end,"Release all racks","","","","Release")
    end
    if picker=="model" then
      if #list==0 then row(rows,"detail",nil,"Train a model in the model lab first.") end
      for _,m in ipairs(list) do
        local id=m.id
        row(rows,"stage",function() return choose(id) end,("#%d  %s"):format(id,m.name),
          "Speed "..val(m.speed),"Quality "..val(m.quality),"",id==active and "Selected" or "Use model")
      end
    elseif picker=="split" then
      for _,delta in ipairs({-1,1}) do
        local value=math.max(0,math.min(100,share+delta))
        row(rows,"stage",function() return setShare(value) end,delta==1 and "Increase by 1%" or "Decrease by 1%")
      end
      for pct=0,100,5 do
        local value=pct
        row(rows,"stage",function() return setShare(value) end,
          ("%d%% platform     %d%% company"):format(value,100-value))
      end
    end
  end
  controls(single)
  controls(groups)
  if picker then return result end
  row(single,"heading",nil,"Rack","Group","Tokens/s","Workload","AI Platform")
  row(groups,"heading",nil,"Group","Racks","Assigned","Busy","AI Platform")
  local byGroup,ids={},{}
  for _,device in ipairs(data) do
      local r,free,mode,group,name=device.r,device.free,device.mode,device.group,device.name
      local target=r
      row(single,"stage",(device.assigned or free) and function() return toggle({target}) end or nil,
        name,assign.group(group),device.rate,mode,
        device.assigned and "Release" or free and "Assign" or "Unavailable")
      if type(group)=="number" and group>0 and device.available then
        if not byGroup[group] then
          byGroup[group]={count=0,busy=0,assigned=0}
          ids[#ids+1]=group
        end
        local g=byGroup[group]
        g.count=g.count+1
        if not free and not device.assigned then g.busy=g.busy+1 end
        if device.assigned then g.assigned=g.assigned+1 end
      end
  end
  table.sort(ids)
  for _,id in ipairs(ids) do
    local key,g=id,byGroup[id]
    row(groups,"stage",function() return toggle(members(key)) end,assign.group(id),
      tostring(g.count),tostring(g.assigned),tostring(g.busy),g.assigned>0 and "Release" or "Assign")
  end
  if #data==0 then row(single,"detail",nil,"Build a rack to supply the platform.") end
  if #ids==0 then row(groups,"detail",nil,"Give a producing rack a group letter in its server panel.") end
  return result
end

-- Keep UE calls on ModKit's game thread. Large rack lists are read in batches.
local function render()
  page.refresh=1500
  local data,selected={},{count=0}
  if not current(gs) or not bridge.active() then return snapshot(data,selected) end
  local list,index=racks(),1
  local function step()
    if not current(gs) then return snapshot({}, {count=0}) end
    for i=index,math.min(index+5,#list) do
      local r=list[i]
      if current(r) then
        local pct,_,name=assign.read(r)
        if name=="" then name=try(function() return r.RackName:ToString() end) or "Rack" end
        local free=assign.eligible(r)
        local mode=({[0]="Projects",[1]="Mining",[2]="Cloud"})[r.RackMode] or "Busy"
        local rate=r:GetTokensPerSecond()
        if free then mode="Idle" end
        local assigned=assign.assigned(r)
        if rate<=0 then free=false; mode="No output" end
        if assigned then
          selected.assigned=true
          mode=r.RackMode==assign.MODE and "Platform" or "Project first"
          if rate>0 then selected.count=selected.count+1 else mode="Paused" end
          selected.share=selected.share or pct
        end
        data[#data+1]={r=r,assigned=assigned,free=free,mode=mode,group=r.RackGroup,name=name,
          rate=val(rate),available=rate>0 or assigned}
      end
    end
    index=index+6
    if index<=#list then return step end
    return snapshot(data,selected)
  end
  return step
end

page.render=render
page.generation=function() return version end
panel.start(page)
local function groups()
  local byId,ids={},{}
  for _,r in ipairs(racks()) do
    if current(r) then
      local id=r.RackGroup
      if type(id)=="number" and id>0 then
        if not byId[id] then
          byId[id]={}
          ids[#ids+1]=id
        end
        table.insert(byId[id],r)
      end
    end
  end
  table.sort(ids)
  return ids,byId
end
local function platformControl(change)
  local list,active=models()
  local name,index="No model",0
  for i,m in ipairs(list) do if m.id==active then name,index=m.name,i end end
  if change=="model" then
    assert(#list>0,"Train a model first.")
    return choose(list[index%#list+1].id)
  end
  routingShare()
  if change=="share" then return setShare(share>=100 and 0 or math.min(share+5,100)) end
  local reserve,spent=bridge.read()
  return name,share,("%.0f reserved   /   %.0f spent"):format(reserve,spent)
end
modes=require("modes")(assign,current,player,groups,routingShare)
require("rack_menu")(hud,current,run,modes,bridge,groups,platformControl)
restartReserve=require("reserve")(bridge,function()
  if current(gs) then return gs end
end,function() return #members()>0 end)

-- Walk over all racks in small steps. A normal save is covered within a few seconds.
local nextRack,restored,repairFailed=1,0,false
DCT.every(500,function()
  if not current(gs) or not bridge.active() then nextRack=1; return end
  local list=racks()
  local ok,err=pcall(function()
    for i=nextRack,math.min(nextRack+7,#list) do
      nextRack=i+1
      if current(list[i]) and modes.repair(list[i]) then restored=restored+1 end
    end
  end)
  if not ok and not repairFailed then
    repairFailed=true
    DCT.warn("Rack assignments could not be checked: %s",tostring(err))
  end
  if nextRack<=#list then return end
  nextRack=1
  if restored>0 then DCT.log("Moved %d labelled racks to AI Platform",restored); restored=0 end
end)
