-----------------------------------------------------------------------------
-- Auto Fishing (Normal & Bosses)
-- Initial script by AsianPotato
-- Optimized and modified by Mohamed
-- FIXED VERSION - Tiles korrekt abgefragt, useWith -> g_game.useInventoryItemWith
-----------------------------------------------------------------------------
UI.Label("Fishing Normal & Bosses")

local flaskId     = 31350
local escapeDoorId = 1648
local wormId      = 3492

local fishingTiles = {
    normal = {
        [629]  = true, [4596] = true, [4597] = true, [4598] = true,
        [4599] = true, [4600] = true, [4601] = true, [4602] = true, [4603] = true
    },
    boss = { [10592] = true }
}

if not storage.bossesWhitelist then
    storage.bossesWhitelist = {}
    storage.bossesWhitelistText = "Enter boss names (e.g., PK Lord Thor,Tristana)"
end
storage.fishingMode     = storage.fishingMode     or "normal"
storage.bossFishingRodId = storage.bossFishingRodId or 9306
storage.fishingRodId    = storage.fishingRodId    or 3483
storage.configVisible   = storage.configVisible   or false
storage.checkFlask      = storage.checkFlask      or false
storage.enableWhitelist = storage.enableWhitelist or false
storage.alertNoWorms    = storage.alertNoWorms    or false

local lastWormAlert = 0

local function splitString(pString, pPattern)
    local result   = {}
    local fpat     = "(.-)" .. pPattern
    local last_end = 1
    local s, e, cap = pString:find(fpat, 1)
    while s do
        if s ~= 1 or cap ~= "" then
            table.insert(result, cap:trim())
        end
        last_end = e + 1
        s, e, cap = pString:find(fpat, last_end)
    end
    if last_end <= #pString then
        local final = pString:sub(last_end):trim()
        if final ~= "" then table.insert(result, final) end
    end
    return result
end

-- ============================================================
-- HELPER FUNCTIONS (müssen VOR den Macros definiert sein!)
-- ============================================================

-- ============================================================================
-- KORRIGIERT: Sucht Tiles im Umkreis und benutzt g_game.useInventoryItemWith
-- ============================================================================
local function findAndFishTiles(playerPos)
    -- Prüfe alle Tiles im 7x7 Bereich um den Spieler (max. Fishing-Reichweite = 7)
    for dx = -3, 3 do
        for dy = -3, 3 do
            -- Nur Tiles innerhalb der echten Aktionsreichweite (<= 7 Felder)
            if math.abs(dx) + math.abs(dy) <= 7 then
                local tilePos = {
                    x = playerPos.x + dx,
                    y = playerPos.y + dy,
                    z = playerPos.z
                }

                local tile = g_map.getTile(tilePos)
                if tile then
                    -- Fallback-Kette: erst TopUseThing, dann TopThing, dann Ground
                    local topThing = tile:getTopUseThing()
                    if not topThing then
                        topThing = tile:getTopThing()
                    end
                    if not topThing then
                        topThing = tile:getGround()
                    end

                    if topThing then
                        local tileId = topThing:getId()
                        local dist = getDistanceBetween(playerPos, tilePos)

                        -- Fishing funktioniert nur bis Reichweite 7
                        if dist <= 7 then
                            if storage.fishingMode == "bosses" and fishingTiles.boss[tileId] then
                                -- KORRIGIERT: Standard-API statt useWith()
                                g_game.useInventoryItemWith(storage.bossFishingRodId, topThing)
                                return true
                            elseif storage.fishingMode == "normal" and fishingTiles.normal[tileId] then
                                -- KORRIGIERT: Standard-API statt useWith()
                                g_game.useInventoryItemWith(storage.fishingRodId, topThing)
                                return true
                            end
                        end
                    end
                end
            end
        end
    end
    return false
end

-- Mode toggle button (Normal / Bosses)
local modeButton = UI.createWidget("Button")
if modeButton then
    modeButton:setText(storage.fishingMode == "normal" and "Mode: Normal" or "Mode: Bosses")
    modeButton:setWidth(150)
    modeButton:setColor(storage.fishingMode == "normal" and "#00FFFF" or "#FFFF00")
    modeButton.onMouseRelease = function()
        storage.fishingMode = storage.fishingMode == "normal" and "bosses" or "normal"
        modeButton:setText(storage.fishingMode == "normal" and "Mode: Normal" or "Mode: Bosses")
        modeButton:setColor(storage.fishingMode == "normal" and "#00FFFF" or "#FFFF00")
    end
end

-- ============================================================
-- ENABLE FISHING (immer sichtbar)
-- ============================================================

