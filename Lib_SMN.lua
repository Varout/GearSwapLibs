--[[
    Shared Summoner library. Include it from <PlayerName>_SMN.lua.

    The Shortcuts addon is needed to pick targets for the pact commands.
    The Timers addon is needed for ward timers.

    Custom commands:
        gs c petweather         Cast the storm that matches the current avatar (SCH subjob).
        gs c siphon             Release avatar, cast storm, call spirit, Elemental Siphon, then re-summon.
        gs c pact [PactType]    Use a pact with the current avatar. PactType can be:
                                cure, curaga, buffOffense, buffDefense, buffSpecial, debuff1, debuff2,
                                sleep, nuke2, nuke4, bp70, bp75, bp99, astralflow

    Player file settings (set these before or after the include):
        characterPocketMode     true: hide the UI box by default

    Gear sets (all are optional):
        sets.idle[mode]                     No pet. mode is an IdleMode: Refresh or DT
        sets.idle.Avatar[mode]              Avatar is out
        sets.idle.Spirit[mode]              Spirit is out
        sets.idle.Avatar.Favor              Added with Avatar's Favor
        sets.idle.Avatar.Melee              Added when the avatar is engaged
        sets.idle.LatentRefresh             Added when MP is 50% or less and no pet is out
        sets.engaged                        Engaged, no pet
        sets.engaged.Pet                    Engaged, any pet is out
        sets.sublimation, sets.town, sets.Adoulin, sets.ToAURing, sets.movement
        sets.weapons[mode]                  Weapons to equip and lock for a Melee Lock mode, for example sets.weapons['On']
        sets.midcast.CureWeather            Cure when the day or weather matches
        sets.midcast.Pet.BloodPactWard
        sets.midcast.Pet.DebuffBloodPactWard
        sets.midcast.Pet.PhysicalBloodPactRage
        sets.midcast.Pet.MagicalBloodPactRage
        sets.midcast.Pet.MeritBP
        sets.midcast.Pet[pact name]         One specific pact
        Add .Acc for the Acc pact mode, or ['Ifrit'] and so on for one avatar.

    Favor, Melee, LatentRefresh and sublimation are skipped in DT mode, so they cannot lower your DT.
    To use one in DT mode, add a .DT set to it, for example sets.idle.Avatar.Melee.DT
--]]

--  ----------------------------------------------------------------------------------------------------
--  Lists
--  ----------------------------------------------------------------------------------------------------
local all_gear_slots = {
    "main", "sub",   "range",     "ammo",
    "head", "neck",  "left_ear",  "right_ear",
    "body", "hands", "left_ring", "right_ring",
    "back", "waist", "legs",      "feet",
}

local zones_toau_ring = S{
    "Leujaoam Sanctum", "Mamool Ja Training Grounds", "Lebros Cavern", "Periqia", "Ilrusi Atoll",
    "Nyzul Isle", "Bhaflau Remnants", "Arrapago Remnants", "Silver Sea Remnants", "Zhayolm Remnants",
}

local zones_adoulin_body = S{"Western Adoulin", "Eastern Adoulin", "Mog Garden"}

local lock_rings = S{
    "Emperor Ring", "Caliber Ring", "Echad Ring", "Capacity Ring", "Facility Ring", "Trizek Ring",
    "Endorsement Ring", "Warp Ring", "Dim. Ring (Holla)", "Dim. Ring (Mea)", "Dim. Ring (Dem)",
}

local spirit_names = S{
    "LightSpirit", "DarkSpirit", "FireSpirit", "EarthSpirit",
    "WaterSpirit", "AirSpirit", "IceSpirit", "ThunderSpirit",
}

local avatar_names = S{
    "Carbuncle", "Fenrir", "Diabolos", "Ifrit", "Titan", "Leviathan", "Garuda", "Shiva", "Ramuh",
    "Odin", "Alexander", "Cait Sith", "Siren", "Atmos",
}

--  GearSwap does not know the element of these avatars
local missing_avatar_elements = {
    ['Siren'] = 'Wind', ['Odin'] = 'Dark', ['Alexander'] = 'Light', ['Atmos'] = 'Dark',
}

