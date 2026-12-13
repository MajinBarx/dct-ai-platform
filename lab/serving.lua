-- Pure serving rules. Not loaded by the game until accounting integration is verified.
local M = {}

local function nonnegative(n, label)
  assert(type(n) == "number" and n >= 0 and n < math.huge, label)
  return n
end

function M.serve(racks, assignments, platform, model, demand)
  assert(type(platform) == "string" and platform ~= "", "platform ID required")
  demand = nonnegative(demand, "invalid demand")
  local cost = nonnegative(model.tokens_per_request, "invalid model token cost")
  assert(cost > 0, "model token cost must be positive")
  local quality = nonnegative(model.quality, "invalid model quality")
  assert(quality <= 1, "model quality must be between 0 and 1")
  local tps = 0
  for id, rack in pairs(racks) do
    if assignments[id] == platform and rack.stock_excluded ~= true then
      return nil, "stock workload exclusion not verified: " .. tostring(id)
    end
    if assignments[id] == platform and rack.online == true then
      tps = tps + nonnegative(rack.effective_tps, "invalid effective throughput")
    end
  end
  local served = math.min(demand, tps / cost)
  return {
    available_tokens_per_second = tps,
    served_requests_per_second = served,
    unserved_requests_per_second = demand - served,
    quality_adjusted_requests_per_second = served * quality,
  }
end

return M
