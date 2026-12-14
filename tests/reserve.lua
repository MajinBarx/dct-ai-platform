-- The reserve across saves, loads, restarts and other companies. No game needed.
package.path="gameplay/PlatformProbe/?.lua;"..package.path
local ledger=require("ledger")
local function point(n,reserved,name)
  return {costs=n*100,income=n*300,resale=0,earned=n*20,reserved=reserved or n,spent=n*2,name=name or "Chat",share=n%101}
end
local function found(s,n,name) local c=ledger.find(s,point(n,0,name)); return c and c.reserved end

local s={{id="a"}}
for n=100,200,10 do s[1][#s[1]+1]=point(n) end
assert(found(s,100)==100 and found(s,155)==150,"use the last checkpoint before the save")
assert(found(s,203)==200 and found(s,99)==nil and found(s,2000)==nil)
assert(found(s,155,"Other")==nil,"another platform must not receive the reserve")
-- Load the save from 130 again and continue differently. The newer session wins.
s[2]={id="b"}
for n=130,180,10 do s[2][#s[2]+1]=point(n,n+5000) end
assert(found(s,165)==5160 and found(s,120)==120)
-- The first moment after a load may pass the next checkpoint in one counter only.
local mixed=point(159,0)
mixed.costs=16050
assert(ledger.find(s,mixed).reserved==5150)

local text=ledger.dump(s)
local back=ledger.decode(text)
assert(#back==2 and ledger.dump(back)==text)
local old=ledger.decode("a\t100\t300\t0\t20\t5.000\t2\tChat\na\t200\t300\t0\t20\t5.000\t2\tChat\t999")
assert(old[1][1].share==50 and old[1][2].share==100,"0.3.0 files have no share")
back=ledger.decode("garbage\nx\t1\t2\n"..text.."b\t18100\t54")
assert(#back==2 and ledger.dump(back)==text,"a damaged line must not cost the others")
local long={{id="l"}}
for n=1,1000 do long[1][n]=point(1000+n) end
local small=ledger.compact(long)
assert(#small[1]<260 and small[1][1].reserved==1001 and small[1][#small[1]].reserved==2000)
assert(found(small,1999)==1999 and found(small,1500)>=1494)

-- Driver with a simulated game and a real file.
local path=os.tmpname()
local clock,tick=1000,nil
local realTime=os.time
os.time=function() return clock end
package.loaded["dctmk.patches"]={mods_dir="mods"}
package.loaded["dctmk.util"]={join=function(_,name) assert(name=="_PlatformProbe_reserve.txt"); return path end,
  read_file=function(p) local f=io.open(p,"rb"); if not f then return end local t=f:read("*a"); f:close(); return t end,
  write_file=function(p,t) local f=assert(io.open(p,"wb")); f:write(t); f:close(); return true end}
DCT={mod={id="PlatformProbe"},log=function() end,warn=function(f,...) error(f:format(...)) end,
  value=function(v) return v end,every=function(_,fn) tick=fn end}
local reserved,spent,live,racks,percent=0,0,true,true,50
local bridge={active=function() return live end,read=function() return reserved,spent,clock end,
  restore=function(r,p) reserved,spent=reserved+r,spent+p end}
local game
local function newGame(costs,earned,name)
  reserved,spent,percent=0,0,50
  game={TotalRunningCosts=costs,TotalAutomaticIncome=costs*2,TotalTokenResale=0,
    Platform={IsValid=function() return true end,State={Name=name,TotalEarned=earned}}}
end
local restart
local function start()
  package.loaded.reserve=nil
  restart=require("reserve")(bridge,function() return game end,function() return racks end,
    function(pct) percent=pct or percent; return percent end)
end
local function play(seconds)
  for i=1,seconds do
    clock=clock+1
    game.TotalRunningCosts=game.TotalRunningCosts+100
    game.TotalAutomaticIncome=game.TotalAutomaticIncome+200
    game.Platform.State.TotalEarned=game.Platform.State.TotalEarned+10
    reserved,spent=reserved+5,spent+1
    tick()
  end
end
start()
newGame(0,0,"Chat")
tick()
play(300)
-- Changed right before the save: the save must find the new percentage.
percent=80
play(1)
local saved={game.TotalRunningCosts,game.Platform.State.TotalEarned,reserved,spent}
percent=10
play(120)
-- Same process: back to the older save. The counters arrive late.
newGame(0,0,"")
restart()
tick()
assert(reserved==0)
newGame(saved[1],saved[2],"Chat")
tick()
assert(percent==80 and reserved<=saved[3] and reserved>=saved[3]-50 and spent<=saved[4] and spent>=saved[4]-10)
tick()
assert(reserved<=saved[3],"restore only once")
play(60)
local costs,earned,before=game.TotalRunningCosts,game.Platform.State.TotalEarned,reserved
-- New process.
start()
newGame(costs,earned,"Chat")
tick()
assert(percent==80 and reserved<=before and reserved>=before-50)
-- A different company starts empty.
start()
newGame(costs,earned,"Rival")
tick()
assert(reserved==0 and spent==0 and percent==50)
-- Nothing is read or restored while routing is off.
start()
live=false
newGame(costs,earned,"Chat")
tick()
assert(reserved==0)
live=true
tick()
assert(reserved>0)
-- No racks and no reserve: no file growth.
local size=#package.loaded["dctmk.util"].read_file(path)
start()
racks=false
newGame(50,0,"Empty")
for i=1,50 do clock=clock+1; game.TotalRunningCosts=game.TotalRunningCosts+1; tick() end
assert(#package.loaded["dctmk.util"].read_file(path)==size)
os.remove(path)
os.time=realTime
print("Reserve checkpoint, reload, restart and other-company checks passed.")
