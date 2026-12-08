-- Remove Roofs On Hover
--
-- Point at a building and its roof is taken away, so you can see inside.
--
-- The client already has a Remove Roof system built for exactly this: the
-- upper floors of a building belong to a group, and the whole group is hidden
-- as soon as the system is told to reveal any coordinate underneath it. So the
-- plugin never has to recognise buildings. It only keeps telling the system
-- about the tile sitting under the mouse cursor, and the engine works out
-- which roof group lives there.
--
-- Hovering open ground is therefore harmless: there is no roof group above it
-- and nothing changes.
--
-- The one hard requirement is that the client's own Remove Roofs option is set
-- to "Selectively", because that is what makes the Remove Roof system do
-- anything at all. The plugin does not change that option behind the player's
-- back: it checks it and says so, in the console and in its own settings window,
-- until the option is set correctly.
--
-- The other limit is range. Only buildings within MAX_HOVER_DISTANCE tiles of
-- the player character can be opened this way, which keeps this a tool for
-- looking into the building you are standing next to rather than a way to peer
-- into buildings all across the map.

local PLUGIN_REF = "RemoveRoofOnHover"
local REGISTRATION = "hoveredTiles"

local DEFAULT_RADIUS = 1
local MAX_RADIUS = 5
local MAX_HOVER_DISTANCE = 25 -- tiles away from the player, counted as a square
local MAX_WORLD_TILE = 12799 -- CoordGrid.x / CoordGrid.z are valid from 0 to here
local TICKS_PER_UPDATE = 5   -- logic runs at 50 ticks/s, so this refreshes ~10/s

-- Settings the player reaches through the plugin's settings cog. Until that
-- window has been opened these defaults are used instead.
local settingsCheck = nil
local radiusSlider = nil
local statusText = nil

local enabledDefault = true
local radiusDefault = DEFAULT_RADIUS

-- What the client's Remove Roofs option has to be set to for the Remove Roof
-- system to do anything, looked up from the labels rather than guessed at.
local selectiveValue = nil

-- The tile handed to the Remove Roof system last time round, so that sitting
-- still does not keep poking the world.
local lastLevel = nil
local lastX = nil
local lastZ = nil
local lastRadius = nil

-- The wording that marks the one Remove Roofs mode the Remove Roof system
-- needs. The in-game option spells it "Selectively" while the label this
-- client hands back for the same value reads "Selective", so the test is on
-- the stem the two spellings share. Matching on either full word alone is
-- wrong in one direction or the other, and matching only on "selectively"
-- used to miss "Selective" entirely, which left the lookup empty and the
-- plugin convinced the option was wrong even when the player had set it
-- correctly.
local function isSelectiveLabel(label)
    if label == nil then
        return false
    end

    return string.find(string.lower(label), "selectiv", 1, true) ~= nil
end

-- Finds the numeric setting whose label is the Selectively mode, so that no
-- setting number ever has to be hardcoded here. Note that option.hasLabels is
-- deliberately not consulted: it reports false for this option on the current
-- client while GetLabel still hands back the wording, and trusting that flag
-- used to leave this lookup empty.
local function findSettingByLabel(option)
    if option == nil then
        return nil
    end

    for setting = option.min, option.max do
        if isSelectiveLabel(option:GetLabel(setting)) then
            return setting
        end
    end

    return nil
end

-- Whether the client's Remove Roofs option is currently set to whatever the
-- Remove Roof system needs. Nothing here changes the option: the player has to
-- do that themselves in the client options, and this only reports the state.
local function isOptionReady()
    local option = game.options.RemoveRoof
    if option == nil then
        -- No such option on this client, so there is nothing to check.
        return true
    end

    if selectiveValue ~= nil then
        return option.setting == selectiveValue
    end

    -- The numeric value for the Selectively mode could not be pinned down, so
    -- the wording of the current setting gets compared instead. This is what
    -- keeps a mode such as None or Never from being reported as ready.
    local label = option:GetLabel(option.setting)
    if label == nil then
        -- Nothing readable to check against, so the plugin is left alone.
        return true
    end

    return isSelectiveLabel(label)
end

-- The wording the client's Remove Roofs option currently uses, so that the
-- console line can name the mode the player has to change instead of leaving
-- them to work it out. Falls back to the raw number when the option has no
-- text label to show.
local function currentRoofMode()
    local option = game.options.RemoveRoof
    if option == nil then
        return "unknown"
    end

    local label = option:GetLabel(option.setting)
    if label == nil or label == "" then
        return tostring(option.setting)
    end

    return label
end

