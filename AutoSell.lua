--[[
  < Immortal's Script >
  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  GitHub: https://github.com/Immortal7795
  Discord: immortal243535
  
  Description: Auto-sell items using Gold Key and Token Key
  Version: 1.0.0
]]--

UI.Label("Auto Sell:")

local ui = setupUI([[
Panel
  height: 140
  padding: 2

  BotSwitch
    id: title
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right
    text-align: center
    !text: tr('Auto Seller')

  Label
    id: labelGold
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    text: Gold Key Items
    text-align: center
    background-color: #00000044
    margin-top: 4
    height: 14

  BotItem
    id: goldKey
    anchors.top: prev.bottom
    anchors.left: parent.left
    margin-top: 3

  BotContainer
    id: SellItemsGold
    anchors.top: labelGold.bottom
    anchors.left: goldKey.right
    anchors.right: parent.right
    margin-top: 3
    margin-left: 3
    height: 34

  Label
    id: labelToken
    anchors.top: goldKey.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    text: Token Key Items
    text-align: center
    background-color: #00000044
    margin-top: 4
    height: 14

  BotItem
    id: tokenKey
    anchors.top: prev.bottom
    anchors.left: parent.left
    margin-top: 3

  BotContainer
    id: SellItemsToken
    anchors.top: labelToken.bottom
    anchors.left: tokenKey.right
    anchors.right: parent.right
    margin-top: 3
    margin-left: 3
    height: 34
]])

-- Init storage
if not storage.Seller then storage.Seller = {} end
local config = storage.Seller
if config.enabled == nil then config.enabled = false end
if config.SellItemsGold == nil then config.SellItemsGold = {} end
if config.SellItemsToken == nil then config.SellItemsToken = {} end
if config.goldKey == nil then config.goldKey = 1722 end
if config.tokenKey == nil then config.tokenKey = 1723 end

-- Toggle
ui.title:setOn(config.enabled)
ui.title.onClick = function(widget)
    config.enabled = not config.enabled
    ui.title:setOn(config.enabled)
end

-- Gold Key container
UI.Container(function()
    config.SellItemsGold = ui.SellItemsGold:getItems()
end, true, nil, ui.SellItemsGold)
ui.SellItemsGold:setItems(config.SellItemsGold)

-- Token Key container
UI.Container(function()
    config.SellItemsToken = ui.SellItemsToken:getItems()
end, true, nil, ui.SellItemsToken)
ui.SellItemsToken:setItems(config.SellItemsToken)

-- Key slots
ui.goldKey.onItemChange = function(widget)
    config.goldKey = widget:getItemId()
end
ui.goldKey:setItemId(config.goldKey)

ui.tokenKey.onItemChange = function(widget)
    config.tokenKey = widget:getItemId()
end
ui.tokenKey:setItemId(config.tokenKey)

-- Helper: extract item IDs
local function properTable(t)
    local r = {}
    for _, entry in pairs(t) do
        table.insert(r, entry.id)
    end
    return r
end

-- Main loop
macro(500, function()
    if not config.enabled then return end

    local containers = getContainers()

    for _, container in pairs(containers) do
        for _, item in ipairs(container:getItems()) do
            if table.find(properTable(config.SellItemsGold), item:getId()) then
                useWith(config.goldKey, item)
            end
        end
    end

    for _, container in pairs(containers) do
        for _, item in ipairs(container:getItems()) do
            if table.find(properTable(config.SellItemsToken), item:getId()) then
                useWith(config.tokenKey, item)
            end
        end
    end
end)