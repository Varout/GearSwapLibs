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
    'Blaze Spikes', 'Ice Spikes', 'Shock Spikes'
}

local degrade_array = {
    ['Aspir']    = {'Aspir', 'Aspir II', 'Aspir III'},
    --  Single Target Elemental
    ['Stone']    = {'Stone',    'Stone II',    'Stone III',    'Stone IV',    'Stone V',    'Stone VI'},
    ['Water']    = {'Water',    'Water II',    'Water III',    'Water IV',    'Water V',    'Water VI'},
    ['Aero']     = {'Aero',     'Aero II',     'Aero III',     'Aero IV',     'Aero V',     'Aero VI'},
    ['Fire']     = {'Fire',     'Fire II',     'Fire III',     'Fire IV',     'Fire V',     'Fire VI'},
    ['Blizzard'] = {'Blizzard', 'Blizzard II', 'Blizzard III', 'Blizzard IV', 'Blizzard V', 'Blizzard VI'},
    ['Thunder']  = {'Thunder',  'Thunder II',  'Thunder III',  'Thunder IV',  'Thunder V',  'Thunder VI'},
    --  AoE -aga Elemental
    ['Stonega']  = {'Stonega',  'Stonega II',  'Stonega III',  'Stonega IV',  'Stonega V'},
    ['Waterga']  = {'Waterga',  'Waterga II',  'Waterga III',  'Waterga IV',  'Waterga V'},
    ['Aeroga']   = {'Aeroga',   'Aeroga II',   'Aeroga III',   'Aeroga IV',   'Aeroga V'},
    ['Firaga']   = {'Firaga',   'Firaga II',   'Firaga III',   'Firaga IV',   'Firaga V'},
    ['Blizzaga'] = {'Blizzaga', 'Blizzaga II', 'Blizzaga III', 'Blizzaga IV', 'Blizzaga V'},
    ['Thundaga'] = {'Thundaga', 'Thundaga II', 'Thundaga III', 'Thundaga IV', 'Thundaga V'},
}

--  Mode Statics
local MODE_MAGIC_BURST = 'Magic Burst Mode'
local MODE_SPEED = 'Speed Mode'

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
    --  Load common lua lists and functions
    include('common_lists.lua')
    include('common_functions.lua')

    --  Make sure all equipment can be changed/updated
    equipment_unlock_all()
end

--  ----------------------------------------------------------------------------------------------------
--  User and job setup
--  ----------------------------------------------------------------------------------------------------
function user_setup()
    --  Check if user has Lorg Mor (ideally stage 2 so it will take hp and wake you)
    --  If you only have the stage 1 version, update it here and in your gear sets
    AllowAutoAwake = true
    if AllowAutoAwakeOverride ~= nil then
        AllowAutoAwake = AllowAutoAwakeOverride
    end

    --  Prime Staff check for auto-wake when slept
    --  AllowAutoAwake overrides this. You might have a stage 3, 4 or 5 Opashoro
    PrimeStaff = false
    if (player.inventory['Prime Staff'] or player.wardrobe['Prime Staff'] or
        player.inventory['Opashoro'] or player.wardrobe['Opashoro']) and AllowAutoAwake then
        PrimeStaff = true
    end

    --  Special states to track for White Mage
    -- state.SpeedMode = M(false, "Gotta Go Fast")


    state.IdleMode:options('Refresh', 'MagicEvasion', 'ResSilence')
    state.MBMode = M{[MODE_MAGIC_BURST] = MODE_MAGIC_BURST, 'Auto', 'On', 'Off'}
    state.SpeedMode = M{[MODE_SPEED] = MODE_SPEED, 'Auto', 'On', 'Off'}

    send_command('bind @c gs c cycle MBMode')                   --  Windows Key + C: Cycle Magic Burst Modes
    send_command('bind @x gs c cycle IdleMode')                 --  Windows Key + X: Cycle Idle Modes
    send_command('bind @z gs c cycle SpeedMode')                --  Windows Key + Z: Cycle Speed Modes
end

function user_unload()
    send_command('unbind @c')
    send_command('unbind @x')
    send_command('unbind @z')
end

--  ----------------------------------------------------------------------------------------------------
--  Check before changing any equipment
--  ----------------------------------------------------------------------------------------------------
function job_handle_equipping_gear(playerStatus, eventArgs)
    -- reset_ui()
end

