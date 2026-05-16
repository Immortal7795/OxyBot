local macroName = 'exeta amp';
local macroDelay = 100;
local tabName = setDefaultTab('Oxy');


macro(macroDelay, macroName, function()
    if g_game.isAttacking() and 
    distanceFromPlayer(g_game.getAttackingCreature():getPosition()) <= 1 and 
    manapercent() > 30 then
        say("exeta amp")
        delay(5000)
    end
end, tabName)
