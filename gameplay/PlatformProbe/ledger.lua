-- Checkpoints of the reserve, matched to a save by the counters the game saves itself.
--
-- The game has no place for mod data in its saves and does not tell mods which
-- save is loaded or when it saves. It does save company totals that only ever
-- grow. A loaded save therefore lies between two checkpoints of the session it
-- was saved in, and the earlier one holds its reserve. This also works for
-- copied saves and after quitting without saving.
local M={}
M.COUNTERS={"costs","income","resale","earned"}
local KEEP_SESSIONS=50
local RECENT=90      -- newest checkpoints of a session that are never thinned
local THIN=6         -- of the older ones, keep one in this many

local function finite(n) return type(n)=="number" and n>=0 and n<2^53 end

function M.encode(session,c)
  return ("%s\t%.0f\t%.0f\t%.0f\t%.0f\t%.3f\t%.0f\t%s\t%d"):format(session,
    c.costs,c.income,c.resale,c.earned,c.reserved,c.spent,c.name,c.share)
end

-- Sessions in file order, oldest first. Damaged lines are skipped.
function M.decode(text)
  local sessions,byId={},{}
  for line in (text or ""):gmatch("[^\r\n]+") do
    local id,costs,income,resale,earned,reserved,spent,name,share=
      line:match("^([^\t]+)\t(%d+)\t(%d+)\t(%d+)\t(%d+)\t([%d%.]+)\t(%d+)\t([^\t]*)\t?(%d*)$")
    local c=id and {costs=tonumber(costs),income=tonumber(income),resale=tonumber(resale),
      earned=tonumber(earned),reserved=tonumber(reserved),spent=tonumber(spent),name=name,
      share=math.min(tonumber(share) or 50,100)} -- files from 0.3.0 have no share
    if c and finite(c.costs) and finite(c.income) and finite(c.resale) and finite(c.earned)
      and finite(c.reserved) and finite(c.spent) then
      if not byId[id] then
        byId[id]={id=id}
        sessions[#sessions+1]=byId[id]
      end
      table.insert(byId[id],c)
    end
  end
  return sessions
end

local function reached(now,c)
  for _,key in ipairs(M.COUNTERS) do if now[key]<c[key] then return false end end
  return true
end
-- The last checkpoint has no successor, and the first second after a load can
-- already pass the next one in some counters but not in others.
local function near(now,c)
  for _,key in ipairs(M.COUNTERS) do
    if now[key]-c[key]>5000+c[key]*.05 then return false end
  end
  return true
end

-- Returns the checkpoint of a loaded save, or nil. Newer sessions win, since
-- they overwrote the save of the older ones.
function M.find(sessions,now)
  for i=#sessions,1,-1 do
    local s=sessions[i]
    for j=#s,1,-1 do
      local c,later=s[j],s[j+1]
      if c.name==now.name and reached(now,c) then
        if later and reached(later,now) or near(now,c) then return c end
        break
      end
    end
  end
end

function M.compact(sessions)
  local kept={}
  for i=math.max(1,#sessions-KEEP_SESSIONS+1),#sessions do
    local s=sessions[i]
    local copy={id=s.id}
    for j,c in ipairs(s) do
      if j>#s-RECENT or (j-1)%THIN==0 then copy[#copy+1]=c end
    end
    kept[#kept+1]=copy
  end
  return kept
end

function M.dump(sessions)
  local lines={}
  for _,s in ipairs(sessions) do
    for _,c in ipairs(s) do lines[#lines+1]=M.encode(s.id,c) end
  end
  return #lines>0 and table.concat(lines,"\n").."\n" or ""
end
return M
