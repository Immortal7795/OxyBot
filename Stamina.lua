--[[
  < Immortal's Stamina Script >
  GitHub: https://github.com/Immortal7795
  Discord: immortal243535

  Description: automatically using stamina items when stamina is below a certain threshold.
  Version: 1.5.0
]]

local staminas = { 45424 }

storage.staminaBot = storage.staminaBot or {
    item      = staminas[1],
    threshold = 40,
}
local config = storage.staminaBot

local colors = {
    green  = "#008000",
    orange = "#ED7117",
    red    = "#FF0000",
    gray   = "#888888",
}

-----------------------------------------------------------------------
-- Helpers
-----------------------------------------------------------------------

local function nextItem(uiItem, collection)
    for i = 1, #collection do
        if uiItem:getItemId() == collection[i] then
            local n = collection[i % #collection + 1]
            uiItem:setItemId(n)
            return n
        end
    end
    uiItem:setItemId(collection[1])
    return collection[1]
end

local function previousItem(uiItem, collection)
    for i = 1, #collection do
        if uiItem:getItemId() == collection[i] then
            local p = collection[(i - 2) % #collection + 1]
            uiItem:setItemId(p)
            return p
        end
    end
    uiItem:setItemId(collection[#collection])
    return collection[#collection]
end

-----------------------------------------------------------------------
-- Main Panel
-----------------------------------------------------------------------

local sec = setupUI([[
Panel
  layout:
    type: verticalBox
    fit-children: true
]])
sec:setId("StaminaBot")

-----------------------------------------------------------------------
-- Macro Toggle
-----------------------------------------------------------------------

local staInfo
local mStamina = macro(10000, "Stamina", function()
    if not staInfo then return end

    if isInPz() then
        staInfo:setText("In PZ")
        staInfo:setColor(colors.orange)
        return
    end

    local ok, sta = pcall(stamina)
    local staHours = (ok and type(sta) == "number") and (sta / 60) or nil

    if not staHours then
        staInfo:setText("Can't read stamina")
        staInfo:setColor(colors.red)
        return
    end

    local threshold = config.threshold or 40
    if staHours < threshold then
        local item = findItem(config.item)
        if item then
            use(item)
            staInfo:setText(string.format("Used! %.1fh", staHours))
            staInfo:setColor(colors.green)
        else
            staInfo:setText("Item not found!")
            staInfo:setColor(colors.red)
        end
    else
        staInfo:setText(string.format("%.1f / %.0fh", staHours, threshold))
        staInfo:setColor(colors.green)
    end
end, sec)

-----------------------------------------------------------------------
-- Status Label
-----------------------------------------------------------------------

staInfo = setupUI([[
Label
  height: 16
  margin-top: 3
  margin-left: 5
  margin-right: 5
  text-align: center
  background: #292A2A
  text: Off
  color: #888888
  font: cipsoftFont
]], sec)

-----------------------------------------------------------------------
-- Config Toggle Button
-----------------------------------------------------------------------

local configBtn = setupUI([[
Button
  height: 13
  margin-top: 3
  margin-left: 5
  margin-right: 5
  font: cipsoftFont
]], sec)
configBtn:setText("-- Config --")

-----------------------------------------------------------------------
-- Config Panel (hidden by default)
-----------------------------------------------------------------------

local cfgPanel = setupUI([[
Panel
  height: 44
  margin-top: 3
  margin-left: 5
  margin-right: 5
  visible: false

  BotItem
    id: staItem
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: parent.left
    &selectable: false
    &editable: false
    virtual: true

  Button
    id: staPre
    !text: tr('<')
    font: cipsoftFont
    size: 17 14
    anchors.verticalCenter: staItem.verticalCenter
    anchors.left: staItem.right
    margin-left: 4

  Button
    id: staPro
    !text: tr('>')
    font: cipsoftFont
    size: 17 14
    anchors.verticalCenter: staItem.verticalCenter
    anchors.left: staPre.right
    margin-left: 2

  Label
    id: threshLbl
    anchors.top: parent.top
    anchors.right: parent.right
    margin-top: 3
    margin-right: 5
    text: Refill below:
    color: #CCCCCC
    height: 14
    font: cipsoftFont

  Label
    id: threshUnit
    anchors.bottom: parent.bottom
    anchors.right: parent.right
    margin-bottom: 4
    margin-right: 5
    text: h
    color: #f0a030
    size: 8 16
    font: cipsoftFont

  BotTextEdit
    id: threshInput
    anchors.verticalCenter: threshUnit.verticalCenter
    anchors.right: threshUnit.left
    margin-right: 3
    size: 30 16
]], sec)

cfgPanel.staItem:setItemId(config.item or staminas[1])
cfgPanel.threshInput:setText(tostring(config.threshold or 40))

-----------------------------------------------------------------------
-- Handlers
-----------------------------------------------------------------------

configBtn.onClick = function()
    local show = not cfgPanel:isVisible()
    cfgPanel:setVisible(show)
    configBtn:setText(show and "-- Close --" or "-- Config --")
end

cfgPanel.staPro.onClick = function()
    config.item = nextItem(cfgPanel.staItem, staminas)
end
cfgPanel.staPre.onClick = function()
    config.item = previousItem(cfgPanel.staItem, staminas)
end

cfgPanel.threshInput.onTextChange = function(_, text)
    local val = tonumber(text)
    if val then config.threshold = val end
end