macro(200, "Enable Fishing", function()
    local player = g_game.getLocalPlayer()
    if not player then return end
    local playerPos = player:getPosition()

    -- Worm Alert (alle 10 Sekunden max.)
    if storage.alertNoWorms then
        if not findItem(wormId) then
            if os.time() - lastWormAlert >= 10 then
                say("!worm")
                lastWormAlert = os.time()
            end
        end
    end

    if storage.checkFlask and not findItem(flaskId) then return end

    for _, mob in ipairs(getSpectators()) do
        if mob:isMonster() and getDistanceBetween(playerPos, mob:getPosition()) < 2 then
            if mob:getSkull() == 5 then
                if storage.enableWhitelist then
                    local isWhitelisted = false
                    for _, bossName in ipairs(storage.bossesWhitelist) do
                        if mob:getName():lower():find(bossName, 1, true) then
                            isWhitelisted = true
                            break
                        end
                    end
                    if not isWhitelisted then goto continue_flask end
                end
                g_game.useInventoryItemWith(flaskId, mob)
            end
        end
        ::continue_flask::
    end

    -- ============================================================================
    -- KORRIGIERT: Kein g_map.getTiles(posz()) mehr, direkte Umkreissuche
    -- ============================================================================
    findAndFishTiles(playerPos)
end)

-- ============================================================
-- COLLAPSIBLE CONFIG (unter Enable Fishing)
-- ============================================================

local configToggleButton = UI.createWidget("Button")
if configToggleButton then
    configToggleButton:setText("--- Config ---")
    configToggleButton:setWidth(150)
    configToggleButton:setColor("#FFA500") -- Orange
end

-- Container for all config widgets
local configWidgets = {}

local function updateConfigVisibility()
    for _, widget in ipairs(configWidgets) do
        if widget and widget.setVisible then
            widget:setVisible(storage.configVisible)
        end
    end
end

if configToggleButton then
    configToggleButton.onMouseRelease = function()
        storage.configVisible = not storage.configVisible
        updateConfigVisibility()
    end
end

-- Normal Fishing Rod
local normalRodLabel = UI.Label("Normal Fishing Rod:")
table.insert(configWidgets, normalRodLabel)

local normalRodItem = UI.createWidget("BotItem")
if normalRodItem then
    normalRodItem:setItemId(storage.fishingRodId)
    normalRodItem:setWidth(32)
    normalRodItem:setHeight(32)
    normalRodItem.onItemChange = function(widget)
        local id = widget:getItemId()
        storage.fishingRodId = (id and id > 0) and id or storage.fishingRodId
        widget:setItemId(storage.fishingRodId)
    end
    table.insert(configWidgets, normalRodItem)
end

-- Boss Fishing Rod
local bossRodLabel = UI.Label("Boss Fishing Rod:")
table.insert(configWidgets, bossRodLabel)

local bossRodItem = UI.createWidget("BotItem")
if bossRodItem then
    bossRodItem:setItemId(storage.bossFishingRodId)
    bossRodItem:setWidth(32)
    bossRodItem:setHeight(32)
    bossRodItem.onItemChange = function(widget)
        local id = widget:getItemId()
        storage.bossFishingRodId = (id and id > 0) and id or storage.bossFishingRodId
        widget:setItemId(storage.bossFishingRodId)
    end
    table.insert(configWidgets, bossRodItem)
end

-- Boss Whitelist
local whitelistLabel = UI.Label("Boss Whitelist:")
table.insert(configWidgets, whitelistLabel)

local whitelistEdit = UI.TextEdit(storage.bossesWhitelistText, function(widget, newText)
    storage.bossesWhitelistText = newText:lower()
    storage.bossesWhitelist = splitString(newText:lower(), ",")
end)
table.insert(configWidgets, whitelistEdit)

-- Check for Flask Checkbox
local flaskCheckBox = UI.createWidget("CheckBox")
if flaskCheckBox then
    flaskCheckBox:setText("Check for Flask")
    flaskCheckBox:setChecked(storage.checkFlask)
    flaskCheckBox.onCheckChange = function(widget, checked)
        storage.checkFlask = checked
    end
    table.insert(configWidgets, flaskCheckBox)
end

-- Enable Boss Whitelist Checkbox
local whitelistCheckBox = UI.createWidget("CheckBox")
if whitelistCheckBox then
    whitelistCheckBox:setText("Enable Boss Whitelist")
    whitelistCheckBox:setChecked(storage.enableWhitelist)
    whitelistCheckBox.onCheckChange = function(widget, checked)
        storage.enableWhitelist = checked
    end
    table.insert(configWidgets, whitelistCheckBox)
end

-- Alert No Worms Checkbox
local wormAlertCheckBox = UI.createWidget("CheckBox")
if wormAlertCheckBox then
    wormAlertCheckBox:setText("Alert No Worms")
    wormAlertCheckBox:setChecked(storage.alertNoWorms)
    wormAlertCheckBox.onCheckChange = function(widget, checked)
        storage.alertNoWorms = checked
    end
    table.insert(configWidgets, wormAlertCheckBox)
end

-- Apply initial visibility state
updateConfigVisibility()