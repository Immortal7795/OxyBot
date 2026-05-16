macro(500, "Buy SSA", function()
  local SSA_ID = 3081
  local neck = getNeck()
  if not neck or neck:getId() ~= SSA_ID then
    say ("!ssa")
  end
  end)