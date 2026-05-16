-----------------------------------------------------------------------------
-- DragonFruit
-- Automatically uses a DragonFruit (ID 11682) if one is found in inventory
-----------------------------------------------------------------------------
macro(10200, "DragonFruit", function()
    if findItem(11682) then
        use(11682)
    end
end)