-- A one-off console line for when the option is wrong, so that the reason the
-- plugin is doing nothing is discoverable without opening the settings window.
local function reportOptionOnce()
    if isOptionReady() then
        return
    end

    log(formatStr("{}: the Remove Roofs option is not set to Selectively (currently {}), so no roofs can be removed yet",
        PLUGIN_REF, currentRoofMode()))
end

-- How far the hovered tile may be from the player character. Compared as the
-- larger of the two tile differences, which is the usual way to measure
-- distance in a world where you walk in straight lines along tiles.
local function isNearPlayer(coord)
    if not Player.IsAvailable() then
        return false
    end

    local self = Player.GetEntity()
    if self == nil or not self.isValid then
        return false
    end

    local here = self.coordGrid
    if here == nil then
        return false
    end

    local distanceX = math.abs(coord.x - here.x)
    local distanceZ = math.abs(coord.z - here.z)
    return math.max(distanceX, distanceZ) <= MAX_HOVER_DISTANCE
end

-- Hands the tile under the cursor, plus a small buffer, to the Remove Roof
-- system. The buffer matters because a roof group can need more than one
-- coordinate before it decides to hide itself.
local function revealTile(coord, radius)
    local min = CoordGrid.new(coord)
    local max = CoordGrid.new(coord)

    min.x = math.max(0, min.x - radius)
    min.z = math.max(0, min.z - radius)
    max.x = math.min(MAX_WORLD_TILE, max.x + radius)
    max.z = math.min(MAX_WORLD_TILE, max.z + radius)

    World.RemoveRoof.Add(REGISTRATION, min, max)
end

local function stopRevealingTiles()
    World.RemoveRoof.Remove(REGISTRATION)
    lastLevel = nil
    lastX = nil
    lastZ = nil
    lastRadius = nil
end

local function writeStatus(message)
    if statusText == nil then
        return
    end
    statusText.content = message
end

local function isHoverEnabled()
    if settingsCheck == nil then
        return enabledDefault
    end

    local ticked = settingsCheck.value
    if ticked == nil then
        return enabledDefault
    end
    return ticked
end

local function currentRadius()
    if radiusSlider == nil then
        return radiusDefault
    end

    local radius = radiusSlider.value
    if radius == nil then
        return radiusDefault
    end

    if radius < 0 then
        radius = 0
    end
    if radius > MAX_RADIUS then
        radius = MAX_RADIUS
    end
    return radius
end

-- Runs a few times a second: work out the tile under the cursor and hand it
-- over, or take the previous registration away when there is nothing to do.
local function applyHoverToWorld()
    if not isHoverEnabled() then
        stopRevealingTiles()
        writeStatus("Turned off: no roofs are removed")
        return
    end

    if not Mouse.IsAvailable() then
        writeStatus("This client has no mouse cursor to hover with")
        return
    end

    local position = Mouse.GetPosition()
    if position == nil then
        stopRevealingTiles()
        writeStatus("Cursor is outside the game window")
        return
    end

    local coord = ScreenConvert.ScreenToCoordGrid(position)
    if coord == nil then
        stopRevealingTiles()
        writeStatus("Nothing of the world is under the cursor")
        return
    end

    if not isOptionReady() then
        stopRevealingTiles()
        writeStatus("Set the Remove Roofs client option to Selectively to see this work")
        return
    end

    if not isNearPlayer(coord) then
        stopRevealingTiles()
        writeStatus("Too far away: walk closer to the building")
        return
    end

    local radius = currentRadius()
    if coord.level == lastLevel and coord.x == lastX and coord.z == lastZ and radius == lastRadius then
        writeStatus(formatStr("Roofs removed around tile {},{} on level {}", coord.x, coord.z, coord.level))
        return
    end

    revealTile(coord, radius)
    lastLevel = coord.level
    lastX = coord.x
    lastZ = coord.z
    lastRadius = radius
    writeStatus(formatStr("Roofs removed around tile {},{} on level {}", coord.x, coord.z, coord.level))
end

