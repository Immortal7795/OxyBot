macro(100, "Exeta Res", function()
  if g_game.isAttacking() and not isInProtectionZone() then
  say(storage.Exeta)
  delay(2000)
end
end)

addTextEdit("Exeta", storage.Exeta or "Exeta Res", function(widget, text) 
  storage.Exeta = text
  end)
  UI.Separator()