--  A SCH subjob can only cast the first tier. elements.storm_of in Mote-Mappings only has Storm II.
local storm_of = {
    ['Light'] = 'Aurorastorm', ['Dark']  = 'Voidstorm', ['Fire'] = 'Firestorm', ['Earth']     = 'Sandstorm',
    ['Water'] = 'Rainstorm',   ['Wind']  = 'Windstorm', ['Ice']  = 'Hailstorm', ['Lightning'] = 'Thunderstorm',
}

local merit_rage_pacts = S{
    'Meteor Strike', 'Heavenly Strike', 'Wind Blade', 'Geocrush', 'Grand Fall', 'Thunderstorm',
}

local magical_rage_pacts = S{
    'Inferno', 'Earthen Fury', 'Tidal Wave', 'Aerial Blast', 'Diamond Dust', 'Judgment Bolt',
    'Searing Light', 'Howling Moon', 'Ruinous Omen', 'Zantetsuken', 'Clarsach Call',
    'Fire II', 'Stone II', 'Water II', 'Aero II', 'Blizzard II', 'Thunder II',
    'Fire IV', 'Stone IV', 'Water IV', 'Aero IV', 'Blizzard IV', 'Thunder IV',
    'Thunderspark', 'Burning Strike', 'Meteorite', 'Nether Blast', 'Flaming Crush',
    'Meteor Strike', 'Heavenly Strike', 'Wind Blade', 'Geocrush', 'Grand Fall', 'Thunderstorm',
    'Holy Mist', 'Lunar Bay', 'Impact', 'Night Terror', 'Level ? Holy', 'Conflag Strike',
    'Tornado II', 'Sonic Buffet',
}

local pacts = {
    cure = {
        ['Carbuncle'] = 'Healing Ruby',
    },
    curaga = {
        ['Carbuncle'] = 'Healing Ruby II', ['Garuda'] = 'Whispering Wind', ['Leviathan'] = 'Spring Water',
    },
    buffoffense = {
        ['Carbuncle'] = 'Glittering Ruby', ['Ifrit']  = 'Crimson Howl',   ['Garuda'] = 'Hastega',
        ['Ramuh']     = 'Rolling Thunder', ['Fenrir'] = 'Ecliptic Growl', ['Siren']  = 'Katabatic Blades',
    },
    buffdefense = {
        ['Carbuncle'] = 'Shining Ruby', ['Shiva']    = 'Frost Armor',     ['Garuda'] = 'Aerial Armor',
        ['Titan']     = 'Earthen Ward', ['Ramuh']    = 'Lightning Armor', ['Fenrir'] = 'Ecliptic Howl',
        ['Diabolos']  = 'Noctoshield',  ['Cait Sith'] = 'Reraise II',     ['Siren']  = 'Chinook',
    },
    buffspecial = {
        ['Ifrit']     = 'Inferno Howl',  ['Garuda']    = 'Fleet Wind',       ['Titan']  = 'Earthen Armor',
        ['Diabolos']  = 'Dream Shroud',  ['Carbuncle'] = 'Soothing Ruby',    ['Fenrir'] = 'Heavenward Howl',
        ['Cait Sith'] = 'Raise II',      ['Shiva']     = 'Crystal Blessing', ['Siren']  = "Wind's Blessing",
        ['Leviathan'] = 'Soothing Current',
    },
    debuff1 = {
        ['Shiva']  = 'Diamond Storm', ['Ramuh']    = 'Shock Squall',    ['Leviathan'] = 'Tidal Roar',
        ['Fenrir'] = 'Lunar Cry',     ['Diabolos'] = 'Pavor Nocturnus', ['Cait Sith'] = 'Eerie Eye',
        ['Siren']  = 'Lunatic Voice',
    },
    debuff2 = {
        ['Shiva']    = 'Sleepga',    ['Leviathan'] = 'Slowga', ['Fenrir'] = 'Lunar Roar',
        ['Diabolos'] = 'Somnolence', ['Siren']     = 'Bitter Elegy',
    },
    sleep = {
        ['Shiva'] = 'Sleepga', ['Diabolos'] = 'Nightmare', ['Cait Sith'] = 'Mewing Lullaby',
    },
    nuke2 = {
        ['Ifrit'] = 'Fire II',  ['Shiva'] = 'Blizzard II', ['Garuda']    = 'Aero II',
        ['Titan'] = 'Stone II', ['Ramuh'] = 'Thunder II',  ['Leviathan'] = 'Water II',
        ['Siren'] = 'Tornado II',
    },
    nuke4 = {
        ['Ifrit'] = 'Fire IV',  ['Shiva'] = 'Blizzard IV', ['Garuda']    = 'Aero IV',
        ['Titan'] = 'Stone IV', ['Ramuh'] = 'Thunder IV',  ['Leviathan'] = 'Water IV',
    },
    bp70 = {
        ['Ifrit']     = 'Flaming Crush', ['Shiva']    = 'Rush',         ['Garuda']    = 'Predator Claws',
        ['Titan']     = 'Mountain Buster', ['Ramuh']  = 'Volt Strike',  ['Leviathan'] = 'Spinning Dive',
        ['Carbuncle'] = 'Meteorite',     ['Fenrir']   = 'Eclipse Bite', ['Diabolos']  = 'Nether Blast',
        ['Cait Sith'] = 'Regal Scratch', ['Siren']    = 'Hysteric Assault',
    },
    bp75 = {
        ['Ifrit']     = 'Meteor Strike', ['Shiva']  = 'Heavenly Strike', ['Garuda']    = 'Wind Blade',
        ['Titan']     = 'Geocrush',      ['Ramuh']  = 'Thunderstorm',    ['Leviathan'] = 'Grand Fall',
        ['Carbuncle'] = 'Holy Mist',     ['Fenrir'] = 'Lunar Bay',       ['Diabolos']  = 'Night Terror',
        ['Cait Sith'] = 'Level ? Holy',  ['Siren']  = 'Hysteric Assault',
    },
    bp99 = {
        ['Ifrit']     = 'Conflag Strike', ['Shiva']  = 'Rush',        ['Garuda']    = 'Predator Claws',
        ['Titan']     = 'Crag Throw',     ['Ramuh']  = 'Volt Strike', ['Leviathan'] = 'Spinning Dive',
        ['Carbuncle'] = 'Meteorite',      ['Fenrir'] = 'Impact',      ['Diabolos']  = 'Blindside',
        ['Cait Sith'] = 'Regal Gash',     ['Siren']  = 'Hysteric Assault',
    },
    astralflow = {
        ['Ifrit']     = 'Inferno',         ['Shiva']  = 'Diamond Dust',  ['Garuda']    = 'Aerial Blast',
        ['Titan']     = 'Earthen Fury',    ['Ramuh']  = 'Judgment Bolt', ['Leviathan'] = 'Tidal Wave',
        ['Carbuncle'] = 'Searing Light',   ['Fenrir'] = 'Howling Moon',  ['Diabolos']  = 'Ruinous Omen',
        ['Cait Sith'] = "Altana's Favor",  ['Siren']  = 'Clarsach Call',
    },
}
--  Old spelling. Kept so existing macros still work.
pacts.pb99 = pacts.bp99

