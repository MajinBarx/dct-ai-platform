-- Both approvals, the ModKit patch group and the live check, with a simulated DLL.
package.path="gameplay/PlatformProbe/?.lua;"..package.path
local function hex(n,size) return (("%02X "):format(n):rep(size):gsub(" $","")) end
local SITES={{25,0},{62,0},{12,6},{12,10},{1,2},{1,1},{1,3},{1,3}}
local function bound()
  local lines={}
  for i,site in ipairs(SITES) do lines[i]=hex(i,site[1]).."\n" end
  return table.concat(lines)
end
local codeApproved,dllReason,bindAnswer=false,"not approved",bound()
local calls,answer={},"0 0.000 0"
local clock=1000
local realTime=os.time
os.time=function() return clock end
package.loaded["dctmk.util"]={join=function(a,b) return a.."/"..b end,trim=function(s) return (s:gsub("^%s+",""):gsub("%s+$","")) end,
  read_file=function() return codeApproved and "Other\n PlatformProbe # yes\n" or "# PlatformProbe" end}
local patches={mods_dir="mods",groups={}}
local early=0
function patches.sync(allow)
  early=early+1
  assert(allow("PlatformProbe") and not allow("Other"),"only this mod may be applied early")
  for i,item in ipairs(patches.groups[1].items) do assert(item.replace==hex(i,SITES[i][1]),"the DLL bytes must be in place first") end
end
package.loaded["dctmk.patches"]=patches
local handlers,logs,warnings={},{},{}
DCT={mod={id="PlatformProbe",dir="mods/PlatformProbe"},has_authority=function() return true end,
  on=function(n,f) handlers[n]=f end,
  log=function(f,...) logs[#logs+1]=f:format(...) end,warn=function(f,...) warnings[#warnings+1]=f:format(...) end,
  dll=function(file)
    assert(file=="platform.dll")
    if dllReason then return nil,dllReason end
    return {call=function(name,text)
      calls[#calls+1]={name,text}
      if name=="ai_bind" then return bindAnswer end
      if name=="ai_state" then return answer end
      return ""
    end}
  end}
local function load()
  local items={}
  for i,site in ipairs(SITES) do
    local bytes=hex(0x90,site[1])
    items[i]={offset=site[2],find=(hex(0xCC,site[2]).." "..bytes.." CC"):gsub("^ ",""),expect=bytes,replace=bytes}
  end
  patches.groups={{mod="PlatformProbe",file="production.json",state="loaded",items=items}}
  package.loaded.bridge=nil
  local b=require("bridge")
  handlers.mods_loaded()
  return b,patches.groups[1]
end
local function inert(group) for _,i in ipairs(group.items) do if i.replace~=i.expect then return false end end return true end
local function apply(group)
  group.state="active"
  for _,i in ipairs(group.items) do i.active=true end
end

local b,g=load()
assert(inert(g) and not b.active() and b.message:find("Enable code changes"))
codeApproved=true
b,g=load()
assert(inert(g) and b.message:find("dll_mods.txt",1,true))
apply(g)
assert(not b.active(),"stock bytes without the approved DLL must not count as active")
dllReason="missing"
b,g=load()
assert(inert(g) and b.message:find("missing"))
dllReason,bindAnswer=nil,nil
b,g=load()
assert(inert(g) and b.message:find("Unsupported executable") and not b.active())
bindAnswer="90\n90\n"
b,g=load()
assert(inert(g) and b.message:find("Unexpected"))

assert(early==0,"nothing may be applied without both approvals")
bindAnswer=bound()
warnings={}
b,g=load()
assert(early==1)
assert(g.items[1].replace==hex(1,25) and g.items[2].replace==hex(2,62) and g.items[8].replace==hex(8,1) and not b.active())
apply(g)
assert(not b.active() and not b.active() and #warnings==1 and b.message:find("mismatch"))
answer="1 12.500 7"
clock=clock+2
calls={}
assert(b.active() and b.active())
local reserved,spent,at=b.read()
assert(reserved==12.5 and spent==7 and at==clock and #calls==1,"one DLL call must serve repeated reads")
clock=clock+2
b.read()
assert(#calls==2)
b.restore(1234.5678,99)
assert(calls[3][1]=="ai_restore" and calls[3][2]=="1234.568 99")
b.read()
assert(#calls==4,"a restore must drop the cached state")
b.setShare(35)
assert(calls[#calls][1]=="ai_share" and calls[#calls][2]=="35")
g.items[8].active=false
assert(not b.active())
os.time=realTime
print("Approval, inert patches, live check and DLL call cache checks passed.")
