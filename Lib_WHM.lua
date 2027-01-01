--  ----------------------------------------------------------------------------------------------------
--  Custom Spell Mappings
--  ----------------------------------------------------------------------------------------------------
local spell_maps_barailments = S{
    'Barsleep',   'Barblind',   'Barvirus', 'Baramnesia', 'Barpetrify', 'Barpoison',   'Barsilence',   'Barparalyze',
    'Barsleepra', 'Barblindra', 'Barvira',  'Baramnesra', 'Barpetra',   'Barpoisonra', 'Barsilencera', 'Barparalyzra',
}

local spell_maps_no_skill_spells = S{
    'Haste', 'Sneak', 'Invisible', 'Deodorize',
    'Aurorastorm', 'Voidstorm', 'Firestorm', 'Sandstorm',
    'Rainstorm', 'Windstorm', 'Hailstorm', 'Thunderstorm',
}

local degrade_array = {
    ['Regen']  = {'Regen', 'Regen II', 'Regen III', 'Regen IV'},
    ['Cure']   = {'Cure', 'Cure II', 'Cure III', 'Cure IV', 'Cure V', 'Cure VI'},
    ['Curaga'] = {'Curaga', 'Curaga II', 'Curaga III', 'Curaga IV', 'Curaga V'},
    ['Cura']   = {'Cura', 'Cura II', 'Cura III'},
}

--  Order: Cure, Cure II, Cure III, Cure IV, Cure V, Cure VI
cure_recast_ids = S{ 1, 2, 3, 4, 5, 6 }
--  Order: Curaga, Curaga II, Curaga III, Curaga IV, Curaga V
curaga_recast_ids = S{ 7, 8, 9, 10, 11 }

--  ----------------------------------------------------------------------------------------------------
--  Shared lists
--  Copied from common_lists.lua so this lib has no external dependencies.
--  ----------------------------------------------------------------------------------------------------
--  Used for ToAU ring in assault or salvage areas
local zones_toau_ring = S{
    "Leujaoam Sanctum",             --  Assault
    "Mamool Ja Training Grounds",   --  Assault
    "Lebros Cavern",                --  Assault
    "Periqia",                      --  Assault
    "Ilrusi Atoll",                 --  Assault
    "Nyzul Isle",                   --  Assault
    "Bhaflau Remnants",             --  Salvage
    "Arrapago Remnants",            --  Salvage
    "Silver Sea Remnants",          --  Salvage
    "Zhayolm Remnants",             --  Salvage
}

--  Used for SoA body movement speed
local zones_adoulin_body = S{
    "Western Adoulin",
    "Eastern Adoulin",
    "Mog Garden",
}

--  Spell maps (from Mote-Mappings) that count as cures
local spells_cure = S{
    'Cure', 'Curaga', 'Cura'
}

local all_gear_slots = {
    "main", "sub",   "range",     "ammo",
    "head", "neck",  "left_ear",  "right_ear",
    "body", "hands", "left_ring", "right_ring",
    "back", "waist", "legs",      "feet",
}
--  Note: GearSwap's enable()/disable() accept either several slot names or one table of slot names

--  Text Colours
local DISABLED = '(255, 200, 0)'  --  Dirty Yellow
local ENABLED  = '(  0,255,128)'  --  Green

--  Tracks whether Win + C (Cycle Cursna Mode) is currently bound. See sync_cursna_keybind()
local cursna_bind_active = false

--  ----------------------------------------------------------------------------------------------------
--  Forward declarations for the local helper functions defined at the bottom of this file.
--  A local is only visible to code written below it, so the names are declared here and the
--  functions are filled in under "Local helper functions" at the end of the file.
--  ----------------------------------------------------------------------------------------------------
local capitaliseLeadingLetter, check_spell_weather_day_match
local remove_silence, check_debuff_silenced, check_weakened_sublimation
local cast_highest_available_raise, cast_highest_available_reraise
local apply_text_colour, get_item_name, cursna_sets_have_both_clubs, sync_cursna_keybind

