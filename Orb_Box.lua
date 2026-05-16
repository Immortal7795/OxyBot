--[[
  < Monster Box & Orb Collector >
  Based on Immortal's UI Template
]]--

-- ============================================================
-- CONFIG
-- ============================================================

local boxItemId = 44568
local orbItemId = 35575

storage.boxOrbCollector = storage.boxOrbCollector or {
    boxActive       = false,
    orbActive       = false,
    cavebotBox      = false,
    cavebotOrb      = false,
    enemiesMax      = 10,
}
local config = storage.boxOrbCollector

local colors = {
    green  = "#008000",
    red    = "#FF0000",
}

local H_CLOSED = 46
local H_OPEN   = 104

local orbMacroActive = true

-- ============================================================
-- UI
-- ============================================================

UI.Separator()
UI.Label("Box + Orb Collector:")

local uiMain = setupUI([[
Panel
  height: 46

  BotSwitch
    id: boxActive
    !text: tr('Box')
    font: cipsoftFont
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.horizontalCenter
    height: 20
    margin-top: 2
    margin-left: 5
    margin-right: 2

  BotSwitch
    id: orbActive
    !text: tr('Orb')
    font: cipsoftFont
    anchors.top: parent.top
    anchors.left: parent.horizontalCenter
    anchors.right: parent.right
    height: 20
    margin-top: 2
    margin-left: 2
    margin-right: 5

  Button
    id: configBtn
    !text: tr('-- Config --')
    font: cipsoftFont
    anchors.top: boxActive.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    height: 18
    margin-top: 2
    margin-left: 5
    margin-right: 5

  Panel
    id: cfgPanel
    anchors.top: configBtn.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    height: 56
    margin-top: 2
    visible: false

    Button
      id: cavebotBoxBtn
      !text: tr('CaveBot Off')
      font: cipsoftFont
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.horizontalCenter
      height: 20
      margin-top: 2
      margin-left: 5
      margin-right: 2
      color: #FF0000

    Button
      id: cavebotOrbBtn
      !text: tr('CaveBot Off')
      font: cipsoftFont
      anchors.top: parent.top
      anchors.left: parent.horizontalCenter
      anchors.right: parent.right
      height: 20
      margin-top: 2
      margin-left: 2
      margin-right: 5
      color: #FF0000

    Label
      id: enemiesLabel
      anchors.top: cavebotBoxBtn.bottom
      anchors.left: parent.left
      margin-top: 4
      margin-left: 5
      text: Enemies Max:
      font: cipsoftFont

    BotTextEdit
      id: enemiesInput
      anchors.top: cavebotBoxBtn.bottom
      anchors.left: enemiesLabel.right
      size: 40 20
      margin-top: 2
      margin-left: 5
      font: cipsoftFont
]])
uiMain:setId("BoxOrbCollector")

-- ============================================================
-- INIT
-- ============================================================

local cfg = uiMain.cfgPanel

uiMain.boxActive:setOn(config.boxActive)
uiMain.orbActive:setOn(config.orbActive)

cfg.cavebotBoxBtn:setText(config.cavebotBox and "CaveBot On" or "CaveBot Off")
cfg.cavebotBoxBtn:setColor(config.cavebotBox and colors.green or colors.red)
cfg.cavebotOrbBtn:setText(config.cavebotOrb and "CaveBot On" or "CaveBot Off")
cfg.cavebotOrbBtn:setColor(config.cavebotOrb and colors.green or colors.red)
cfg.enemiesInput:setText(tostring(config.enemiesMax or 10))

-- ============================================================
-- CONFIG TOGGLE
-- ============================================================

uiMain.configBtn.onClick = function()
    local show = not cfg:isVisible()
    cfg:setVisible(show)
    uiMain:setHeight(show and H_OPEN or H_CLOSED)
    uiMain.configBtn:setText(show and "-- Close --" or "-- Config --")
end

-- ============================================================
-- CAVEBOT BUTTONS
-- ============================================================

cfg.cavebotBoxBtn.onClick = function()
    config.cavebotBox = not config.cavebotBox
    cfg.cavebotBoxBtn:setText(config.cavebotBox and "CaveBot On" or "CaveBot Off")
    cfg.cavebotBoxBtn:setColor(config.cavebotBox and colors.green or colors.red)
end

cfg.cavebotOrbBtn.onClick = function()
    config.cavebotOrb = not config.cavebotOrb
    cfg.cavebotOrbBtn:setText(config.cavebotOrb and "CaveBot On" or "CaveBot Off")
    cfg.cavebotOrbBtn:setColor(config.cavebotOrb and colors.green or colors.red)
end

-- ============================================================
-- ENEMIES MAX INPUT
-- ============================================================

cfg.enemiesInput.onTextChange = function(_, text)
    local val = tonumber(text)
    if val and val >= 0 and val <= 100 then
        config.enemiesMax = val
    end
end

-- ============================================================
-- SWITCHES
-- ============================================================

uiMain.boxActive.onClick = function(widget)
    config.boxActive = not widget:isOn()
    widget:setOn(config.boxActive)
end

uiMain.orbActive.onClick = function(widget)
    config.orbActive = not widget:isOn()
    widget:setOn(config.orbActive)
end

-- ============================================================
-- BACKGROUND MACROS
-- ============================================================

macro(1000, function()
    if not config.boxActive then return end
    
    local playerPos = g_game.getLocalPlayer():getPosition()
    local nearbyMonsters = 0
    
    for _, mob in ipairs(getSpectators()) do
        if getDistanceBetween(playerPos, mob:getPosition()) <= 7 and mob:isMonster() then
            nearbyMonsters = nearbyMonsters + 1
        end
    end
    
    if nearbyMonsters > (config.enemiesMax or 10) then return end
    
    for _, tile in ipairs(g_map.getTiles(posz())) do
        for _, item in ipairs(tile:getItems()) do
            if item:getId() == boxItemId then
                if config.cavebotBox then
                    CaveBot.setOff()
                    autoWalk(tile:getPosition(), 20, { ignoreNonPathable = true })
                    schedule(2000, function() CaveBot.setOn() end)
                else
                    autoWalk(tile:getPosition(), 20, { ignoreNonPathable = true })
                end
                return
            end
        end
    end
end)

macro(1000, function()
    if not config.orbActive then return end
    if not orbMacroActive then return end
    
    for _, tile in ipairs(g_map.getTiles(posz())) do
        for _, item in ipairs(tile:getItems()) do
            if item:getId() == orbItemId then
                if config.cavebotOrb then
                    CaveBot.setOff()
                    autoWalk(tile:getPosition(), 20, { ignoreNonPathable = true })
                    schedule(2000, function() CaveBot.setOn() end)
                else
                    autoWalk(tile:getPosition(), 20, { ignoreNonPathable = true })
                end
                return
            end
        end
    end
end)

-- ============================================================
-- ORB ERROR HANDLER
-- ============================================================

onTextMessage(function(mode, text)
    if text == "It is not your orb bonus." or text == "There is no way." then
        orbMacroActive = false
        schedule(10000, function() orbMacroActive = true end)
    end
end)

UI.Separator()