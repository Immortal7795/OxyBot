--[[
  < Immortal's Script >
  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  GitHub: https://github.com/Immortal7795
  Discord: immortal243535
  
  Description: Auto-loot Reward Chest into configured backpacks
  Version: 1.0.0
]]--

-- Storage defaults
storage.lootBackpackId       = storage.lootBackpackId       or 25780
storage.rewardChestId        = storage.rewardChestId        or 19250
storage.maxOpennedContainers = storage.maxOpennedContainers or 5
storage.lootRewardDelay      = storage.lootRewardDelay      or 50
if type(storage.rewardContainerId) ~= "table" then
    storage.rewardContainerId = {44567, 2859, 19202}
end
if type(storage.itemsToLoot) ~= "table" then
    storage.itemsToLoot = {3031, 3043}
end
storage.showLootConfig = storage.showLootConfig or false

-- Forward declarations so helpers can capture macro refs
local m_lootAll, m_main, itemMoverMacro

-- Helpers
local containerItemlist = {}

local function printMessage(msg)
    modules.game_textmessage.displayGameMessage(msg)
end

local function closeAll()
    for _, container in pairs(getContainers()) do
        g_game.close(container)
    end
end

local function getRewardChestContainer()
    for _, container in pairs(getContainers()) do
        if container:getContainerItem():getId() == storage.rewardChestId then
            return container
        end
    end
    return nil
end

local function pushContainer(item) table.insert(containerItemlist, item) end
local function popContainer()       table.remove(containerItemlist, 1) end

local function openNext()
    local cItem = containerItemlist[1]
    if cItem then
        popContainer()
        g_game.open(cItem)
        return true
    end
    return false
end

local function getLootItemsIds()
    local ids = {}
    for _, item in ipairs(storage.itemsToLoot) do
        if type(item) == "table" and item.id then
            table.insert(ids, item.id)
        elseif type(item) == "number" then
            table.insert(ids, item)
        end
    end
    return ids
end

local function getRewardContainerIds()
    local ids = {}
    if type(storage.rewardContainerId) == "table" then
        for _, v in ipairs(storage.rewardContainerId) do
            if type(v) == "table" and v.id then
                table.insert(ids, v.id)
            elseif type(v) == "number" then
                table.insert(ids, v)
            end
        end
    end
    return ids
end

local function isRewardContainer(id)
    return table.find(getRewardContainerIds(), id) ~= nil
end

local function isContainerInLastPage(container)
    local currentPage = 1 + math.floor(container:getFirstIndex() / container:getCapacity())
    local pages       = 1 + math.floor(math.max(0, (container:getSize() - 1)) / container:getCapacity())
    return currentPage == pages
end

local function nextContainerPage(container)
    local btn = container.window:recursiveGetChildById('nextPageButton')
    btn.onClick()
end

local function canCloseRewardContainer(container)
    local lootItemsIds = getLootItemsIds()
    if m_lootAll.isOn() and #container:getItems() >= 1 then
        return false
    end
    for _, item in ipairs(container:getItems()) do
        if table.find(lootItemsIds, item:getId()) then return false end
    end
    if container:hasPages() and not isContainerInLastPage(container) then
        nextContainerPage(container)
        return false
    end
    container:getContainerItem().isChecked = true
    container:getContainerItem():hide()
    return true
end

local function closeCheckedContainers()
    for _, container in pairs(getContainers()) do
        local cItemId = container:getContainerItem():getId()
        if isRewardContainer(cItemId) and canCloseRewardContainer(container) then
            g_game.close(container)
        end
    end
end

local function addContainersTolist()
    for _, container in pairs(getContainers()) do
        if container:getContainerItem():getId() == storage.rewardChestId then
            for _, item in ipairs(container:getItems()) do
                if item:isContainer() and not item.isAdded then
                    item.isAdded = true
                    pushContainer(item)
                end
            end
        end
    end
end

local function hasLootedAll()
    for _, container in pairs(getContainers()) do
        local cItemId = container:getContainerItem():getId()
        if isRewardContainer(cItemId) then
            if m_lootAll.isOn() and #container:getItems() > 1 then
                return false
            else
                for _, item in ipairs(container:getItems()) do
                    if table.find(getLootItemsIds(), item:getId()) then
                        return false
                    end
                end
            end
        end
    end
    return true
end

local function finished()
    return #containerItemlist == 0 and hasLootedAll()
end

local function isRewardChestOpen()
    return getRewardChestContainer()
end

local function findAndOpenRewarChest()
    for _, tile in ipairs(g_map.getTiles(posz())) do
        local topT = tile:getTopThing()
        if topT:getId() == storage.rewardChestId then
            g_game.open(topT)
        end
    end
end

local function openBack()
    if getBack() then g_game.open(getBack()) end
end

local function getMainBPId() return getBack():getId() end

local function isContainerOpen(id)
    for _, container in pairs(getContainers()) do
        if container:getContainerItem():getId() == id then return true end
    end
    return false
end

local function openContainerId(id)
    for _, container in pairs(getContainers()) do
        for _, item in ipairs(container:getItems()) do
            if item:getId() == id then return g_game.open(item) end
        end
    end
end

local function isContainerFull(id)
    for _, container in pairs(getContainers()) do
        if container:getContainerItem():getId() == id then
            return #container:getItems() == container:getCapacity()
        end
    end
end

local function openNextBag()
    for _, container in pairs(getContainers()) do
        if container:getContainerItem():getId() == storage.lootBackpackId then
            for _, item in ipairs(container:getItems()) do
                if item:getId() == storage.lootBackpackId then
                    g_game.open(item)
                    schedule(100, function() g_game.close(container) end)
                    return true
                end
            end
        end
    end
    return false