--  ----------------------------------------------------------------------------------------------------
-- Initialization function for this job file.
--  ----------------------------------------------------------------------------------------------------
function get_sets()
    mote_include_version = 2

    -- Load and initialize the include file.
    include('Mote-Include.lua')
end

--  ----------------------------------------------------------------------------------------------------
-- Setup vars that are user-independent.  state.Buff vars initialized here will automatically be tracked
--  ----------------------------------------------------------------------------------------------------
function job_setup()
    --  Make sure all equipment can be changed/updated
    enable(all_gear_slots)
end

--  ----------------------------------------------------------------------------------------------------
--  User and job setup
--  ----------------------------------------------------------------------------------------------------
function user_setup()
    --  Pocket Mode: If this character is mainly used as a pocket holder, set this to true
    --               by using characterPocketMode = true in your Player_WHM.lua
    pocketMode = false
    if characterPocketMode ~= nil then
        pocketMode = characterPocketMode
    end

    --  Check if user has Lorg Mor (ideally stage 2 so it will take hp and wake you)
    --  If you only have the stage 1 version, update it here and in your gear sets
    AllowAutoAwake = true
    if AllowAutoAwakeOverride ~= nil then
        AllowAutoAwake = AllowAutoAwakeOverride
    end

    ShowCancelRefresh = true
    if ShowCancelRefreshOverride ~= nil then
        ShowCancelRefresh = ShowCancelRefreshOverride
    end

    ShowMeleeLock = true
    if ShowMeleeLockOverride ~= nil then
        ShowMeleeLock = ShowMeleeLockOverride
    end

    --  AllowAutoAwake overrides this. You might have a stage 3, 4 or 5 Lorg Mor
    LorgMor = false
    if (player.inventory['Prime Club'] or player.wardrobe['Prime Club'] or
        player.inventory['Lorg Mor'] or player.wardrobe['Lorg Mor']) and AllowAutoAwake then
        LorgMor = true
    end

    --  Special states to track for White Mage
    --  Mote re-runs user_setup() on subjob change, so only create states that don't exist yet.
    --  Otherwise the user's current selections (and Melee Lock) would be reset on every subjob change.
    state.AutoCancelRefresh = state.AutoCancelRefresh or M(false, "Auto-Cancel Refresh")
    state.MeleeLock         = state.MeleeLock         or M(false, "Melee Lock")

    --  Default states for automatic gear selection, needs to be defined for Mote-Include to run autonomously
    -- state.IdleMode:options('Refresh', 'Hybrid', 'MagicEvasion')
    state.CursnaMode     = state.CursnaMode     or M{['description'] = 'Cursna Mode', 'Potency', 'AoE'}
    state.SortieWeakness = state.SortieWeakness or M{['description'] = 'Elemental Weakness', 'Stone', 'Water', 'Fire', 'Aero', 'Blizzard', 'Thunder'}
    state.ScreenRes      = state.ScreenRes      or M{['description'] = 'UI Screen Resolution', '2460', '1820', 'off'}
    if pocketMode then
        state.ScreenRes:set('off')
    end

    --  Auto-Cancel Refresh defaults to on when Subjob is SCH, off otherwise
    state.AutoCancelRefresh:set(player.sub_job == 'SCH')

    --  Which macro book to default to when changing jobs
    select_default_macro_book()

    --  Keybinds (! = ALT / @ = WIN / ^ = CTRL)
    sync_cursna_keybind()                                       --  Windows Key + C: Cycle Cursna Modes (only if both clubs are in the Cursna sets)
    send_command('bind @x gs c cycle IdleMode')                 --  Windows Key + X: Cycle Idle Modes
    send_command('bind @z gs c cycle ScreenRes')                --  Windows Key + Z: Cycle ScreenRes Modes - Where to show the UI, or turn it off

    send_command('bind @` gs c toggle AutoCancelRefresh')       --  Windows Key + `: Toggle Auto-Cancel Refresh

    send_command('bind @1 gs c raise')                          --  Windows Key + 1: Cast highest available raise
    send_command('bind @2 gs c reraise')                        --  Windows Key + 2: Cast highest available reraise

    send_command('bind @m input /map')                          --  Windows Key + M: Show map, because I'm lazy af
    send_command('bind ^c input /ja "Divine Caress" <me>')      --  Ctrl + C: Divine Caress
    -- send_command('bind @b input /ja "Benediction" <me>')        --  Windows Key + B: For those "oh shit, benediction!" moments
    send_command('bind @b gs c benediction')                    --  Windows Key + B: For those "oh shit, benediction!" moments


    --  Conditional Commands
    if ShowMeleeLock then
        send_command('bind ^` gs c toggle MeleeLock')               --  Ctrl + `: Toggle MeleeLock
    end

    --  UI Box-Related
    ui_box_positions = {
        --  FFXI Resolution: 2460 x 1300
        --  Location fits between chat boxes and EquipViewer, giving enough space for PartyBuffs
        ['2460'] = {
            x = 1725,
            y = 1070
        },
        --  FFXI Resolution: 1820 x 920 (Big laptop, Small Desktop)
        --  Location lines up with the right hand side of the text boxes
        ['1820'] = {
            x = 1030,
            y = 585
        },
    }

    ui_box_font_sizes = {
        ['2460'] = 10,
        ['1820'] = 10,
    }

    --  Make sure the box transparency doesn't get darker on Subjob change
    if gearswap_ui_box then
        gearswap_ui_box:hide()
    end
    gearswap_ui_box = texts.new(get_ui_config())
    if state.ScreenRes.current ~= 'off' then
        display_ui()
    end
