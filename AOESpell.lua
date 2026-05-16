--[[
  < Immortal's Script >
  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  GitHub: https://github.com/Immortal7795
  Discord: immortal243535
  
  Description: Auto attack with spell/rune modes and AOE switching
  Version: 1.0.1
]]--

-- Persistent settings
storage.attackMode       = storage.attackMode       or "spell"
storage.SingleTargetText = storage.SingleTargetText or "exori vis"
storage.AOEText          = storage.AOEText          or "exevo gran mas vis"
storage.AttackRuneId     = storage.AttackRuneId     or 3155
storage.spellTypeMode    = storage.spellTypeMode    or "both" -- both, single, aoe
storage.AOEDistance      = storage.AOEDistance      or 5
storage.AOEMonsterCount  = storage.AOEMonsterCount  or 2


-- Section header
local attackLabel = UI.Label("Attack")
attackLabel:setColor("#32CD32")

-- Mode + Spell Type buttons side by side
local modeRow = setupUI([[
Panel
  height: 22

  Button
    id: modeBtn
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.right: parent.horizontalCenter
    margin-right: 2

  Button
    id: spellTypeBtn
    anchors.top: parent.top
    anchors.left: parent.horizontalCenter
    anchors.right: parent.right
    margin-left: 2
]])

local function refreshModeBtn()
    modeRow.modeBtn:setText(storage.attackMode == "spell" and "Mode: Spell" or "Mode: Rune")
    modeRow.modeBtn:setColor(storage.attackMode == "spell" and "#FFA500" or "#AA00FF")
end

local function refreshSpellTypeBtn()
    modeRow.spellTypeBtn:setText("Type: " .. storage.spellTypeMode:upper())
    modeRow.spellTypeBtn:setColor("#FFA500")
end

refreshModeBtn()
refreshSpellTypeBtn()

modeRow.modeBtn.onMouseRelease = function()
    storage.attackMode = storage.attackMode == "spell" and "rune" or "spell"
    refreshModeBtn()
end

modeRow.spellTypeBtn.onMouseRelease = function()
    if storage.spellTypeMode == "both" then
        storage.spellTypeMode = "single"
    elseif storage.spellTypeMode == "single" then
        storage.spellTypeMode = "aoe"
    else
        storage.spellTypeMode = "both"
    end
    refreshSpellTypeBtn()
end

-- Collapsible config section
local configWidgets = {}

local function addConfigWidget(w)
    if w then table.insert(configWidgets, w) end
    return w
end

local function setConfigVisible(v)
    for _, w in ipairs(configWidgets) do
        w:setVisible(v)
    end
end

local configToggle = UI.createWidget("Button")
configToggle:setText("Show Config")
configToggle:setColor("#888888")
configToggle.onMouseRelease = function()
    local nowVisible = not (configWidgets[1] and configWidgets[1]:isVisible())
    setConfigVisible(nowVisible)
    configToggle:setText(nowVisible and "Hide Config" or "Show Config")
end

-- Main attack macro
macro(500, "Auto Attack", function()
    if not g_game.isAttacking() then return end
    local target = g_game.getAttackingCreature()
    if not target then return end

    if storage.attackMode == "spell" then
        local specAmount = 0
        for _, mob in ipairs(getSpectators()) do
            if getDistanceBetween(player:getPosition(), mob:getPosition()) <= storage.AOEDistance and mob:isMonster() then
                specAmount = specAmount + 1
            end
        end

        if storage.spellTypeMode == "both" then
            if specAmount >= storage.AOEMonsterCount then
                say(storage.AOEText)
            else
                say(storage.SingleTargetText)
            end
        elseif storage.spellTypeMode == "single" then
            say(storage.SingleTargetText)
        elseif storage.spellTypeMode == "aoe" then
            say(storage.AOEText)
        end

    elseif storage.attackMode == "rune" and storage.AttackRuneId then
        usewith(storage.AttackRuneId, target)
    end
end)