--  Base ward durations in seconds. Summoning skill over 300 adds up to 200 seconds if the base is 180 or less.
local ward_durations = {
    ['Crimson Howl']    = 60,  ['Earthen Armor']   = 60,  ['Inferno Howl']     = 60,
    ['Heavenward Howl'] = 60,  ['Rolling Thunder'] = 120, ['Fleet Wind']       = 120,
    ['Shining Ruby']    = 180, ['Frost Armor']     = 180, ['Lightning Armor']  = 180,
    ['Ecliptic Growl']  = 180, ['Glittering Ruby'] = 180, ['Hastega']          = 180,
    ['Noctoshield']     = 180, ['Ecliptic Howl']   = 180, ['Dream Shroud']     = 180,
    ['Reraise II']      = 3600,
    --  Base values from the Windower resource files
    ['Hastega II']      = 180, ['Crystal Blessing'] = 180, ['Soothing Current'] = 180,
    ['Katabatic Blades'] = 120,
    ['Aerial Armor']    = 900, ['Earthen Ward']    = 900, ['Chinook']          = 900,
}

--  Skill updates arrive after the pact lands, so the ward is remembered until then.
local pending_ward = nil
local is_ring_locked = false

--  Text Colours
local DISABLED = '(255,200,0)'  --  Dirty Yellow
local ENABLED  = '(0,255,128)'  --  Green

local ui_box_positions = {
    ['2460'] = { x = 1725, y = 1070 },  --  FFXI Resolution: 2460 x 1300
    ['1820'] = { x = 1030, y = 585 },   --  FFXI Resolution: 1820 x 920
}