end

function user_unload()
    send_command('unbind @c')
    cursna_bind_active = false
    send_command('unbind @x')

    send_command('unbind @`')

    send_command('unbind @1')
    send_command('unbind @2')
    send_command('unbind @z')

    send_command('unbind @m')
    send_command('unbind ^c')
    send_command('unbind @b')

    gearswap_ui_box:hide()

    send_command('unbind ^`')

    melee_equip_unlock()
    enable('waist')
end

--  ----------------------------------------------------------------------------------------------------
--                      Textbox functions & config
--  ----------------------------------------------------------------------------------------------------
--  Used to Display/Refresh UI
function display_ui()
    gearswap_ui_box:text(get_ui_text())
    gearswap_ui_box:show()
end

function reset_ui()
    sync_cursna_keybind()

    gearswap_ui_box:hide()
    if state.ScreenRes.current ~= 'off' then
        gearswap_ui_box = texts.new(get_ui_config())
        display_ui()
    end
end

function get_ui_text()
    output = ''

    output = output .. '           ' .. player.name ..': WHITE MAGE\n\n'
    --  Mode states
    output = output .. '(Win + X) | Idle Mode      | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.IdleMode.current) .. '\\cr\n'
    if cursna_sets_have_both_clubs() then
        output = output .. '(Win + C) | Cursna Mode    | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.CursnaMode.current) .. '\\cr\n'
    end

    if ShowCancelRefresh then
        -- output = output .. '(Win + `) | Cancel Refresh | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.AutoCancelRefresh.current) .. '\\cr\n'
        output = output .. '(Win + `) | ' .. apply_text_colour('Cancel Refresh', state.AutoCancelRefresh.current) .. '\n'
    end

    if ShowMeleeLock then
        -- output = output .. '(Ctr + `) | Melee Lock     | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.MeleeLock.current) .. '\\cr\n'
        output = output .. '(Ctr + `) | ' .. apply_text_colour('Melee Lock', state.MeleeLock.current) .. '\n'
    end

    -- output = output .. '           | Ele Weakness   | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.SortieWeakness.current) .. '\\cr\n\n'

    output = output .. '\n'

    --  Shortcut information
    output = output .. 'Shortcuts                                 \n'  --  Stupid long to keep the box from changing size
    output = output .. '(Ctr + C) | Divine Caress\n'
    output = output .. '(Win + B) | Benediction\n'
    output = output .. '(Win + 1) | Arise/Raise Target\n'
    output = output .. '(Win + 2) | Reraise'
    --  Debug information here?

    return output
end