-- Builds the settings window the moment the client offers us an empty layer to
-- fill. Values already saved on this device are used as the starting point: the
-- persistent store is shared by every character played from the same device, so
-- this is not a per-character choice.
local function buildSettingsContent(rootLayer)
    if rootLayer == nil then
        return
    end

    local savedEnabled = PersistentDB:GetBool("enabled")
    if savedEnabled == nil then
        savedEnabled = enabledDefault
    end

    local savedRadius = PersistentDB:GetInt("radius")
    if savedRadius == nil then
        savedRadius = radiusDefault
    end
    if savedRadius < 0 then
        savedRadius = 0
    end
    if savedRadius > MAX_RADIUS then
        savedRadius = MAX_RADIUS
    end

    local box = ui.GroupBox.new(rootLayer)
    if box == nil then
        return
    end
    box.stylesheetID = id.StyleSheet.DEFAULT
    -- The client's settings window already carries its own title bar, so the
    -- groupbox header is switched off here. Left alone it draws a stray tab
    -- along the top edge of the window, which is only useful when the groupbox
    -- is standing on its own.
    box:SetHeaderLayout(0, 0, 0, 0, ui.GroupBoxHeaderAlignMode.CENTRE)
    box:SetSize(0, 0, 1.0, 1.0)
    box:SetPos(0, 0)

    -- There is no title line here: the client heads this window with the
    -- plugin's own name already, so repeating it would only crowd out the top
    -- of the panel.

    settingsCheck = ui.Check.new(box)
    if settingsCheck ~= nil then
        settingsCheck.stylesheetID = id.StyleSheet.CHECKBOX_DEFAULT
        settingsCheck:SetSize(0, 0, 1.0, 0.14)
        settingsCheck:SetPos(0, 0, 0, 0.06)
        settingsCheck.label = "Remove roofs while hovering"
        settingsCheck.alignment = ui.CheckAlignMode.INLINE
        settingsCheck.value = savedEnabled
    end

    local radiusLabel = ui.Text.new(box)
    if radiusLabel ~= nil then
        radiusLabel:SetSize(0, 0, 1.0, 0.10)
        radiusLabel:SetPos(0, 0, 0, 0.26)
        radiusLabel.content = "Extra tiles around the cursor"
        radiusLabel.font = id.Font.MUSEO_SANS_15PT_REGULAR
    end

    radiusSlider = ui.Slider.new(box)
    if radiusSlider ~= nil then
        radiusSlider.stylesheetID = id.StyleSheet.SLIDER_DEFAULT
        radiusSlider:SetSize(0, 0, 1.0, 0.14)
        radiusSlider:SetPos(0, 0, 0, 0.42)
        radiusSlider:Setup(0, MAX_RADIUS, savedRadius, 1, 1)
    end

    -- The status line is the only place the plugin reports the client option
    -- being wrong, so it has to say so plainly rather than only naming the
    -- tile it is working on.
    statusText = ui.Text.new(box)
    if statusText ~= nil then
        statusText:SetSize(0, 0, 1.0, 0.12)
        statusText:SetPos(0, 0, 0, 0.62)
        statusText.content = "Waiting for the cursor to move..."
        statusText.font = id.Font.MUSEO_SANS_15PT_REGULAR
    end

    -- The range limit is worth stating here too, so that a player who finds
    -- the cursor doing nothing over a distant building knows to walk closer.
    local rangeHint = ui.Text.new(box)
    if rangeHint ~= nil then
        rangeHint:SetSize(0, 0, 1.0, 0.12)
        rangeHint:SetPos(0, 0, 0, 0.80)
        rangeHint.content = "Only works within " .. MAX_HOVER_DISTANCE .. " tiles of you"
        rangeHint.font = id.Font.MUSEO_SANS_15PT_REGULAR
    end
end

local function onSettingsLayerReady(settingsLayerReadyEvent)
    -- The layer is emptied before this event, so everything from a previous
    -- opening is gone and these references are replaced with fresh ones.
    settingsCheck = nil
    radiusSlider = nil
    statusText = nil
    buildSettingsContent(settingsLayerReadyEvent.component)
end

-- Logic ticks are far more frequent than a cursor needs, so only every fifth
-- tick bothers the world.
local function onLogicTick(logicEvent)
    if logicEvent.logicTick % TICKS_PER_UPDATE ~= 0 then
        return
    end
    applyHoverToWorld()
end

selectiveValue = findSettingByLabel(game.options.RemoveRoof)
reportOptionOnce()

Event.SettingsLayerReady.Subscribe(PLUGIN_REF .. "Settings", onSettingsLayerReady)
Event.Logic.Subscribe(PLUGIN_REF, onLogicTick)

-- Keeping the current choices for next time. This has to be a global function:
-- the client calls it whenever the plugin is disabled or the client closes.
-- Nothing else needs undoing here: the plugin never changes any client option,
-- and registered Remove Roof coordinates belong to the plugin and are dropped
-- by the client on unload.
function PluginShutdown()
    if settingsCheck ~= nil then
        PersistentDB:SetBool("enabled", settingsCheck.value)
    end
    if radiusSlider ~= nil then
        PersistentDB:SetInt("radius", radiusSlider.value)
    end
end