--  ----------------------------------------------------------------------------------------------------
--  Local helpers
--  These must stay above the code that uses them.
--  ----------------------------------------------------------------------------------------------------
local function get_pet_element()
    return missing_avatar_elements[pet.name] or pet.element
end

--  The set for the current Idle Mode, or the plain set if it has no modes.
local function mode_set(gearSet)
    return gearSet and (gearSet[state.IdleMode.current] or gearSet)
end

--  Same, but for sets that are added on top. Skipped in DT mode unless the set has its own DT version.
local function overlay_set(gearSet)
    if not gearSet then
        return nil
    end
    if gearSet[state.IdleMode.current] then
        return gearSet[state.IdleMode.current]
    end
    if state.IdleMode.current == 'DT' then
        return nil
    end
    return gearSet
end

--  set_combine that ignores a missing set
local function add_set(baseSet, extraSet)
    if extraSet then
        return set_combine(baseSet, extraSet)
    end
    return baseSet
end

local function matches_day_or_weather(spell)
    return spell.element == world.weather_element or spell.element == world.day_element
end

--  Do not change gear while the player or pet is in the middle of an action
local function update_gear_if_safe()
    if not midaction() and not pet_midaction() then
        handle_equipping_gear(player.status)
    end
end

--  Remove silence using Echo Drops, Remedy, then Catholicon in that order
local function remove_silence()
    for _, item in ipairs({'Echo Drops', 'Remedy', 'Catholicon'}) do
        if player.inventory[item] then
            send_command('input /item "' .. item .. '" <me>')
            add_to_chat(122, 'Silenced: Using ' .. item)
            return
        end
    end
    add_to_chat(122, 'Silenced: No items to remove it')
end

--  Keep special rings (Warp Ring, etc.) on until they are taken off
local function check_special_rings()
    local left  = lock_rings:contains(player.equipment.left_ring)
    local right = lock_rings:contains(player.equipment.right_ring)

    if left then
        disable('left_ring')
    end
    if right then
        disable('right_ring')
    end
    if left or right then
        is_ring_locked = true
    elseif is_ring_locked then
        is_ring_locked = false
        enable('left_ring', 'right_ring')
    end
end

--  Off: weapons can change.  Other: equip sets.weapons[mode] and keep it.  On without a set keeps the current weapons.
local function apply_melee_lock()
    local mode = state.MeleeLock.current

    enable('main', 'sub')
    if mode ~= 'Off' then
        if sets.weapons and sets.weapons[mode] then
            equip(sets.weapons[mode])
        elseif mode ~= 'On' then
            add_to_chat(123, 'Melee Lock: sets.weapons["' .. mode .. '"] does not exist.')
        end
        disable('main', 'sub')
    end
end

local function create_ward_timer(ward_name)
    local duration = ward_durations[ward_name]
    if not duration then
        return
    end
    if duration <= 180 then
        local skill = player.skills.summoning_magic or 0
        duration = duration + math.min(math.max(skill - 300, 0), 200)
    end
    send_command('timers c "' .. ward_name .. '" ' .. tostring(duration) .. ' down')
end

--  ----------------------------------------------------------------------------------------------------
--  Setup
--  ----------------------------------------------------------------------------------------------------
function get_sets()
    mote_include_version = 2
    include('Mote-Include.lua')
end

--  Runs one time on load
function job_setup()
    enable(all_gear_slots)

    state.Buff["Avatar's Favor"] = buffactive["Avatar's Favor"] or false
    state.Buff["Astral Conduit"] = buffactive["Astral Conduit"] or false

    state.IdleMode:options('Refresh', 'DT')
    state.OffenseMode:options('Normal', 'Acc')      --  Pact accuracy
    --  Player files can change this list. Each name other than Off and On needs a set in sets.weapons
    state.MeleeLock = M{['description'] = 'Melee Lock', 'Off', 'On'}
    state.ScreenRes = M{['description'] = 'UI Screen Resolution', '2460', '1820', 'off'}
    if characterPocketMode then
        state.ScreenRes:set('off')
    end
end