function get_ui_config()
    return {
        pos = ui_box_positions[state.ScreenRes.current],
        -- pos = {x = 0, y = 0},    --  If you prefer to have just one set location
        padding = 8,
        text = {
            font = 'Lucida Console',    --  Mono-spaced font looks much nicer
            size = ui_box_font_sizes[state.ScreenRes.current],
            -- size = 10,   --  If you prefer to have just one set font
            stroke = {
                width = 2,
                alpha = 255
            },
            Fonts = {
                'Lucida Console',
                -- 'sans-serif'
            },
        },
        bg = {
            --  75-100 Gives a nice transparency level for the background. Higher is darker
            --  75 is similar transparency to the default for EquipViewer
            alpha = 75
        },
        flags = {}
    }
end

--  ----------------------------------------------------------------------------------------------------
--  Check before changing any equipment
--  ----------------------------------------------------------------------------------------------------
function job_handle_equipping_gear(playerStatus, eventArgs)
    reset_ui()
end

--  ----------------------------------------------------------------------------------------------------
--  PRECAST
--  ----------------------------------------------------------------------------------------------------
function job_precast(spell, action, spellMap, eventArgs)
    local precastSet

    if (LorgMor) then
        if buffactive['sleep'] then
            wake_me_up()
        elseif not state.MeleeLock.value then
            --  Only release main/sub if the user hasn't locked them
            melee_equip_unlock()
        end
    end

    -- check_special_ring_equipped()
    check_debuff_silenced(spell, eventArgs)
    check_weakened_sublimation(spell, eventArgs)

    refine_spell(spell, spellMap, eventArgs)

    if spell.name == "Addendum: White" then
        --  No need to waste a strategem on this
        cancel_spell()
    elseif spell.type == "Trust" then
        equip(sets.Trust)
    elseif spell.name == 'Cursna' then
        equip(sets.precast['Healing Magic'])
    elseif buffactive["Refresh"] and spell.name:contains("Sublimation") and not buffactive["Weakened"] then
        windower.ffxi.cancel_buff(43)
    elseif spell.name == "Stoneskin" and buffactive["Stoneskin"] then
        windower.ffxi.cancel_buff(37)
    end
end

--  ----------------------------------------------------------------------------------------------------
--  MIDCAST
--  ----------------------------------------------------------------------------------------------------
function job_post_midcast(spell, action, spellMap, eventArgs)
    -- windower.add_to_chat(100, spellMap)
    local equipSet = {}

    if spell_maps_no_skill_spells:contains(spell.name) then
        equipSet = sets.midcast['Duration']
    elseif spell_maps_barailments:contains(spell.name) then
        equipSet = sets.midcast['BarAilment']
    elseif spell.action_type == 'Magic' then
        local spell_element_match = check_spell_weather_day_match(spell)

        if (spell.skill == 'Enfeebling Magic' or spell.skill == 'Divine Magic') then
            if sets.midcast[spell.name] then
                equipSet = sets.midcast[spell.name]
            elseif spellMap and sets.midcast[spellMap] then     --  Banish II/III, Holy II, Dia II
                equipSet = sets.midcast[spellMap]
            elseif spell.skill == 'Enfeebling Magic' then
                equipSet = sets.midcast['Enfeebling Magic']
            elseif spell.skill == 'Divine Magic' then
                equipSet = sets.midcast['Divine Magic']
            end

            if spell_element_match then
                equipSet = set_combine(equipSet, sets.midcast.WeatherBoost)
            end

        elseif (spell.skill == 'Healing Magic' and not spells_cure:contains(spellMap)) then
            equipSet = sets.midcast.NASpell

            --  If Divine Caress is active
            if buffactive["Divine Caress"] then
                equipSet = set_combine(equipSet, sets.midcast.Caress)
            end

            --  Cursna removal gear is most important, so the Cursna set replaces the NA/Caress set
            --  (Cursna sets are built from NASpell in the player files)
            if spell.name == 'Cursna' then
                if player.sub_job == 'NIN' and sets.midcast.CursnaNIN then
                    equipSet = sets.midcast.CursnaNIN
                else
                    --  Equip Cursna set based on state.CursnaMode
                    equipSet = sets.midcast.Cursna[state.CursnaMode.current]
                end

                --  Keep the Divine Caress back piece; hands stay on Cursna gloves
                if buffactive["Divine Caress"] and sets.midcast.Caress and sets.midcast.Caress.back then
                    equipSet = set_combine(equipSet, { back = sets.midcast.Caress.back })
                end
            end
        elseif spell.name == "Erase" then
            equipSet = sets.midcast['Erase']
        elseif spells_cure:contains(spellMap) then
            if spell_element_match then
                equipSet = sets.midcast.CureBonus
            else
                equipSet = sets.midcast.Cure
            end

            --  Optional sets from the player file. Afflatus Solace gives Stoneskin for Cure only, not Curaga or Cura
            if spellMap == 'Cure' and buffactive['Afflatus Solace'] and sets.midcast.CureSolace then
                equipSet = set_combine(equipSet, sets.midcast.CureSolace)
            end
            if state.MeleeLock.value and sets.midcast.CureLocked then
                equipSet = set_combine(equipSet, sets.midcast.CureLocked)
            end
        end
    elseif spell.type == "Trust" then
        equipSet = sets.Trust
    end

    equip(equipSet)

    --  Gear that improves spells you receive, for a spell on yourself (optional: sets.Received[spellMap])
    --  Skip it for Cure when the day/weather matches, because the Obi in CureBonus uses the same slot
    if spell.target.type == 'SELF' and spellMap and sets.Received and sets.Received[spellMap] then
        if spellMap ~= 'Cure' or not check_spell_weather_day_match(spell) then
            equip(sets.Received[spellMap])
        end
    end

    eventArgs.handled = true
    return