--  ----------------------------------------------------------------------------------------------------
--  PRECAST
--  ----------------------------------------------------------------------------------------------------
function job_precast(spell, action, spellMap, eventArgs)
    local precastSet

    -- if (spell.skill == 'Elemental Magic') then
    --     -- print('>>> feet = ' .. tostring(sets.precast['Elemental Magic'].feet))
    --     -- equip(sets.precast['Elemental Magic'])
    --     precastSet = sets.precast['Elemental Magic']
    --     eventArgs.handled = true
    -- end

    if sets.precast[spell.name] then
        precastSet = sets.precast[spell.name]
    elseif sets.precast[spell.skill] then
        -- print(spell.skill)
        precastSet = sets.precast[spell.skill]
    end

    if precastSet ~= nil then
        equip(precastSet)
        -- print('Handled')
        -- print('>>> feet = ' .. tostring(precastSet.feet))
        -- print('>>> feet = ' .. tostring(sets.precast['Elemental Magic'].feet))
        eventArgs.handled = true
        return
    -- else
    --     print('Not handled')
    end
end

--  ----------------------------------------------------------------------------------------------------
--  MIDCAST
--  ----------------------------------------------------------------------------------------------------
function job_post_midcast(spell, action, spellMap, eventArgs)
    local midcastSet

    if sets.midcast[spell.name] then
        midcastSet = sets.midcast[spell.name]
    elseif spell.skill == 'Elemental Magic' and state.MBMode.current == 'On' and sets.midcast['Magic Burst'] then
        midcastSet = sets.midcast['Magic Burst']
    elseif sets.midcast[spell.skill] then
        midcastSet = sets.midcast[spell.skill]
    end

    if midcastSet ~= nil then
        equip(midcastSet)
        eventArgs.handled = true
    end
end

--  ----------------------------------------------------------------------------------------------------
--  AFTERCAST
--  ----------------------------------------------------------------------------------------------------
function job_aftercast(spell, action, spellMap, eventArgs)
    local aftercastSet

    if aftercastSet ~= nil then
        equip(aftercastSet)
        eventArgs.handled = true
    end
end

--  ----------------------------------------------------------------------------------------------------
--  IDLE
--  ----------------------------------------------------------------------------------------------------
-- function customize_idle_set(idleSet)
function customize_idle_set(idleSet)
    idleSet = sets.idle[state.IdleMode.current]

    if (PrimeStaff and buffactive["Sleep"]) then
        wake_me_up()
    end

    if player.mpp <= 75 and sets.latentRefresh75 then
        idleSet = set_combine(idleSet, sets.latentRefresh75)
    end

    if player.mpp < 50 and sets.latentRefresh50 then
        idleSet = set_combine(idleSet, sets.latentRefresh50)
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

    --  Check if movement items should be equipped
    if sets.movement and
       ((state.SpeedMode.current == 'Auto' and (buffactive["Sneak"] or buffactive["Invisible"])) or
       state.SpeedMode.current == 'On') then
        idleSet = set_combine(idleSet, sets.movement)
    end

    return idleSet
end

--  ----------------------------------------------------------------------------------------------------
--  JOB BUFF CHANGE
--  Job specific ability changes, mostly here to handle Sublimation
--  ----------------------------------------------------------------------------------------------------
function job_buff_change(buff, gain, eventArgs)
    if sets.movement and (buff == "Sneak" or buff == "Invisible") then
        if gain then
            equip(sets.movement)
        else
            equip(customize_idle_set({}))
        end
    elseif buff == "sleep" and PrimeStaff then  --  The string 'sleep' needs to be completely in lower case
        if gain then
            wake_me_up()
        else
            melee_equip_unlock()
            equip(customize_idle_set({}))
        end
    end
end

--  ----------------------------------------------------------------------------------------------------
--  STATE CHANGE
--  E.g. Updating state.Variables
--  ----------------------------------------------------------------------------------------------------
function job_state_change(stateField, newValue, oldValue)
end

--  ----------------------------------------------------------------------------------------------------
--  JOB SELF COMMAND / CUSTOM COMMANDS
--  ----------------------------------------------------------------------------------------------------
function job_self_command(cmdParams, eventArgs)
end

--  ----------------------------------------------------------------------------------------------------
--  SUBJOB CHANGE
--  ----------------------------------------------------------------------------------------------------
function sub_job_change(newSubjob, oldSubjob)
end

--  ----------------------------------------------------------------------------------------------------
--                      User defined functions
--  ----------------------------------------------------------------------------------------------------
function wake_me_up()
    --  Wake me up inside!
    if buffactive["Stoneskin"] then
        windower.ffxi.cancel_buff(37)  --  Cancels stoneskin
    end

    equip(sets.slept)
    melee_equip_lock()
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
--  Helper function for sets.*Mode where a set might have many types
--  e.g. Idle, Engaged, Cure, Elemental Magic
--  ----------------------------------------------------------------------------------------------------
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

function set_modes_idle(idleSet)
    state.IdleMode:options(
        unpack(get_set_modes(idleSet))
    )
end