end

-- Macros (registered first so they render at the top of the panel)
m_lootAll = macro(10000, "Loot All", function() end)

local fDelay = 1000 + g_game.getPing()

m_main = macro(fDelay, "Loot Reward Chest", function(m)
    if not isRewardChestOpen() then
        closeAll()
        findAndOpenRewarChest()
        delay(2000)
        return
    end
    if not isContainerOpen(getMainBPId()) then return openBack() end
    if not isContainerOpen(storage.lootBackpackId) then
        return openContainerId(storage.lootBackpackId)
    end
    if isContainerFull(storage.lootBackpackId) then
        if not openNextBag() then
            m.setOff()
            printMessage("Out of shopping bags, turning off.")
        end
        return
    end
    closeCheckedContainers()
    addContainersTolist()
    if #getContainers() >= storage.maxOpennedContainers then return end
    if openNext() then
        return
    elseif not isContainerInLastPage(getRewardChestContainer()) then
        return nextContainerPage(getRewardChestContainer())
    end
    if finished() then
        closeAll()
        printMessage("Finished looting!")
        m.setOff()
    end
end)

onContainerOpen(function(container, previousContainer)
    if m_main.isOn() and container then
        container.window:setHeight(55)
    end
end)

itemMoverMacro = macro(storage.lootRewardDelay, function()
    if not m_main.isOn() then return end
    local lootItemsIds = getLootItemsIds()
    local itemToMove
    for _, container in pairs(getContainers()) do
        local cItemId = container:getContainerItem():getId()
        if isRewardContainer(cItemId) then
            for _, item in ipairs(container:getItems()) do
                if m_lootAll.isOn() then
                    itemToMove = item; break
                elseif table.find(lootItemsIds, item:getId()) then
                    itemToMove = item; break
                end
            end
        end
    end
    if itemToMove then
        for _, container in pairs(getContainers()) do
            if container:getContainerItem():getId() == storage.lootBackpackId then
                g_game.move(itemToMove, container:getSlotPosition(container:getItemsCount()), itemToMove:getCount())
            end
        end
    end
end)

-- Collapsible config (button + widgets appear below the macros)
local configWidgets = {}
local function addConfig(w)
    if w then table.insert(configWidgets, w) end
    return w
end
local function setConfigVisible(v)
    for _, w in ipairs(configWidgets) do w:setVisible(v) end
end

local toggleButton
toggleButton = UI.Button("Show Loot Config", function()
    storage.showLootConfig = not storage.showLootConfig
    toggleButton:setText(storage.showLootConfig and "Hide Loot Config" or "Show Loot Config")
    setConfigVisible(storage.showLootConfig)
end)
toggleButton:setWidth(220)
toggleButton:setHeight(28)
if toggleButton.setColor then toggleButton:setColor("#FFA500") end

-- Config widgets (hidden by default)
local lootBPPanel = setupUI([[
Panel
  height: 35
  Label
    text: Loot Backpack:
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    margin-left: 5
  BotItem
    id: item
    width: 32
    height: 32
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    margin-right: 5
]])
lootBPPanel.item:setItemId(storage.lootBackpackId)
lootBPPanel.item.onItemChange = function(widget)
    storage.lootBackpackId = widget:getItemId()
end
addConfig(lootBPPanel)

local rewardChestPanel = setupUI([[
Panel
  height: 35
  Label
    text: Reward Chest:
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    margin-left: 5
  BotItem
    id: item
    width: 32
    height: 32
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    margin-right: 5
]])
rewardChestPanel.item:setItemId(storage.rewardChestId)
rewardChestPanel.item.onItemChange = function(widget)
    storage.rewardChestId = widget:getItemId()
end
addConfig(rewardChestPanel)

addConfig(UI.Label("Reward Bag IDs:"))
local rewardContainerUI = UI.Container(function(widget, items)
    storage.rewardContainerId = items
end, true)
rewardContainerUI:setHeight(35)
rewardContainerUI:setItems(storage.rewardContainerId)
addConfig(rewardContainerUI)

local maxContainersPanel = setupUI([[
Panel
  height: 25
  Label
    text: Max Open Containers:
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    margin-left: 5
  TextEdit
    id: input
    width: 40
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    margin-right: 5
]])
maxContainersPanel.input:setText(tostring(storage.maxOpennedContainers))
maxContainersPanel.input.onTextChange = function(widget, text)
    local n = tonumber(text)
    if n then storage.maxOpennedContainers = n end
end
addConfig(maxContainersPanel)

local delayPanel = setupUI([[
Panel
  height: 25
  Label
    text: Loot Delay (ms):
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    margin-left: 5
  TextEdit
    id: input
    width: 50
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    margin-right: 5
]])
delayPanel.input:setText(tostring(storage.lootRewardDelay))
delayPanel.input.onTextChange = function(widget, text)
    local n = tonumber(text)
    if n then storage.lootRewardDelay = n end
end
addConfig(delayPanel)

addConfig(UI.Separator())

local itemsLabel = UI.Label("Items To Loot:")
itemsLabel:setColor("#32CD32")
addConfig(itemsLabel)

local itemsToLootContainer = UI.Container(function(widget, items)
    storage.itemsToLoot = items
end, true)
itemsToLootContainer:setHeight(55)
itemsToLootContainer:setItems(storage.itemsToLoot)
addConfig(itemsToLootContainer)

-- Apply initial visibility
toggleButton:setText(storage.showLootConfig and "Hide Loot Config" or "Show Loot Config")
setConfigVisible(storage.showLootConfig)