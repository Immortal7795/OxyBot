--[[
  < Immortal's Script >
  ???????????????????????????????????
  GitHub: https://github.com/Immortal7795
  Discord: immortal243535
  
  Description: Auto use potions and fishes with floating config window
  Version: 1.2.3
]]--

-- Settings
storage.EXPpotionId          = storage.EXPpotionId          or 36742
storage.LOOTpotionId         = storage.LOOTpotionId         or 36735
storage.selectedPotion       = storage.selectedPotion       or "None"
storage.selectedLeechPotion  = storage.selectedLeechPotion  or "None"
storage.EXPfishId            = storage.EXPfishId            or 12557
storage.LOOTfishId           = storage.LOOTfishId           or 901
storage.selectedFish         = storage.selectedFish         or "None"

if storage.enable_expPotion   == nil then storage.enable_expPotion   = false end
if storage.enable_lootPotion  == nil then storage.enable_lootPotion  = false end
if storage.enable_buffPotion  == nil then storage.enable_buffPotion  = false end
if storage.enable_leechPotion == nil then storage.enable_leechPotion = false end
if storage.enable_expFish     == nil then storage.enable_expFish     = false end
if storage.enable_lootFish    == nil then storage.enable_lootFish    = false end
if storage.enable_buffFish    == nil then storage.enable_buffFish    = false end

local buffPotionConfig = {
    { name = "None",              id = nil   },
    { name = "Damage Reduction",  id = 44045 },
    { name = "Damage Increase",   id = 36725 },
    { name = "Critical Damage",   id = 36726 },
    { name = "Healing Increase",  id = 36727 },
}
local leechPotionConfig = {
    { name = "None",               id = nil   },
    { name = "Life Leech Chance",  id = 43502 },
    { name = "Mana Leech Chance",  id = 43501 },
}
local buffFishConfig = {
    { name = "None",              id = nil   },
    { name = "Damage Reduction",  id = 7158  },
    { name = "Damage Increase",   id = 3580  },
    { name = "Critical Damage",   id = 7159  },
    { name = "Healing Increase",  id = 13992 },
}

local label = UI.Label("Consumables")
label:setColor("#32CD32")

macro(14400, function()
    if not storage.enable_expPotion or isInPz() then return end
    if storage.EXPpotionId and findItem(storage.EXPpotionId) then usewith(storage.EXPpotionId, player) end
end)
macro(15500, function()
    if not storage.enable_lootPotion or isInPz() then return end
    if storage.LOOTpotionId and findItem(storage.LOOTpotionId) then usewith(storage.LOOTpotionId, player) end
end)
macro(16600, function()
    if not storage.enable_buffPotion or isInPz() then return end
    for _, p in ipairs(buffPotionConfig) do
        if p.name == storage.selectedPotion then
            if p.id and findItem(p.id) then use(p.id) end
            return
        end
    end
end)
macro(17700, function()
    if not storage.enable_leechPotion or isInPz() then return end
    for _, lp in ipairs(leechPotionConfig) do
        if lp.name == storage.selectedLeechPotion then
            if lp.id and findItem(lp.id) then use(lp.id) end
            return
        end
    end
end)
macro(11100, function()
    if not storage.enable_expFish or isInPz() then return end
    if storage.EXPfishId and findItem(storage.EXPfishId) then use(storage.EXPfishId) end
end)
macro(12200, function()
    if not storage.enable_lootFish or isInPz() then return end
    if storage.LOOTfishId and findItem(storage.LOOTfishId) then use(storage.LOOTfishId) end
end)
macro(13300, function()
    if not storage.enable_buffFish or isInPz() then return end
    for _, fish in ipairs(buffFishConfig) do
        if fish.name == storage.selectedFish then
            if fish.id and findItem(fish.id) then use(fish.id) end
            return
        end
    end
end)

-- 2-column checkbox row helper
local function makePairRow(leftText, leftKey, rightText, rightKey)
    local row = setupUI(string.format([[
Panel
  height: 18

  CheckBox
    id: cbLeft
    text: %s
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.left: parent.left
    width: 95

  CheckBox
    id: cbRight
    text: %s
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.left: parent.horizontalCenter
    margin-left: 4
    width: 95
]], leftText, rightText or ""))

    if row then
        if row.cbLeft and leftKey then
            row.cbLeft:setChecked(storage[leftKey] and true or false)
            row.cbLeft.onCheckChange = function(_, checked) storage[leftKey] = checked end
        end
        if row.cbRight then
            if rightKey then
                row.cbRight:setChecked(storage[rightKey] and true or false)
                row.cbRight.onCheckChange = function(_, checked) storage[rightKey] = checked end
            else
                row.cbRight:setVisible(false)
            end
        end
    end
    return row
end

-- Paired potion/fish checkboxes
makePairRow("Exp Potion",   "enable_expPotion",   "Exp Fish",  "enable_expFish")
makePairRow("Loot Potion",  "enable_lootPotion",  "Loot Fish", "enable_lootFish")
makePairRow("Buff Potion",  "enable_buffPotion",  "Buff Fish", "enable_buffFish")
makePairRow("Leech Potion", "enable_leechPotion", nil,         nil)

