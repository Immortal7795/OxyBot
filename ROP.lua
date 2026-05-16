macro(500, "Buy ROP", function()
local ROP_ID = 6300
local finger = getFinger()
if not finger or finger:getId() ~= ROP_ID then
  say ("!rop")
end
end)