end

--  ----------------------------------------------------------------------------------------------------
--  AFTERCAST
--  ----------------------------------------------------------------------------------------------------
function job_aftercast(spell, action, spellMap, eventArgs)
end

--  Mote equips the normal idle or engaged set first. Then this adds the movement gear.
--  The Sneak/Invisible buff is not always active yet at aftercast, so do not rely on buffactive here.
function job_post_aftercast(spell, action, spellMap, eventArgs)
    if (spell.english == "Sneak" or spell.english == "Invisible") and not spell.interrupted then
        equip(sets.movement)
    end
end

--  ----------------------------------------------------------------------------------------------------
--  IDLE
--  ----------------------------------------------------------------------------------------------------
-- function customize_idle_set(idleSet)
function customize_idle_set()
    local idleSet = sets.idle[state.IdleMode.current]

    if (LorgMor and buffactive["Sleep"]) then
        wake_me_up()
    end

    if player.mpp <= 75 then
        idleSet = set_combine(idleSet, sets.latentRefresh75)
    end

    if player.mpp < 50 then
        idleSet = set_combine(idleSet, sets.latentRefresh50)
    end

    --  If in an assault or salvage zone, equip refresh ring
    if zones_toau_ring:contains(world.area) then
        idleSet = set_combine(idleSet, sets.ToAURing)
    end

    --  If in town
    if areas.Cities:contains(world.area) and sets.town then
        idleSet = set_combine(idleSet, sets.town)
    end

    --  If in an Adoulin zone, equip body piece if available
    if zones_adoulin_body:contains(world.area) and sets.Adoulin then
        idleSet = set_combine(idleSet, sets.Adoulin)
    end

    --  Check if sublimation is active
    if buffactive["Sublimation: Activated"] then
        idleSet = set_combine(idleSet, sets.sublimation)
    end

    if buffactive["Sneak"] or buffactive["Invisible"] then
        idleSet = set_combine(idleSet, sets.movement)
    end

    return idleSet
end

function job_state_change(stateField, newValue, oldValue)
    if stateField == 'Melee Lock' then
        if newValue then
            melee_equip_lock()
        else
            melee_equip_unlock()
        end
    end
end

--  ----------------------------------------------------------------------------------------------------
--  STATUS CHANGE
--  ----------------------------------------------------------------------------------------------------
function job_status_change(newStatus, oldStatus)
    -- if not state.MeleeLock.value then
    --     if newStatus == "Engaged" and oldStatus ~= "Engaged" then
    --         melee_equip_lock()
    --     elseif newStatus == "Idle" and oldStatus == "Engaged"then
    --         melee_equip_unlock()
    --     end
    -- end
