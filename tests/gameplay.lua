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
local inService=false

local world=object("World")
function methods:GetWorld() return world end
function FString(s) return {ToString=function() return s end} end
local state=object("GameState")
local lab=object("Lab")
state.ModelLab=lab
state.Platform=object("Platform")
state.Platform.State={bFounded=true,ServedPerSecond=13}
lab.ActiveModelId=1
lab.Models={ForEach=function(_,fn)
  for id=1,2 do
    fn(id,{get=function() return {Id=id,Name=FString("Model"..id),Quality=3,Speed=id} end})
  end
end}
function pc:ServerSetActiveModel(id) lab.ActiveModelId=id end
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
local enabled,rate=true,200
package.loaded.bridge={active=function() return enabled end,output=function() return rate end}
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
selectRow("Model    Model1")
selectRow("#2  Model2")
assert(lab.ActiveModelId==2 and platform()=="1")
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
local service=object("Service")
service.WidgetTree={}
function service:IsVisible() return inService end
hud.RackServiceWidget=service
for _,field in ipairs({"ModeSelector","GroupSelector"}) do
  local parent=object("VerticalBox")
  service[field]=object("Selector")
  local overlay=object("Overlay")
  parent:add(overlay)
  overlay:add(service[field])
end
inService=true
hooks["/Script/AITycoon.DCTHUD:OpenRackService"](nil,{get=function() return racks[1] end})
timers[2]()
local overlay=service.ModeSelector.parent
local row=overlay.children[2].children[1].children
assert(service.ModeSelector.visibility==1 and #overlay.children==2 and #row==4)
assert(#service.GroupSelector.parent.children==1)
for i,label in ipairs({"Projects","Mining","Cloud","AI Platform"}) do assert(row[i].content.text==label) end
press(row[4])
assert(platform()=="1")
press(row[4])
assert(platform()=="1","selecting the active mode must be idempotent")
local original=pc.ServerSetRackMode
function pc:ServerSetRackMode() end
press(row[3])
assert(platform()=="1" and racks[1].RackMode==3,"rejected stock switch must preserve AI")
press(row[1])
assert(platform()=="1")
pc.ServerSetRackMode=original
press(row[2])
assert(platform()=="" and racks[1].RackMode==1)
press(row[4])
assert(platform()=="1" and racks[1].RackMode==3,"Mining can switch straight to AI")
press(row[1])
assert(platform()=="" and racks[1].RackMode==0)
-- A running project ends first. Choosing Projects again cancels the switch.
racks[1].AssignedProjectId=7
press(row[4])
assert(platform()=="1" and racks[1].RackMode==0 and racks[1].PendingRackMode==3)
assert(row[4].content.text=="Switching...")
press(row[1])
assert(platform()=="" and racks[1].PendingRackMode==0 and racks[1].AssignedProjectId==7)
press(row[4])
finishProjects()
assert(racks[1].RackMode==3 and row[4].content.text=="AI Platform")
press(row[1])
-- The game may refuse. Then nothing may look assigned.
rented[racks[1]],expected=true,"refused AI Platform"
press(row[4])
assert(platform()=="" and racks[1].RackMode==0)
rented,expected={},"Clear active"
pc:ServerSetRackMode(racks[1],3)
-- Game build 27358307 places the rack selector in a grid.
local grid=object("GridPanel")
function grid:AddChildToGrid(w,r,c) self:add(w); w.Slot=object("GridSlot"); w.Slot.Row,w.Slot.Column=r,c; return w.Slot end
for _,name in ipairs({"RowSpan","ColumnSpan","Layer"}) do
  methods["Set"..name]=function(self,value) self[name]=value end
end
local second=object("Service")
second.WidgetTree={}
function second:IsVisible() return true end
second.ModeSelector=object("Selector")
second.ModeSelector.Slot={Row=2,Column=1,RowSpan=1,ColumnSpan=3,Layer=4,
  Padding={Left=1,Right=2,Top=3,Bottom=4},HorizontalAlignment=0,VerticalAlignment=2}
grid:add(second.ModeSelector)
hud.RackServiceWidget=second
timers[2]()
local cell=grid.children[2]
assert(second.ModeSelector.visibility==1 and cell.visibility==0 and #cell.children[1].children==4)
assert(cell.Slot.Row==2 and cell.Slot.Column==1 and cell.Slot.ColumnSpan==3 and cell.Slot.Layer==4)
press(cell.children[1].children[1])
assert(platform()=="" and racks[1].RackMode==0)
press(cell.children[1].children[4])
assert(platform()=="1" and racks[1].RackMode==3)
press(cell.children[1].children[1])
assert(platform()=="")
-- An unknown layout is reported once and must not build widgets on every refresh.
local third=object("Service")
third.WidgetTree={}
function third:IsVisible() return true end
third.ModeSelector=object("Selector")
local unknown=object("WrapBox")
unknown:add(third.ModeSelector)
hud.RackServiceWidget=third
local warnings,construct,built=0,StaticConstructObject,0
local stockWarn=DCT.warn
DCT.warn=function(_,err) assert(err:find("Unsupported mode layout")); warnings=warnings+1 end
StaticConstructObject=function(...) built=built+1; return construct(...) end
timers[2]()
local first=built
for i=1,5 do timers[2]() end
assert(warnings==1 and first>0 and built==first and third.ModeSelector.visibility~=1)
StaticConstructObject,DCT.warn=construct,stockWarn
hud.RackServiceWidget=service
inService=false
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
local rowsByGroup=stack.children[2].children
assert(compute.GroupBox.visibility==1 and #rowsByGroup==2)
local groupA,groupB=rowsByGroup[1].children,rowsByGroup[2].children
assert(groupA[1].content.text=="Group A  (2)" and groupB[5].content.text=="AI Platform")
press(groupA[5])
assert(platform()=="12")
press(groupA[4])
assert(commands[#commands][1]=="group" and commands[#commands][2]==1 and commands[#commands][3]==2)
assert(platform()=="" and racks[1].RackMode==2)
racks[1].RackMode,racks[1].PendingRackMode,racks[1].AssignedProjectId=0,0,7
press(groupA[5])
assert(racks[1].PendingRackMode==3 and racks[2].RackMode==3 and groupA[5].content.text=="Switching...")
press(groupA[2])
finishProjects()
assert(platform()=="" and racks[2].RackMode==0,"explicit stock selection cancels pending AI")
enabled=false
timers[2]()
assert(stack.children[2].visibility==1 and compute.GroupBox.visibility~=1)
enabled=true
timers[2]()
assert(stack.children[2].visibility==0 and compute.GroupBox.visibility==1)
press(groupB[5])
assert(platform()=="3")
local overview=object("Platform")
overview.PlatformCard=object("Card")
overview.CapacitySection=object("Section")
overview.CapacitySlider=object("Slider")
local capacityRow=object("HorizontalBox")
capacityRow:add(object("Label"))
capacityRow:add(overview.CapacitySlider)
stack:add(overview.CapacitySection)
ops.Pages.active=overview
timers[2]()
assert(overview.CapacitySlider.visibility==1 and overview.CapacitySection.visibility~=1)
local value=capacityRow.children[3]
assert(#capacityRow.children==3 and value.visibility==0 and value.text=="200 tok/s")
enabled=false
timers[2]()
assert(overview.CapacitySlider.visibility~=1 and value.visibility==1,"without routing the stock slider is back")
enabled=true
timers[2]()
assert(overview.CapacitySlider.visibility==1 and value.visibility==0)
press(stack.children[4].children[1])
assert(lab.ActiveModelId==1)
press(stack.children[4].children[2])
assert(platform()=="3" and #stack.children[4].children==2)
ops.Pages.active=compute
timers[2]()
assert(#stack.children==4)
-- The value follows the racks, also when the slider sits alone in a size box.
local other=object("Platform")
other.PlatformCard,other.CapacitySection,other.CapacitySlider=object("Card"),object("Section"),object("Slider")
object("VerticalBox"):add(other.CapacitySection)
local box=object("ContentWidget")
other.CapacitySlider.parent,box.content=box,other.CapacitySlider
ops.Pages.active,rate=other,128.8
timers[2]()
assert(box.content.text=="129 tok/s" and box.content.visibility==0)
enabled=false
timers[2]()
assert(box.content==other.CapacitySlider and other.CapacitySlider.visibility~=1)
enabled=true
print("Four-mode rack and Compute selectors, project hand-over, refusals, untouched names, stock fallback, and model checks passed.")
