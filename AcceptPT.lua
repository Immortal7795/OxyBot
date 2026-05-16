macro(1000,"Auto Aceptar Party",function() 
  if player:getShield() > 2 then return end 
  for s, spec in pairs(getSpectators(false)) do
    if spec:getShield() == 1 then
      g_game.partyJoin(spec:getId())
      delay(1000)
    end
  end
end)
UI.Separator()