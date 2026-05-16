macro(1000, "Stack items", function()
    local containers = g_game.getContainers()
    local toStack = {}
    for index, container in pairs(containers) do
      if not container.lootContainer then -- ignore monster containers
        for i, item in ipairs(container:getItems()) do
          if item:isStackable() and item:getCount() < 1000 then
            local stackWith = toStack[item:getId()]
            if stackWith then
              g_game.move(item, stackWith[1], math.min(stackWith[2], item:getCount()))
              return
            end
            toStack[item:getId()] = {container:getSlotPosition(i - 1), 1000 - item:getCount()}
          end
        end
      end
    end
  end)
  UI.Separator()