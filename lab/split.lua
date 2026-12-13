-- Pure accounting for one confirmed credit. Does not read or change the game.
local M = {}

local function integer(n, min, max)
  return type(n) == "number" and n >= min and n <= max and n % 1 == 0
end

-- Non-rack credits and unassigned racks pass through unchanged.
-- Carry is hundredths of a token, tracked per rack by the game adapter.
function M.split(tokens, percent, carry)
  assert(integer(tokens, 0, 9007199254740991), "expected non-negative whole tokens")
  assert(integer(percent, 0, 100), "expected whole percentage 0 to 100")
  assert(integer(carry, 0, 99), "invalid fractional carry")
  if percent == 0 then return tokens, 0, carry end
  if percent == 100 then return 0, tokens, carry end

  -- Divide first: tokens * percent could exceed Lua's exact integer range.
  local tail = (tokens % 100) * percent + carry
  local platform = math.floor(tokens / 100) * percent + math.floor(tail / 100)
  return tokens - platform, platform, tail % 100
end

return M
