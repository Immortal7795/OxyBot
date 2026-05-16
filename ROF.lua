macro(500, "Buy ROF", function()
local ROF_ID = 3048
local finger = getFinger()
if not finger or finger:getId() ~= ROF_ID then
  say ("!rof")
end
end)