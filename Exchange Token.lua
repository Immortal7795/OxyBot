macro(1000, "Exchange tokens", function()
  local tokens = player:getItemsCount(6526)
  if tokens > 1000 then return g_game.use(findItem(6526)) end
end)
UI.Separator()