-- Config widgets (hidden by default)
addConfigWidget(UI.Label("Single Target Spell:"))
addConfigWidget(addTextEdit("SingleTargetText", storage.SingleTargetText, function(_, t)
    storage.SingleTargetText = t
end))

addConfigWidget(UI.Label("Multi Target Spell:"))
addConfigWidget(addTextEdit("AOEText", storage.AOEText, function(_, t)
    storage.AOEText = t
end))

addConfigWidget(UI.Label("AOE Trigger Distance:"))
addConfigWidget(addTextEdit("AOEDistance", tostring(storage.AOEDistance), function(_, t)
    local n = tonumber(t)
    if n and n > 0 then storage.AOEDistance = math.floor(n) end
end))

addConfigWidget(UI.Label("AOE Monster Count:"))
addConfigWidget(addTextEdit("AOEMonsterCount", tostring(storage.AOEMonsterCount), function(_, t)
    local n = tonumber(t)
    if n and n > 0 then storage.AOEMonsterCount = math.floor(n) end
end))

local attackRunePanel = setupUI([[
Panel
  height: 32

  Label
    id: attackRuneLabel
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 10
    margin-left: 5
    text: Attack Rune:

  BotItem
    id: attackRuneItem
    anchors.top: parent.top
    anchors.horizontalCenter: attackRuneLabel.horizontalCenter
    margin-top: 3
    margin-left: 100
    width: 32
    height: 32
]])
if attackRunePanel then
    attackRunePanel.attackRuneItem:setItemId(storage.AttackRuneId)
    attackRunePanel.attackRuneItem.onItemChange = function(widget)
        local newItemId = widget:getItemId()
        if newItemId and newItemId > 0 then
            storage.AttackRuneId = newItemId
        else
            widget:setItemId(storage.AttackRuneId)
        end
    end
    addConfigWidget(attackRunePanel)
end

setConfigVisible(false)

UI.Separator()
local HuntingLabel = UI.Label("Hunting")
HuntingLabel:setColor("#32CD32")
UI.Separator()

local monsterList      = {}
local excludedMonsters = {"Fast Training Monk", "Death Rain", "Skeletal Horror", "Emerald Totem"}

macro(100, "Atack Closest Target", function()
  if isInPz() then return end
  if g_game.isAttacking() then return end

  monsterList = {}
  for _, mob in ipairs(getSpectators(posz())) do
    if mob:isMonster() then
      local ok, dist = pcall(getDistanceBetween, pos(), mob:getPosition())
      if ok and type(dist) == "number" then
        table.insert(monsterList, {monster=mob, distance=dist})
      end
    end
  end

  table.sort(monsterList, function(a, b) return a.distance < b.distance end)

  if monsterList[1] then
    g_game.attack(monsterList[1].monster)
  end
end)

macro(100, "Smarter Targeting", function()
  if isInPz() then return end

  local battlelist = getSpectators()
  local closest    = 10
  local lowestHpc  = 101

  for _, val in ipairs(battlelist) do
    if val:isMonster() then
      local ok, dist = pcall(getDistanceBetween, player:getPosition(), val:getPosition())
      if ok and type(dist) == "number" and dist <= closest then
        local exclude = false
        for _, name in ipairs(excludedMonsters) do
          if val:getName():lower():find(name:lower()) then exclude = true; break end
        end
        if not exclude then
          closest = dist
          if val:getHealthPercent() < lowestHpc then
            lowestHpc = val:getHealthPercent()
          end
        end
      end
    end
  end

  for _, val in ipairs(battlelist) do
    if val:isMonster() then
      local ok, dist = pcall(getDistanceBetween, player:getPosition(), val:getPosition())
      if ok and type(dist) == "number" and dist <= closest then
        local exclude = false
        for _, name in ipairs(excludedMonsters) do
          if val:getName():lower():find(name:lower()) then exclude = true; break end
        end
        if not exclude then
          if g_game.getAttackingCreature() ~= val and val:getHealthPercent() <= lowestHpc then
            g_game.attack(val)
            break
          end
        end
      end
    end
  end
end)

UI.Separator()