end

--  ----------------------------------------------------------------------------------------------------
--  JOB BUFF CHANGE
--  ----------------------------------------------------------------------------------------------------
--  Job specific ability changes, mostly here to handle Sublimation
function job_buff_change(buff, gain, eventArgs)
    if buff == "Sublimation: Activated" then
        if gain then
            equip(sets.sublimation)
        else
            equip(customize_idle_set())
        end
    elseif buff == "sleep" and LorgMor then  --  The string 'sleep' needs to be completely in lower case
        if gain then
            wake_me_up()
        else
            if not state.MeleeLock.value then
                melee_equip_unlock()
            end
            equip(customize_idle_set())
        end
    elseif (buff == "Sneak" or buff == "Invisible") then
        if gain then
            equip(sets.movement)
        else
            equip(customize_idle_set())
        end
    elseif buff:lower() == 'doom' and sets.buff.Doom then
        --  Lock the waist until Doom is removed
        if gain then
            equip(sets.buff.Doom)
            disable('waist')
        else
            enable('waist')
            handle_equipping_gear(player.status)
        end
    elseif buff == 'silence' and gain then
        remove_silence()
    elseif buff == 'Refresh' and gain and player.sub_job == 'SCH' then
        --  Salty whm/sch does not want your Refresh
        if state.AutoCancelRefresh.current == 'on' and not buffactive['Weakness'] then
            windower.ffxi.cancel_buff(43)
        end
    end
end

--  ----------------------------------------------------------------------------------------------------
--  JOB SELF COMMAND / CUSTOM COMMANDS
--  ----------------------------------------------------------------------------------------------------
function job_self_command(cmdParams, eventArgs)
    local action_command = cmdParams[1]:lower()

    --  Make Reraise easy to handle
    if (cmdParams[1]:lower() == 'reraise') then
        cast_highest_available_reraise()

    --  Make Raise easy to handle
    elseif cmdParams[1]:lower() == 'raise' then
        cast_highest_available_raise()

    --  Wake if slept
    elseif cmdParams[1]:lower() == 'slept' then
        --  Cancel Stoneskin if active
        if buffactive["Stoneskin"] then
            windower.ffxi.cancel_buff(37)   --  Cancels stoneskin
        end
        --  Equip Prime club to wake
        equip(sets.slept)
    elseif action_command == 'benediction' then
        send_command('@input /p Oh shit!')
        send_command('@input /ja "Benediction" <me>')
    end
end

--  ----------------------------------------------------------------------------------------------------
--  SUBJOB CHANGE
--  ----------------------------------------------------------------------------------------------------
function job_sub_job_change(newSubjob, oldSubjob)
    if repopulate_gear_sets then
        --  repopulate_gear_sets() calls :options(), which resets modes to their default.
        --  Remember the current selections and restore them afterwards if they still exist.
        local previousIdle   = state.IdleMode.current
        local previousCursna = state.CursnaMode.current

        repopulate_gear_sets()

        if state.IdleMode:contains(previousIdle) then
            state.IdleMode:set(previousIdle)
        end
        if state.CursnaMode:contains(previousCursna) then
            state.CursnaMode:set(previousCursna)
        end
    end
end

--  ----------------------------------------------------------------------------------------------------
--                      User defined functions
--  ----------------------------------------------------------------------------------------------------
--  Lock weapon and sub slots
function melee_equip_lock()
    disable('main', 'sub')
end

--  Unlock weapon and sub slots
function melee_equip_unlock()
    enable('main', 'sub')
end

function wake_me_up()
    --  Wake me up inside!
    equip(sets.slept)
    melee_equip_lock()
    if buffactive["Stoneskin"] then
        windower.ffxi.cancel_buff(37)  --  Cancels stoneskin
    end
end

