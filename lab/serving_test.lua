local m = dofile("serving.lua")
local a = {online=true,effective_tps=120,stock_excluded=true}
local b = {online=true,effective_tps=300,stock_excluded=false}
local racks = {a=a,b=b}
local fast = {tokens_per_request=10,quality=0.6}
local strong = {tokens_per_request=15,quality=1}
assert(m.serve(racks, {}, "site", fast, 30).served_requests_per_second == 0)
local result = assert(m.serve(racks, {a="site"}, "site", fast, 30))
assert(result.available_tokens_per_second == 120 and result.served_requests_per_second == 12)
assert(result.unserved_requests_per_second == 18)
assert(m.serve(racks, {a="site"}, "site", strong, 30).quality_adjusted_requests_per_second > result.quality_adjusted_requests_per_second)
assert(m.serve(racks, {a="site"}, "site", fast, 5).served_requests_per_second == 5)
a.online = false
assert(m.serve(racks, {a="site"}, "site", fast, 30).available_tokens_per_second == 0)
assert(m.serve(racks, {b="site"}, "site", fast, 30) == nil)
print("Serving tests passed")