--  Runs on load and on each subjob change
function user_setup()
    if select_default_macro_book then
        select_default_macro_book()
    end

    --  Keybinds (! = ALT / @ = WIN / ^ = CTRL)
    send_command('bind @x gs c cycle IdleMode')         --  Windows Key + X: Cycle Idle Modes
    send_command('bind @a gs c cycle OffenseMode')      --  Windows Key + A: Cycle Pact Modes (Normal / Acc)
    send_command('bind @z gs c cycle ScreenRes')        --  Windows Key + Z: Move the UI, or turn it off
    send_command('bind ^` gs c cycle MeleeLock')        --  Ctrl + `: Cycle Melee Lock

    reset_ui()
end

function user_unload()
    send_command('unbind @x')
    send_command('unbind @a')
    send_command('unbind @z')
    send_command('unbind ^`')

    if gearswap_ui_box then
        gearswap_ui_box:hide()
    end
    enable(all_gear_slots)
end

--  ----------------------------------------------------------------------------------------------------
--  UI box
--  ----------------------------------------------------------------------------------------------------
function reset_ui()
    if gearswap_ui_box then
        gearswap_ui_box:hide()
    end
    if state.ScreenRes.current == 'off' then
        return
    end

    local position = ui_box_positions[state.ScreenRes.current]
    if not gearswap_ui_box then
        gearswap_ui_box = texts.new(get_ui_config(position))
    end
    gearswap_ui_box:pos(position.x, position.y)
    gearswap_ui_box:text(get_ui_text())
    gearswap_ui_box:show()
end

function get_ui_text()
    local function coloured(text, colour)
        return '\\cs' .. colour .. text .. '\\cr\n'
    end

    local lockColour = ENABLED
    if state.MeleeLock.current == 'Off' then
        lockColour = DISABLED
    end

    local output = '           ' .. player.name .. ': SUMMONER\n\n'
    output = output .. '(Win + X) | Idle Mode  | ' .. coloured(state.IdleMode.current, ENABLED)
    output = output .. '(Win + A) | Pact Mode  | ' .. coloured(state.OffenseMode.current, ENABLED)
    output = output .. '(Ctr + `) | Melee Lock | ' .. coloured(state.MeleeLock.current, lockColour)
    output = output .. '(Win + Z) | Move or hide this box             '

    return output
end

function get_ui_config(position)
    return {
        pos = { x = position.x, y = position.y },
        padding = 8,
        text = {
            font = 'Lucida Console',
            size = 10,
            stroke = { width = 2, alpha = 255 },
            Fonts = { 'Lucida Console' },
        },
        bg = { alpha = 75 },
        flags = {}
    }
end

--  ----------------------------------------------------------------------------------------------------
--  Casting
--  ----------------------------------------------------------------------------------------------------
function job_handle_equipping_gear(playerStatus, eventArgs)
    check_special_rings()
    reset_ui()
end

function job_precast(spell, action, spellMap, eventArgs)
    if spell.action_type == 'Magic' and buffactive['Silence'] then
        eventArgs.cancel = true
        remove_silence()
    elseif state.Buff['Astral Conduit'] and pet_midaction() then
        eventArgs.handled = true
    end
end

function job_midcast(spell, action, spellMap, eventArgs)
    if state.Buff['Astral Conduit'] and pet_midaction() then
        eventArgs.handled = true
    end
end

function job_post_midcast(spell, action, spellMap, eventArgs)
    if (spellMap == 'Cure' or spellMap == 'Curaga') and sets.midcast.CureWeather and matches_day_or_weather(spell) then
        equip(sets.midcast.CureWeather)
    end
end

--  Mote equips the main pact set. This adds the set for one avatar.
--  It is skipped for a pact with its own set, and when an Acc set is in use.
function job_post_pet_midcast(spell, action, spellMap, eventArgs)
    local pactSet = spellMap and sets.midcast.Pet[spellMap]
    if not pactSet or sets.midcast.Pet[spell.english] or pactSet[state.OffenseMode.current] then
        return
    end
    if pet.name and pactSet[pet.name] then
        equip(pactSet[pet.name])
    end
end

function job_pet_aftercast(spell, action, spellMap, eventArgs)
    if not spell.interrupted and spell.type == 'BloodPactWard' and spellMap ~= 'DebuffBloodPactWard' then
        pending_ward = spell.english
        send_command('wait 4; gs c reset_ward_flag')
    end
end

