macro(100, "Sio Friend", function()
  local friendPercent = tonumber(storage.hpfriend)
  local friends = string.split(storage.friendName, ",")
  for i, spec in pairs(getSpectators()) do 
    if spec:getHealthPercent() <= friendPercent then
      say('exura sio "' .. spec:getName())
    end
  end
end)

UI.Label("Player name:")
UI.TextEdit(storage.friendName or "NAME,NAME,NAME", function(widget, text)
  storage.friendName = text
end)

UI.Label("Heal below %:")
UI.TextEdit(storage.hpfriend or "85", function(widget, text)
  storage.hpfriend = text
end)