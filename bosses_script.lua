-- Create the UI panel using setupUI
local widget = setupUI([[
BossLabel < Label
  opacity: 0.87
  font: verdana-11px-rounded
  focusable: false
Panel
  id: bossPanel
  height: 350
  width: 170
  anchors.left: parent.left
  anchors.top: parent.top
  margin-top: 650
  margin-left: 10
  layout:
    type: verticalBox
  focusable: false
]], modules.game_interface.getMapPanel())

local bossLabels = {}  -- Table to store references to the boss labels
local lastBossData = {}  -- Table to store the last valid boss data

-- Function to fetch live boss data from the Boss Check window
local function fetchLiveBossData()
    local bossData = {} -- Table to store boss names and their timers

    -- Find the 'hourly_bossesList' in the Boss Check window
    local bossListWidget = g_ui.getRootWidget():recursiveGetChildById('hourly_bossesList')
    if bossListWidget then
        local bosses = bossListWidget:getChildren()

        -- Iterate through each boss and extract the name and timer
        for i, boss in pairs(bosses) do
            local bossName = boss:getText() -- Get the boss name
            local bossChildren = boss:getChildren()
            local timer = nil

            -- Loop through the children to find the correct timer or status
            for _, child in pairs(bossChildren) do
                local childText = child:getText()
                if childText and (childText:find("min") or childText:find("Alive") or childText:find(":")) then
                    timer = childText -- Extract the correct child containing the timer or status
                    break
                end
            end

            -- Store the boss name and timer in the table if both exist
            if bossName and timer then
                -- Clean the timer by removing "Alive in" and splitting by colon to extract minutes
                local cleanTimer = timer:gsub("Alive in ", "")
                local minutesOnly = cleanTimer:match("(%d+):") or cleanTimer -- Get only the minutes before colon or use the whole timer if no colon

                table.insert(bossData, {name = bossName, timer = minutesOnly})
            end
        end
    end

    -- If we fetched valid boss data, return it; otherwise, return nil
    if #bossData > 0 then
        return bossData
    else
        return nil
    end
end

-- Function to update or create labels for bosses in the UI Panel
local function updateUIPanel(liveBosses)
    -- Reuse or create boss labels
    for i, boss in pairs(liveBosses) do
        local label = bossLabels[i]

        -- If a label doesn't exist yet, create it
        if not label then
            label = UI.createWidget("BossLabel", widget)
            bossLabels[i] = label  -- Store the label reference for future use
        end

        -- Separate the boss name and timer, and apply the colors individually
        local bossName = boss.name .. " "
        local timerText = ""

        if boss.timer:find("Alive") then
            timerText = "- " .. boss.timer  -- Timer is Alive
            label:setText(bossName .. timerText)
            label:setColor("green")  -- Set entire label color to green
        elseif tonumber(boss.timer) and tonumber(boss.timer) <= 1 then
            timerText = "- SOON!"  -- Timer is SOON
            label:setText(bossName .. timerText)
            label:setColor("orange")  -- Set entire label color to red
        else
            timerText = "- " .. boss.timer .. " min"  -- Timer with minutes
            label:setText(bossName .. timerText)
            label:setColor("white")  -- Set entire label color to yellow
        end
    end

    -- Remove extra labels if the number of bosses decreased
    for i = #liveBosses + 1, #bossLabels do
        bossLabels[i]:destroy()
        bossLabels[i] = nil
    end
end

-- Macro to open/close Boss Check and update the UI Panel
macro(15000, "Boss Timers", function()
    -- Toggle the Boss Check window to open and fetch data
    modules.game_bosscheck.toggle() -- Open the Boss Check window

    -- Wait for 50 ms to ensure the window is loaded
    schedule(50, function()
        -- Fetch the latest boss data
        local liveBosses = fetchLiveBossData()

        -- If valid data is fetched, update the panel and store the data
        if liveBosses then
            lastBossData = liveBosses
            updateUIPanel(liveBosses)
        else
            -- If no data is fetched, freeze the panel with the last valid data
            updateUIPanel(lastBossData)
        end

        -- Close the Boss Check window after fetching data
        modules.game_bosscheck.toggle() -- Close the Boss Check window
    end)
end)
UI.Separator()