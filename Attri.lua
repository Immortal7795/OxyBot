local attrs = macro(50000, "ATTRIBUTES alarm", function() return false end)
onMissle(function(missle)
 if attrs.isOff() then return end
  local src = missle:getSource()
   if src.z ~= posz() then
 return
end

 local shooterTile = g_map.getTile(src)
  if shooterTile then
    if missle:getId() == 19 then
   shooterTile:setText("ATTRIBUTE", "red")
  print("Attribute Place: " ..shooterTile:getPosition().x .. ", " .. shooterTile:getPosition().y .. ", " .. shooterTile:getPosition().z)
  return playSound("/sounds/alarm.ogg")
  end
 end
end)
UI.Separator()