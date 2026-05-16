--[[
  < Immortal's Script >
  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  GitHub: https://github.com/Immortal7795
  Discord: immortal243535
  
  Description: Auto Healing Spell — cast heal when HP% drops below threshold
  Version: 1.0.0
]]--

local stName = "HealSpell_Settings"
local SET = storage[stName] or {}
storage[stName] = SET
for k, v in pairs({ Enabled = false, Spell = "exura vita", MinHP = 70 }) do
  if SET[k] == nil then SET[k] = v end
end

local panelVisible = false

local uiRow = setupUI([[
Panel
  height: 19

  BotSwitch
    id: title
    anchors.top: parent.top
    anchors.left: parent.left
    width: 130
    text-align: center
    !text: tr('Heal Spell')

  Button
    id: setup
    anchors.top: prev.top
    anchors.left: prev.right
    anchors.right: parent.right
    margin-left: 3
    height: 17
    text: Setup
]])

local uiPanel = setupUI([[
Panel
  height: 75

  Label
    id: lblSpell
    anchors.top: parent.top
    anchors.left: parent.left
    margin-top: 4
    margin-left: 4
    text: Spell:
    color: #f0a030

  BotTextEdit
    id: spellInput
    anchors.top: prev.bottom
    anchors.left: parent.left
    anchors.right: parent.right
    margin-top: 2
    margin-left: 4
    margin-right: 4
    height: 17

  Label
    id: lblMin
    anchors.top: prev.bottom
    anchors.left: parent.left
    margin-top: 6
    margin-left: 4
    text: HP% below (cast):
    color: #f0a030

  BotTextEdit
    id: minInput
    anchors.top: prev.bottom
    anchors.left: parent.left
    width: 60
    margin-top: 2
    margin-left: 4
    height: 17

]])
uiPanel:setVisible(false)

-- init UI values
uiPanel.spellInput:setText(SET.Spell)
uiPanel.minInput:setText(tostring(SET.MinHP))

-- callbacks
uiRow.title:setOn(SET.Enabled)
uiRow.title.onClick = function(widget)
  SET.Enabled = not widget:isOn()
  widget:setOn(SET.Enabled)
end

uiRow.setup.onClick = function()
  panelVisible = not panelVisible
  uiPanel:setVisible(panelVisible)
  uiRow.setup:setText(panelVisible and "Close" or "Setup")
end

uiPanel.spellInput.onTextChange = function(_, text)
  SET.Spell = text
end

uiPanel.minInput.onTextChange = function(_, text)
  SET.MinHP = tonumber(text) or SET.MinHP
end

-- macro
macro(250, function()
  if not storage[stName] then return end
  local S = storage[stName]
  if not S.Enabled then return end

  local hp = hppercent()
  if hp and hp < S.MinHP then
    say(S.Spell)
  end
end)


-- START CONFIG:
local panels = { -- HOW MANY PANELS FOR EACH TYPE OF HEALING DO YOU WANT?
  ['Healing Items'] = {
    ['MP'] = 1,
    ['HP'] = 1,
  },
  ['Healing Spells'] = {
    ['MP'] = 0,
    ['HP'] = 0,
  },
}
local checkInterval = 250 -- milliseconds (lowers values means higher memory consumption but faster response)
local oldVersions = false -- true: servers that doesnt allow using items with hotkeys (items must be visible)

-- END OF CONFIG, DO NOT EDIT ANYTHING BELOW, UNLESS YOU KNOW WHAT YOU ARE DOING
-- vBot scripting services: F.Almeida at Discord.

local stName = "OldHeal"
storage[stName] = storage[stName] or {}
local config = storage[stName]

local function getPercent(HPorMP)
  if HPorMP == "MP" then
    return manapercent() or math.min(100, math.floor(100 * (player:getMana() / player:getMaxMana())))
  else
    return hppercent() or player:getHealthPercent()
  end
end

for healType, entries in pairs(panels) do
  local healTypeLabel
  config[healType] = config[healType] or {}
  for HPorMP, amount in pairs(entries) do
    if amount > 0 then
      for i = 1, amount do
        -- create label for heal type
        if not healTypeLabel then
          healTypeLabel = true
          UI.Label(healType)
        end
        -- create base storages if doesnt exists
        config[healType][HPorMP] = config[healType][HPorMP] or {}
        if not config[healType][HPorMP][i] or type(config[healType][HPorMP][i]) ~= 'table' then
          config[healType][HPorMP][i] = {on=false, title=HPorMP.."%", min=51, max=90}
          if healType == 'Healing Items' then
            config[healType][HPorMP][i].item = 3160
          else
            config[healType][HPorMP][i].text = 'exura vita'
          end
        end
        local healConfig = config[healType][HPorMP][i]
        -- macros
        local healingMacro = macro(checkInterval,function()
          local current = getPercent(HPorMP)
          if healConfig.min <= current and current < healConfig.max then
            if healType == 'Healing Items' then
              -- use item
              local thing = g_things.getThingType(healConfig.item)
              local subType = g_game.getClientVersion() >= 860 and 0 or 1
              if thing and thing:isFluidContainer() then
                subType = healConfig.subType
              end
              if oldVersions then
                -- find item to use
                local find = g_game.findPlayerItem(healConfig.item, subType)
                if find then
                  g_game.useWith(find, player)
                end
              else
                g_game.useInventoryItemWith(healConfig.item, player, subType)
              end
            else
              -- use spell
              if TargetBot then
                -- sync spell with targetbot if available
                TargetBot.saySpell(healConfig.text)
              else
                say(healConfig.text)
              end
            end
          end
        end)
        healingMacro.setOn(healConfig.on)
        -- panels
        if healType == 'Healing Items' then
          UI.DualScrollItemPanel(healConfig, function(widget, newParams)
            healConfig = newParams
            healingMacro.setOn(healConfig.on and healConfig.item > 100)
          end)
        else
          UI.DualScrollPanel(healConfig, function(widget, newParams)
            healConfig = newParams
            healingMacro.setOn(healConfig.on)
          end)
        end
      end
    end
  end
end
UI.Separator()