-- UI integration with simulated UE objects. Native accounting has its own test.
local dir=arg[1] or "gameplay/PlatformProbe"
package.path=dir.."/?.lua;PlatformProbe/?.lua;"..package.path
local object,methods,root,pc,hud,timers,events,open=assert(loadfile("tests/panel.lua"))("gameplay")
local clicks,hooks={},{}
function methods:GetContent() return self.content end
function methods:GetFullName() return self.kind end
function pc:IsLocalController() return true end
function pc:GetHUD() return hud end
function hud:IsCompanyMenuOpen() return true end

local world=object("World")
function methods:GetWorld() return world end
function FString(s) return {ToString=function() return s end} end
local state=object("GameState")
local lab=object("Lab")
state.ModelLab=lab
state.Platform=object("Platform")
state.Platform.State={bFounded=true,ServedPerSecond=13}
lab.ActiveModelId=0
local qualities={9,2,3,3}
lab.Models={ForEach=function(_,fn)
  -- The starter model has tier 0. The platform never uses it.
  for id,quality in ipairs(qualities) do
    fn(id,{get=function() return {Id=id-1,Tier=id-1,Name=FString("Model"..id-1),Quality=quality} end})
  end
end}
function pc:ServerSetActiveModel() error("the model for projects is not ours to change") end
local racks={}
for i=1,3 do
  local r=object("Rack")
  r.CustomRackName=FString("Node"..i)
  r.bAssignmentPinned=i==2
  r.RackMode,r.PendingRackMode,r.AssignedProjectId=0,0,-1
  r.RackGroup=i==3 and 2 or 1
  function r:GetTokensPerSecond() return 100 end
  function r:GetAddress() return i end
  racks[i]=r
end
local commands={}
-- Like the game: at once, or after the running project. Cloud can keep a rack.
local rented={}
local function switch(r,mode)
  assert(mode>=0 and mode<=3)
  if rented[r] and mode~=2 then return end
  r.PendingRackMode=mode
  if r.AssignedProjectId==-1 then r.RackMode=mode end
end
function pc:ServerSetRackMode(r,mode)
  table.insert(commands,{"rack",r,mode})
  switch(r,mode)
end
function pc:ServerSetRackGroupMode(id,mode)
  table.insert(commands,{"group",id,mode})
  for _,r in ipairs(racks) do if r.RackGroup==id then switch(r,mode) end end
end
local function finishProjects()
  for _,r in ipairs(racks) do r.AssignedProjectId=-1; r.RackMode=r.PendingRackMode end
  timers[2]()
end
DCT.find_all=function() return racks end
DCT.on_spawn=function() end
DCT.hook=function(name,fn) hooks[name]=fn end
DCT.key=function(_,fn) clicks[#clicks+1]=fn end
local expected="Clear active"
DCT.warn=function(fmt,err) if not (fmt..tostring(err)):find(expected) then error(err) end end
local enabled=true
package.loaded.bridge={active=function() return enabled end,output=function() return 200 end}
dofile(dir.."/main.lua")
events.game_ready(state)
local function tick()
  for i=1,28 do timers[1]() end
end
local function press(w)
  w.hovered=true
  for _,fn in ipairs(clicks) do fn() end
  w.hovered=false
  tick()
end
open()
tick()
press(root.Rail.ItemBox.children[1].children[2].content)
local toolbar,rows=root.Pages.active.children[1].children,root.Pages.active.children[2].children
local function selectRow(text)
  for _,entry in ipairs(rows) do
    if entry.visibility~=1 then
      local line=entry.content.active
      if line.children[1].text:find(text,1,true) then press(entry);return end
    end
  end
  error("No row: "..text)
end
-- Names and pins belong to the game and the player. Returns the racks in platform mode.
local pins={false,true,false}
local function platform()
  local list=""
  for i,x in ipairs(racks) do
    assert(x.CustomRackName:ToString()=="Node"..i and x.bAssignmentPinned==pins[i],"names and pins must stay untouched")
    if x.PendingRackMode==3 then list=list..i end
  end
  return list
end
selectRow("Node1")
assert(platform()=="1" and racks[1].RackMode==3)
assert(not pcall(selectRow,"Assigned production"),"all output goes to the platform, there is nothing to set")
selectRow("Model    Model2")
assert(lab.ActiveModelId==0 and platform()=="1","the row only shows the model")
qualities={9}
for i=1,4 do tick() end
selectRow("Model    None")
selectRow("Train your own model")
selectRow("Node1")
assert(platform()=="" and racks[1].RackMode==0)
press(toolbar[2])
racks[2].AssignedProjectId=7
selectRow("Group A")
assert(platform()=="","a busy rack blocks the group on this page")
racks[2].AssignedProjectId=-1
selectRow("Group A")
assert(platform()=="12")
selectRow("Release all racks")
assert(platform()=="")
for _,entry in ipairs(rows) do
  assert(entry.visibility==1 or entry.content.active.children[1].text~="Release all racks")
end
-- The game may refuse. Then nothing may look assigned.
rented[racks[1]],expected=true,"refused AI Platform"
pcall(selectRow,"Node1")
assert(platform()=="" and racks[1].RackMode==0)
rented,expected={},"Clear active"
-- The rack menu belongs to the game.
local service=object("Service")
function service:IsVisible() return true end
service.ModeSelector=object("Selector")
local box=object("VerticalBox")
box:add(service.ModeSelector)
hud.RackServiceWidget=service
timers[2]()
assert(#box.children==1 and service.ModeSelector.visibility~=1)
assert(not next(hooks),"no hooks into the rack menu")
local ops=object("AgentConsole")
hud.AgentConsoleWidget=ops
function ops:IsVisible() return true end
ops.Pages=object("WidgetSwitcher")
local compute=object("Compute")
compute.GroupBox=object("GroupBox")
local stack=object("VerticalBox")
stack:add(compute.GroupBox)
ops.Pages.active=compute
timers[2]()
assert(#stack.children==1 and compute.GroupBox.visibility~=1,"the group list belongs to the game")
-- The platform page keeps the game's value. Only the track goes.
local overview=object("Platform")
overview.PlatformCard,overview.CapacityShare=object("Card"),object("Share")
local slider=object("Slider")
overview.CapacitySlider=slider
for _,name in ipairs({"TrackSize","Bar","ThumbSize","TickLayer","MinIconBox","MaxIconBox","ValueSize"}) do
  slider[name]=object(name)
  slider[name].visibility=0
end
slider.visibility,overview.CapacityShare.visibility,slider.MinIconBox.visibility=0,0,1
local scroll=object("ScrollBox")
scroll:add(overview)
ops.Pages.active=scroll
local built,construct=0,StaticConstructObject
StaticConstructObject=function(...) built=built+1; return construct(...) end
timers[2]()
local function hidden(on)
  local state=on and 2 or 0
  return slider.visibility==(on and 3 or 0) and slider.TrackSize.visibility==state and slider.Bar.visibility==state and
    slider.ThumbSize.visibility==state and overview.CapacityShare.visibility==state and
    slider.MinIconBox.visibility==1 and slider.ValueSize.visibility==0
end
assert(hidden(true))
enabled=false
timers[2]()
assert(hidden(false),"without routing the stock slider is back")
enabled=true
timers[2]()
assert(hidden(true) and built==0 and #scroll.children==1,"nothing is added to the page")
print("Systems page, stock rack and group selectors, refusals, untouched names, capacity value, and model checks passed.")