function job_get_spell_map(spell)
    if spell.english == 'Perfect Defense' then
        --  The game lists this as a Rage, but summoning skill makes it stronger
        return 'BloodPactWard'
    elseif spell.type == 'BloodPactRage' then
        if merit_rage_pacts:contains(spell.english) and sets.midcast.Pet.MeritBP then
            return 'MeritBP'
        elseif magical_rage_pacts:contains(spell.english) then
            return 'MagicalBloodPactRage'
        else
            return 'PhysicalBloodPactRage'
        end
    elseif spell.type == 'BloodPactWard' and spell.targets.Enemy then
        --  Not spell.target.type: a buff ward targets the avatar, and GearSwap calls pets MONSTER
        return 'DebuffBloodPactWard'
    elseif spell.type == 'Trust' then
        return 'Trust'
    end
end

--  ----------------------------------------------------------------------------------------------------
--  Idle
--  Later steps replace earlier steps.
--  ----------------------------------------------------------------------------------------------------
function customize_idle_set(defaultSet)
    local idleSet = mode_set(sets.idle)

    if pet.isvalid then
        if avatar_names:contains(pet.name) and sets.idle.Avatar then
            idleSet = mode_set(sets.idle.Avatar)
            if state.Buff["Avatar's Favor"] then
                idleSet = add_set(idleSet, overlay_set(sets.idle.Avatar.Favor))
            end
            if pet.status == 'Engaged' then
                idleSet = add_set(idleSet, overlay_set(sets.idle.Avatar.Melee))
            end
        elseif spirit_names:contains(pet.name) and sets.idle.Spirit then
            idleSet = mode_set(sets.idle.Spirit)
        end
    elseif player.mpp <= 50 then
        idleSet = add_set(idleSet, overlay_set(sets.idle.LatentRefresh))
    end

    if buffactive['Sublimation: Activated'] then
        idleSet = add_set(idleSet, overlay_set(sets.sublimation))
    end
    if zones_toau_ring:contains(world.area) then
        idleSet = add_set(idleSet, sets.ToAURing)
    end
    if areas.Cities:contains(world.area) then
        idleSet = add_set(idleSet, sets.town)
    end
    if zones_adoulin_body:contains(world.area) then
        idleSet = add_set(idleSet, sets.Adoulin)
    end
    if buffactive['Sneak'] or buffactive['Invisible'] then
        idleSet = add_set(idleSet, sets.movement)
    end

    --  Mote's defense modes and Kiting go on last
    idleSet = apply_defense(idleSet)
    idleSet = apply_kiting(idleSet)

    return idleSet
end

--  Engaged with a pet out
function customize_melee_set(meleeSet)
    if pet.isvalid and sets.engaged.Pet then
        meleeSet = apply_kiting(apply_defense(sets.engaged.Pet))
    end
    return meleeSet
end

--  ----------------------------------------------------------------------------------------------------
--  State, buff and pet changes
--  ----------------------------------------------------------------------------------------------------
function job_state_change(stateField, newValue, oldValue)
    if stateField == 'Melee Lock' or stateField == 'Reset All' then
        apply_melee_lock()
    end
end

function job_buff_change(buff, gain, eventArgs)
    if buff:lower() == 'silence' then
        if gain then
            remove_silence()
        end
    elseif state.Buff[buff] ~= nil or storms:contains(buff) or buff == 'Sublimation: Activated'
        or buff == 'Sneak' or buff == 'Invisible' then
        update_gear_if_safe()
    end
end

--  Also called after a pet is released, so check that the pet is valid
function job_pet_status_change(newStatus, oldStatus, eventArgs)
    if pet.isvalid and (newStatus == 'Engaged' or oldStatus == 'Engaged') then
        update_gear_if_safe()
    end
end

windower.register_event('zone change', function()
    is_ring_locked = false
    enable('left_ring', 'right_ring')
    if player and player.status then
        handle_equipping_gear(player.status)
    end
end)

--  Packet 0x62 is the player skill update
windower.raw_register_event('incoming chunk', function(id)
    if id == 0x62 and pending_ward then
        create_ward_timer(pending_ward)
        pending_ward = nil
    end
end)

