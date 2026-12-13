-- To opt in locally, change "release" to "dev-test" and restart.
local BUILD_MODE = "release"
local M = {}

-- game.is_standalone() and game.is_test_save() must verify live state.
-- Host authority alone is not enough. Missing or uncertain checks fail closed.
function M.set_up(register, game)
  if BUILD_MODE ~= "dev-test" then return false end
  local setters = {
    dct_test_level = {fn = game.set_level, min = 1},
    dct_test_balance = {fn = game.set_balance, min = 0},
    dct_test_tokens = {fn = game.set_tokens, min = 0},
  }
  if type(game.is_standalone) ~= "function" or type(game.is_test_save) ~= "function" then
    return false
  end
  for _, entry in pairs(setters) do
    if type(entry.fn) ~= "function" then return false end
  end
  for name, entry in pairs(setters) do
    local apply, min = entry.fn, entry.min
    register(name, function(value)
      if game.is_standalone() ~= true or game.is_test_save() ~= true then
        return false, "Only available in a local test save."
      end
      if type(value) ~= "string" or not value:match("^%d+$") then
        return false, "Supply a whole, non-negative number."
      end
      local n = tonumber(value)
      if not n or n < min or n > 9007199254740991 then
        return false, "Value outside the supported range."
      end
      return apply(n)
    end)
  end
  return true
end
return M
