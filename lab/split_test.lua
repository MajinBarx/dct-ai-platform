local split = dofile("split.lua").split
local company, platform, carry = split(1000, 30, 0)
assert(company == 700 and platform == 300 and carry == 0)
local total_company, total_platform, remainder = 0, 0, 0
for i=1,100 do
  local c,p,r = split(1, 30, remainder)
  assert(c+p == 1)
  total_company, total_platform, remainder = total_company+c, total_platform+p, r
end
assert(total_company==70 and total_platform==30 and remainder==0)
for n=0,100 do
  for share=0,100 do
    for rem=0,99 do
      local c,p,r=split(n,share,rem)
      assert(c>=0 and p>=0 and c+p==n and r>=0 and r<100)
      assert(p*100+r==n*share+rem)
    end
  end
end
assert(not pcall(split,1,-1,0))
assert(not pcall(split,-1,30,0))
assert(not pcall(split,1,30,100))
print("Split tests passed: 1,020,100 combinations conserve credits and carry.")