-- Floating config window
local configWindow = g_ui.createWidget("MainWindow", rootWidget)
configWindow:setText("Consumables Config")
configWindow:setId("immortalConsumablesConfig")
configWindow:setWidth(340)
configWindow:setHeight(560)
configWindow:hide()
configWindow.onEscape = function() configWindow:hide() end

local content = setupUI([[
Panel
  anchors.top: parent.top
  anchors.left: parent.left
  anchors.right: parent.right
  anchors.bottom: parent.bottom
  margin-top: 26
  margin-bottom: 40
  margin-left: 12
  margin-right: 12

  Label
    id: hdrPotions
    text: -- Potions --
    color: #32CD32
    text-align: center
    height: 18
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.right

  Panel
    id: rowExpPot
    height: 34
    anchors.top: hdrPotions.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 6

    Label
      text: Exp Potion:
      anchors.verticalCenter: parent.verticalCenter
      anchors.left: parent.left
      margin-left: 4

    BotItem
      id: slotExpPot
      width: 32
      height: 32
      anchors.verticalCenter: parent.verticalCenter
      anchors.right: parent.right
      margin-right: 4

  Panel
    id: rowLootPot
    height: 34
    anchors.top: rowExpPot.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 2

    Label
      text: Loot Potion:
      anchors.verticalCenter: parent.verticalCenter
      anchors.left: parent.left
      margin-left: 4

    BotItem
      id: slotLootPot
      width: 32
      height: 32
      anchors.verticalCenter: parent.verticalCenter
      anchors.right: parent.right
      margin-right: 4

  Label
    id: lblBuffPot
    text: Buff Potion:
    height: 16
    anchors.top: rowLootPot.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 8
    margin-left: 4

  ComboBox
    id: comboBuffPot
    height: 20
    anchors.top: lblBuffPot.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 2

  Label
    id: lblLeechPot
    text: Leech Potion:
    height: 16
    anchors.top: comboBuffPot.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 8
    margin-left: 4

  ComboBox
    id: comboLeechPot
    height: 20
    anchors.top: lblLeechPot.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 2

  Label
    id: hdrFishes
    text: -- Fishes --
    color: #32CD32
    text-align: center
    height: 18
    anchors.top: comboLeechPot.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 14

  Panel
    id: rowExpFish
    height: 34
    anchors.top: hdrFishes.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 6

    Label
      text: Exp Fish:
      anchors.verticalCenter: parent.verticalCenter
      anchors.left: parent.left
      margin-left: 4

    BotItem
      id: slotExpFish
      width: 32
      height: 32
      anchors.verticalCenter: parent.verticalCenter
      anchors.right: parent.right
      margin-right: 4

  Panel
    id: rowLootFish
    height: 34
    anchors.top: rowExpFish.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 2

    Label
      text: Loot Fish:
      anchors.verticalCenter: parent.verticalCenter
      anchors.left: parent.left
      margin-left: 4

    BotItem
      id: slotLootFish
      width: 32
      height: 32
      anchors.verticalCenter: parent.verticalCenter
      anchors.right: parent.right
      margin-right: 4

  Label
    id: lblBuffFish
    text: Buff Fish:
    height: 16
    anchors.top: rowLootFish.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 8
    margin-left: 4

  ComboBox
    id: comboBuffFish
    height: 20
    anchors.top: lblBuffFish.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 2
]], configWindow)

local closeBtn = setupUI([[
Button
  text: Close
  width: 80
  height: 22
  anchors.bottom: parent.bottom
  anchors.right: parent.right
  margin-bottom: 8
  margin-right: 8
]], configWindow)
closeBtn.onMouseRelease = function() configWindow:hide() end

local function findChild(id)
    return content:recursiveGetChildById(id)
end

local function bindItem(slot, storageKey)
    if not slot then return end
    slot:setItemId(storage[storageKey])
    slot.onItemChange = function(widget)
        local id = widget:getItemId()
        storage[storageKey] = (id and id > 0) and id or storage[storageKey]
        widget:setItemId(storage[storageKey])
    end
end

local function bindCombo(combo, presets, storageKey)
    if not combo then return end
    for _, item in ipairs(presets) do combo:addOption(item.name, item.name) end
    combo:setCurrentOption(storage[storageKey])
    combo.onOptionChange = function(widget) storage[storageKey] = widget:getCurrentOption().data end
end

bindItem(findChild("slotExpPot"),   "EXPpotionId")
bindItem(findChild("slotLootPot"),  "LOOTpotionId")
bindItem(findChild("slotExpFish"),  "EXPfishId")
bindItem(findChild("slotLootFish"), "LOOTfishId")

bindCombo(findChild("comboBuffPot"),  buffPotionConfig,  "selectedPotion")
bindCombo(findChild("comboLeechPot"), leechPotionConfig, "selectedLeechPotion")
bindCombo(findChild("comboBuffFish"), buffFishConfig,    "selectedFish")

UI.Separator()
local openBtn = UI.createWidget("Button")
openBtn:setText("Open Config")
openBtn:setColor("#888888")
openBtn.onMouseRelease = function()
    configWindow:show()
    configWindow:raise()
    configWindow:focus()
end