function refine_spell(spell, spellMap, eventArgs)
    local newSpell = spell.english
    local spell_recasts = windower.ffxi.get_spell_recasts()

    if spell.recast_id == 5 and spell_recasts[5] > 0 and spell_recasts[6] == 0 then
        --  If the spell is Cure V and it is on cooldown, and Cure VI has no cooldown, go to Cure VI
        newSpell = degrade_array[spellMap][6]
        send_command('@input /ma ' .. newSpell .. ' ' .. tostring(spell.target.raw))
        eventArgs.cancel = true
    elseif degrade_array[spellMap] and spell_recasts[spell.recast_id] > 0 then
        --  Otherwise follow normal rules
        spell_index = table.find(degrade_array[spellMap], spell.name)
        if spell_index > 1 then
            newSpell = degrade_array[spellMap][spell_index - 1]
            send_command('@input /ma ' .. newSpell .. ' ' .. tostring(spell.target.raw))
            eventArgs.cancel = true
        end
    end
end

--  ----------------------------------------------------------------------------------------------------
--                      Misc functions
--  ----------------------------------------------------------------------------------------------------
--  Unlocks rings when zoning. The idea is that my lua locks specific rings when they are equipped
-- windower.register_event(
--     'zone change',
--     function()
--         equip(customize_idle_set())
--     end
-- )

--  Helper function for sets.*Mode where a set might have many types
--  e.g. Idle, Engaged, Cure, Elemental Magic
function get_set_modes(set)
    local modes = {}

    for name, value in pairs(set) do
        if type(value) == 'table' then
            table.insert(modes, {
                name = name,
                order = value.order or 999
            })
        end
    end

    table.sort(modes, function(a, b)
        return a.order < b.order
    end)

    local result = {}

    for _, mode in ipairs(modes) do
        table.insert(result, mode.name)
    end

    return result
end

function set_state_default_value(name_state, name_value)
    if (state[name_state]) then
        state[name_state]:set(name_value)
    else
        print('Unknow State: "' .. name_state .. '" or Value: "' .. name_value .. '"')
    end
end

function set_modes_idle(idleSet)
    state.IdleMode:options(
        unpack(get_set_modes(idleSet))
    )
end

function set_modes_cursna(cursnaSet)
    state.CursnaMode:options(
        unpack(get_set_modes(cursnaSet))
    )
end

function set_default_screen_res(screenResVal)
    state.ScreenRes:set(screenResVal)
end

--  ----------------------------------------------------------------------------------------------------
--                      Local helper functions
--  These fill in the forward declarations at the top of the file.
--  IMPORTANT: Write these as "function name()", NOT "local function name()".
--             "local function" would create a second, separate local and the code above would
--             still see the empty (nil) forward declaration.
--  New helpers: add the name to the forward declarations at the top, then define it here.
--  ----------------------------------------------------------------------------------------------------
function capitaliseLeadingLetter(str)
    return (str:gsub("^%l", string.upper))
end

function check_spell_weather_day_match(spell)
    return spell.element == world.weather_element or spell.element == world.day_element
end

--  Remove silence using Echo Drops, Remedy, then Catholicon in that order
function remove_silence()
    if player.inventory['Echo Drops'] ~= nil then
        send_command('input /item "Echo Drops" <me>')
        send_command('input /echo *!! Silenced ~ Using Echo Drops @ ' .. player.inventory['Echo Drops'].count .. ' Left !!*')
    elseif player.inventory['Remedy'] ~= nil then
        send_command('input /item "Remedy" <me>')
        send_command('input /echo *!! Silenced ~ Using Remedy @ ' .. player.inventory['Remedy'].count .. ' Left !!*')
    elseif player.inventory['Catholicon'] ~= nil then
        send_command('input /item "Catholicon" <me>')
        send_command('input /echo *!! Silenced ~ Using Catholicon @ ' .. player.inventory['Catholicon'].count .. ' Left !!*')
    else
        send_command('input /echo *!! Silenced ~ No items to remove it !!*')
    end
end

--  If silenced and trying to cast a spell, cancel it and try to remove silence
function check_debuff_silenced(spell, eventArgs)
    if spell.action_type == 'Magic' and buffactive['Silence'] then
        cancel_spell()
        remove_silence()
    end
