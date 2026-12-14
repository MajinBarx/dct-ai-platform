-- UI integration with simulated UE objects. Native accounting has its own test.
local dir=arg[1] or "gameplay/PlatformProbe"
package.path=dir.."/?.lua;PlatformProbe/?.lua;"..package.path
local object,methods,root,pc,hud,timers,events,open=assert(loadfile("tests/panel.lua"))("gameplay")
local clicks,hooks={},{}
function methods:GetContent() return self.content end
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
DCT.find_all=function() return racks end
DCT.on_spawn=function() end
DCT.hook=function(name,fn) hooks[name]=fn end
DCT.key=function(_,fn) clicks[#clicks+1]=fn end
DCT.warn=function(fmt,err) if not tostring(err):find("Clear active") then error(err) end end
package.loaded.bridge={active=function() return true end,read=function() return 500,100 end}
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
local A=require("assign")
selectRow("Node1")
assert(A.read(racks[1])==50 and A.read(racks[2])==nil)
selectRow("Assigned production")
selectRow("0% platform")
assert(A.read(racks[1])==0)
selectRow("Assigned production")
selectRow("25% platform")
assert(A.read(racks[1])==25)
selectRow("Model    Model1")
selectRow("#2  Model2")
assert(lab.ActiveModelId==2 and A.read(racks[1])==25)
selectRow("Node1")
assert(not racks[1].bAssignmentPinned and racks[1].CustomRackName:ToString()=="Node1")
press(toolbar[2])
racks[2].AssignedProjectId=7
selectRow("Group A")
assert(A.read(racks[1])==nil)
racks[2].AssignedProjectId=-1
selectRow("Group A")
assert(A.read(racks[1])==25 and A.read(racks[2])==25 and A.read(racks[3])==nil)
A.change({racks[1],racks[2]},100)
assert(A.read(racks[1])==100 and A.read(racks[2])==100)
A.change({racks[1],racks[2]},25)
local reloaded=object("Rack")
reloaded.CustomRackName=FString(racks[2].CustomRackName:ToString())
local pct,pin,name=A.read(reloaded)
assert(pct==25 and pin and name=="Node2")
selectRow("Group A")
assert(not racks[1].bAssignmentPinned and racks[2].bAssignmentPinned)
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
local row=overlay.parent.children[2]
assert(#overlay.children==1 and #row.children==2)
press(row.children[1])
assert(A.read(racks[1])==25)
press(row.children[2])
assert(A.read(racks[1])==nil)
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
local controls=stack.children[2].children
press(controls[1])
press(controls[2])
assert(A.read(racks[3])==25 and A.read(racks[1])==nil)
local platform=object("Platform")
platform.PlatformCard=object("Card")
platform.CapacitySection=object("Section")
stack:add(platform.CapacitySection)
ops.Pages.active=platform
timers[2]()
press(stack.children[4].children[1])
assert(lab.ActiveModelId==1)
press(stack.children[4].children[2])
assert(A.read(racks[3])==30)
ops.Pages.active=compute
timers[2]()
assert(#stack.children==4)
racks[1].GetTokensPerSecond=function() return 0 end
assert(not pcall(A.change,{racks[1]},50))
print("Simulated Company, rack service, Compute groups, stock platform controls, rollback and saved label roundtrip passed.")
