


macro(500, "explorer",  function()
  for i, tile in ipairs(g_map.getTiles(posz())) do
    for u,item in ipairs(tile:getItems()) do
      if (item and item:getId() == 1722) then
        g_game.use(item)
        return
      end
    end
  end
end)



local explorer_points = { 1722, 1723 }

onAddThing(function(tile, thing)
    if isInPz() then return end
    if thing:isItem() then
        if table.find(explorer_points, thing:getId()) then
            local tmp_text = "EXPLORE POINT"

            if thing:getPosition().z == posz() then
                tile:setText(tmp_text)
                broadcastMessage(tmp_text .. " pos:" .. thing:getPosition().x .. ', ' .. thing:getPosition().y .. ', ' .. thing:getPosition().z)
            else
                local tmppos = tile:getPosition()
                tmppos.z = posz()
                local tmptile = g_map.getTile(tmppos)
                if tmptile then
                    tmptile:setText(tmp_text .. ' ' .. (posz() < thing:getPosition().z and "V" or "^"))
                    broadcastMessage(tmp_text .. " pos:" .. thing:getPosition().x .. ', ' .. thing:getPosition().y .. ', ' .. thing:getPosition().z)
                end
            end
            return
        end
    end
end)
UI.Separator()