--  ----------------------------------------------------------------------------------------------------
--  Custom commands
--  ----------------------------------------------------------------------------------------------------
function job_self_command(cmdParams, eventArgs)
    local command = cmdParams[1] and cmdParams[1]:lower()

    if command == 'petweather' then
        handle_petweather()
        eventArgs.handled = true
    elseif command == 'siphon' then
        handle_siphoning()
        eventArgs.handled = true
    elseif command == 'pact' then
        handle_pacts(cmdParams)
        eventArgs.handled = true
    elseif command == 'reset_ward_flag' then
        pending_ward = nil
        eventArgs.handled = true
    end
end

--  Cast the storm for the current avatar
function handle_petweather()
    if player.sub_job ~= 'SCH' then
        add_to_chat(122, 'You can not cast storm spells.')
        return
    end
    if not pet.isvalid then
        add_to_chat(122, 'You do not have an active avatar.')
        return
    end

    local element = get_pet_element()
    if storm_of[element] then
        send_command('@input /ma "' .. storm_of[element] .. '" <me>')
    else
        add_to_chat(123, 'Error: Unknown element (' .. tostring(element) .. ')')
    end
end

function handle_siphoning()
    if areas.Cities:contains(world.area) then
        add_to_chat(122, 'Cannot use Elemental Siphon in a city area.')
        return
    end

    local hasSpirit = pet.isvalid and spirit_names:contains(pet.name)
    local hasAvatar = pet.isvalid and avatar_names:contains(pet.name)
    local stormElement
    local siphonElement

    --  Decide if a storm helps
    if player.sub_job == 'SCH' then
        if hasSpirit then
            --  Spirit matches the day but not the weather
            if pet.element == world.day_element and pet.element ~= world.weather_element then
                stormElement = pet.element
            end
        elseif world.weather_element ~= 'None' and get_weather_intensity() == 1 then
            --  Single weather that is weak to the day. Leave it if it matches the avatar.
            if world.weather_element == elements.weak_to[world.day_element]
                and not (hasAvatar and world.weather_element == get_pet_element()) then
                stormElement = world.day_element
            end
        end
    end

    --  Decide which spirit to call
    if stormElement then
        siphonElement = stormElement
    elseif world.weather_element ~= 'None'
        and (get_weather_intensity() == 2 or world.weather_element ~= elements.weak_to[world.day_element]) then
        siphonElement = world.weather_element
    else
        siphonElement = world.day_element
    end

    local command = ''
    local releaseWait = 0

    if hasAvatar then
        command = command .. 'input /pet "Release" <me>;wait 1.1;'
        releaseWait = 10
    end
    if stormElement then
        command = command .. 'input /ma "' .. storm_of[stormElement] .. '" <me>;wait 4;'
        releaseWait = releaseWait - 4
    end
    if not hasSpirit then
        command = command .. 'input /ma "' .. elements.spirit_of[siphonElement] .. '" <me>;wait 4;'
        releaseWait = releaseWait - 4
    end

    command = command .. 'input /ja "Elemental Siphon" <me>;'
    releaseWait = releaseWait - 0.9

    --  Keep a spirit that was already out
    if not hasSpirit then
        command = command .. 'wait ' .. tostring(math.max(releaseWait, 1.1)) .. ';input /pet "Release" <me>;'
    end
    if hasAvatar then
        command = command .. 'wait 1.1;input /ma "' .. pet.name .. '" <me>'
    end

    send_command(command)
end

function handle_pacts(cmdParams)
    if areas.Cities:contains(world.area) then
        add_to_chat(122, 'You cannot use pacts in town.')
        return
    end
    if not pet.isvalid then
        add_to_chat(122, 'No avatar currently available.')
        return
    end
    if spirit_names:contains(pet.name) then
        add_to_chat(122, 'Cannot use pacts with spirits.')
        return
    end
    if not cmdParams[2] then
        add_to_chat(123, 'No pact type given.')
        return
    end

    local pactType = cmdParams[2]:lower()
    if not pacts[pactType] then
        add_to_chat(123, 'Unknown pact type: ' .. pactType)
        return
    end

    local pactName = pacts[pactType][pet.name]
    if not pactName then
        add_to_chat(122, pet.name .. ' does not have a pact of type [' .. pactType .. '].')
        return
    end
    if pactType == 'astralflow' and not buffactive['astral flow'] then
        add_to_chat(122, 'Cannot use Astral Flow pacts at this time.')
        return
    end

    --  Leave out the target. Shortcuts picks it.
    send_command('@input /pet "' .. pactName .. '"')
end