end

--  If weakened (or HP is low), don't waste Sublimation
function check_weakened_sublimation(spell, eventArgs)
    if spell.name == "Sublimation" and (buffactive['Weakness'] or player.hpp < 55) then
        cancel_spell()
        send_command('input /echo *!! Weakend ~ Cancelling Sublimation !!*')
        eventArgs.cancel = true
    end
end

function cast_highest_available_raise()
    local spell_recasts = windower.ffxi.get_spell_recasts()
    local map_ids_raise = {
        ['Raise']     = 12,
        ['Raise II']  = 13,
        ['Raise III'] = 140,
        ['Arise']     = 494,
    }

    if spell_recasts[map_ids_raise['Arise']] == 0 and player.main_job == 'WHM' then
        send_command('@input /ma "Arise" <t>')
    elseif spell_recasts[map_ids_raise['Raise III']] == 0 then
        send_command('@input /ma "Raise III" <t>')
    elseif spell_recasts[map_ids_raise['Raise II']] == 0 then
        send_command('@input /ma "Raise II" <t>')
    elseif spell_recasts[map_ids_raise['Raise']] == 0 then
        send_command('@input /ma "Raise" <t>')
    else
        add_to_chat(100, 'No Raise spells currently available.')
    end
end

function cast_highest_available_reraise()
    local spell_recasts = windower.ffxi.get_spell_recasts()
    local map_ids_reraise = {
        ['Reraise']     = 135,
        ['Reraise II']  = 141,
        ['Reraise III'] = 142,
        ['Reraise IV']  = 848,
    }

    if spell_recasts[map_ids_reraise['Reraise IV']] == 0 and player.main_job == 'WHM' then
        send_command('@input /ma "Reraise IV" <me>')
    elseif spell_recasts[map_ids_reraise['Reraise III']] == 0 then
        send_command('@input /ma "Reraise III" <me>')
    elseif spell_recasts[map_ids_reraise['Reraise II']] == 0 then
        send_command('@input /ma "Reraise II" <me>')
    elseif spell_recasts[map_ids_reraise['Reraise']] == 0 then
        send_command('@input /ma "Reraise" <me>')
    else
        add_to_chat(100, 'No Reraise spells currently available.')
    end
end

function apply_text_colour(text, state)
    state = capitaliseLeadingLetter(state)

    local colour = ''
    if state == 'On' then
        colour = ENABLED
    else
        colour = DISABLED
    end

    return '\\cs' .. colour .. text .. '\\cr'
end

--  Gear can be defined as a plain string or as a table, e.g. { name = 'Yagrush', priority = 10 }
function get_item_name(item)
    if type(item) == 'table' then
        return item.name
    end
    return item
end

--  True if the Cursna mode sets (sets.midcast.Cursna['Potency'], ['AoE'], etc.) use both
--  Yagrush and Gambanteinn as main weapons. Without both, there is no real choice to make.
function cursna_sets_have_both_clubs()
    local cursnaSets = sets.midcast and sets.midcast.Cursna
    if type(cursnaSets) ~= 'table' then
        return false
    end

    local found = {}
    for _, cursnaSet in pairs(cursnaSets) do
        if type(cursnaSet) == 'table' then
            local mainName = get_item_name(cursnaSet.main)
            if type(mainName) == 'string' then
                found[mainName:lower()] = true
            end
        end
    end

    return (found['yagrush'] and found['gambanteinn']) or false
end

--  Bind/unbind Win + C (Cycle Cursna Mode) to match whether both clubs are in the Cursna sets.
--  Gear sets don't exist yet during the first user_setup(), so this is also re-checked in reset_ui().
--  Only sends a bind/unbind command when the state actually changes.
function sync_cursna_keybind()
    local shouldBind = cursna_sets_have_both_clubs()
    if shouldBind == cursna_bind_active then
        return
    end

    if shouldBind then
        send_command('bind @c gs c cycle CursnaMode')           --  Windows Key + C: Cycle Cursna Modes
    else
        send_command('unbind @c')
    end
    cursna_bind_active = shouldBind
end

