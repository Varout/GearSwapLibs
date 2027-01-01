--  Varrout GitHub: https://github.com/Varout/GearSwapLibs
res = res or require('resources')

local polearm_ws = {
    ['Gungnir']   = 'Geirskogul',
    ['Gae Buide'] = 'Diarmuid',
    ['Naegling']  = 'Savage Blade',
    ['Shining One'] = 'Impulse Drive'
}

local polearm_ws_no_go = {
    ['Stardiver'] = S{'Ghatjot', 'Dhartok'} --  The bain of my Sortie experience while on DRG
}

local nms_wyvern_ele_weakness = S{'Ghatjot', 'Dhartok', 'Blanched Mandragora'}

--  Store the COR rolls you actively have
local cor_rolls = {}
local rollInfo = {}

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
    state.MovementMode = M{['description'] = 'Movement Mode'}
    state.SortieWeakness = M{['description'] = 'Elemental Weakness'}
    state.ResistFocus = M{['description'] = 'Resist Focus'}

    --  Default states for automatic gear selection, needs to be defined for Mote-Include to run autonomously
    state.IdleMode:options('Normal', 'DT')
    state.OffenseMode:options('Normal', 'GlassCannon', 'HighDT', 'Fencer')
    state.WeaponskillMode:options('Normal', 'HighBuff')
    state.MovementMode:options('Normal', 'Fast')
    --  Each mode uses sets.ResistFocus[<mode>] from the player file. No set = no gear change
    state.ResistFocus:options('General', 'Stun', 'Charm')

    -- state.SortieWeakness:options('Stone', 'Water', 'Fire', 'Aero', 'Blizzard', 'Thunder')

    --  Which macro book to default to when changing jobs
    select_default_macro_book()

    --  Keybinds (! = ALT / @ = WIN / ^ = CTRL)
    send_command('bind ^f8 gs c cycle ResistFocus')
    send_command('bind ^f9 gs c cycle IdleMode')
    send_command('bind ^f10 gs c cycle OffenseMode')
    send_command('bind ^f11 gs c cycle WeaponskillMode')
    send_command('bind ^f12 gs c cycle MovementMode')

    --  Make sure the box transparency doesn't get darker on Subjob change
    if gearswap_ui_box then
        gearswap_ui_box:hide()
    end
    gearswap_ui_box = texts.new(get_ui_config())
    display_ui()
end


function user_unload()
    send_command('unbind ^f8')
    send_command('unbind ^f9')
    send_command('unbind ^f10')
    send_command('unbind ^f11')
    send_command('unbind ^f12')
    gearswap_ui_box:hide()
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
    gearswap_ui_box:hide()
    -- if state.ScreenRes.current ~= 'off' then
        gearswap_ui_box = texts.new(get_ui_config())
        display_ui()
    -- end
end

function get_ui_text()
    output = ''

    output = output .. '               ' .. player.name ..': Dragoon\n'
    output = output .. '                                             \n'
    --  Mode states
    output = output .. '(Ctrl + F9)  | Idle Mode        | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.IdleMode.current) .. '\\cr\n'
    output = output .. '(Ctrl + F10) | Offense Mode     | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.OffenseMode.current) .. '\\cr\n'
    output = output .. '(Ctrl + F11) | Weaponskill Mode | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.WeaponskillMode.current) .. '\\cr\n'
    output = output .. '(Ctrl + F12) | Movement Mode    | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.MovementMode.current) .. '\\cr\n'
    output = output .. '(Ctrl + F8)  | Resist Focus     | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.ResistFocus.current) .. '\\cr'

    if #cor_rolls > 0 then
        output = output .. '\n'
        for _,roll in ipairs(cor_rolls) do
            output = output .. '\n'
            local roll_name = rollInfo[roll.id][1] .. ' Roll'
            output = output .. roll_name .. ' \\cs(0,255,128)' .. roll.value .. '\\cr'
        end
    end

    -- output = output .. '             | Ele Weakness     | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.SortieWeakness.current) .. '\\cr\n\n'

    return output
end

function get_ui_config()
    return {
        pos = {
            -- x = 1007,
            -- y = 652
            x = 1721,
            y = 1138
        },
        padding = 8,
        text = {
            font = 'Lucida Console',    --  Mono-spaced font looks much nicer
            size = 10,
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
            alpha = 75     --  Gives a nice transparency level for the background
        },
        flags = {}
    }
end


--  ----------------------------------------------------------------------------------------------------
--  PRECAST
--  ----------------------------------------------------------------------------------------------------
function job_precast(spell, action, spellMap, eventArgs)
    --  Make sure not to use specific weapon skills on certain mobs due to their ws properties
    local target = windower.ffxi.get_mob_by_target('t')
    local target_name = target and target.valid_target and target.name or ''
    if polearm_ws_no_go[spell.english] and polearm_ws_no_go[spell.english]:contains(target_name) then
        cancel_spell()
        eventArgs.cancel = true
        return
    end

    -- check_special_ring_equipped()
    check_debuff_silenced(spell, eventArgs)

    -- add_to_chat(123, spell.type .. ' | ' .. spell.english)

    if spell.english == "Dismiss" and pet.hpp < 100 then -- Cancel Dismiss If Wyvern's HP Is Under 100% --
        cancel_spell()
        add_to_chat(123, spell.english .. ' Canceled: [' .. pet.hpp .. ']')
        eventArgs.handled = true
        return
    end

    local equipSet
    if spell.english == 'Spectral Jig' and buffactive.Sneak then
        cast_delay(0.2)
        send_command('cancel Sneak')
    elseif spell.type == 'Waltz' then
        -- equip(sets.precast.Waltz)
    elseif wyv_breath_spells:contains(spell.english) and pet.isvalid then
        if HB_Mage_SubJob:contains(player.sub_job) then
            equip(sets.Pet.HealingBreathTrigger)
        elseif HB_DD_SubJob:contains(player.sub_job) and player.hpp < 34 then
            equip(sets.Pet.HealingBreathTrigger)
        end
    elseif spell.type == 'WeaponSkill' then
        if spell.target.distance > 5 then
            eventArgs.cancel = true
            return
        end

        equipSet = sets.precast.WS
        if equipSet[spell.english] then
            equipSet = equipSet[spell.english]
        end

        --  Gotta make sure we use weakness priority
        if target and target.name and nms_wyvern_ele_weakness:contains(target.name) then
            equipSet = set_combine(equipSet, sets.WyvernBreathEfficiency)
        end

    elseif spell.type == 'JobAbility' then
        equipSet = sets.precast.JA
        if equipSet[spell.english] then
            equipSet = equipSet[spell.english]
        end
    elseif spell.type == 'PetCommand' then
        equipSet = sets.Pet
        if equipSet[spell.english] then
            equipSet = equipSet[spell.english]
        end
    elseif spell.action_type == 'Magic' then
        equipSet = sets.precast.FC
    end

    equip(equipSet)
end

--  ----------------------------------------------------------------------------------------------------
--  MIDCAST
--  ----------------------------------------------------------------------------------------------------
function job_post_midcast(spell, action, spellMap, eventArgs)
    -- add_to_chat(123, spell.action_type .. ' | ' .. spell.english)
    if spell.type == 'Trust' then
        return
    end

    if spell.action_type == 'Magic' and pet.isvalid then
        if HB_Mage_SubJob:contains(player.sub_job) then
            equip(sets.Pet.HealingBreathTrigger)
        elseif HB_DD_SubJob:contains(player.sub_job) and player.hpp < 34 then
            equip(sets.Pet.HealingBreathTrigger)
        end
    end
end

function job_pet_midcast(spell, action)
    local equipSet = sets.Pet
    if spell.name:startswith('Healing Breath') or spell.name == 'Restoring Breath' then
        equip(sets.Pet["Restoring Breath"])
    elseif wyv_elem_breath:contains(spell.english) then
        equip(sets.midcast.ElementalBreath)
    end
end

function job_aftercast(spell, action, spellMap, eventArgs)
    -- if (pet.hpp ~= nil and pet.hpp < 70) then
    --     idleSet = set_combine(idleSet, sets.PetRegen)
    --     windower.add_to_chat(210, '[!! Notice !!] Pet Regen Equipped')
    -- end
end
--  ----------------------------------------------------------------------------------------------------
--  IDLE
--  ----------------------------------------------------------------------------------------------------
function customize_melee_set(meleeSet)
    if not pet.isvalid then
        meleeSet = set_combine(
            meleeSet,
            sets.TelosEarring
        )
    end

    --  Apply last, so the Resist Focus ear replaces Telos Earring
    local resistSet = sets.ResistFocus and sets.ResistFocus[state.ResistFocus.current]
    if resistSet then
        meleeSet = set_combine(meleeSet, resistSet)
    end

    return apply_mode_grip(meleeSet)
end

--  Grip for the current TP and weapon skill modes.  Engaged and idle sets both use it, so a mode
--  change swaps the grip immediately
function apply_mode_grip(currentSet)
    --  shortcut: Naegling is the only one-handed weapon DRG uses, add others here if that changes
    if player.equipment.main == 'Naegling' then
        currentSet = set_combine(currentSet, {})    --  Copy, so the original set keeps its grip
        currentSet.sub = nil
        return currentSet
    end

    local engagedSet = sets.engaged[state.OffenseMode.current]
    if state.WeaponskillMode.current == 'HighBuff' and sets.HighBuffGrip then
        return set_combine(currentSet, sets.HighBuffGrip)
    elseif engagedSet and engagedSet.sub then
        return set_combine(currentSet, { sub = engagedSet.sub })
    end

    return currentSet
end

--  ----------------------------------------------------------------------------------------------------
--  IDLE
--  ----------------------------------------------------------------------------------------------------
function customize_idle_set()
    --  If the mode has no set, use the base idle set. Do not return nil,
    --  because equip(nil) does not change gear (e.g. movement legs stay on)
    local idleSet = sets.idle[state.IdleMode.current] or sets.idle

    --  Subjob with MP, give it some refresh
    if DRG_MP_SubJob:contains(player.sub_job) and player.mpp < 50 then
        idleSet = set_combine(idleSet, sets.Refresh)

        --  We're in a ToAU Assault or Salvage zone, give a bit of extra idle refresh
        if zones_toau_ring:contains(world.area) then
            idleSet = set_combine(idleSet, sets.RefreshToAU)
        end
    end

    if buffactive["Sneak"] or buffactive["Invisible"] or areas.Cities:contains(world.area) or state.MovementMode.current == 'Fast' then
        idleSet = set_combine(idleSet, sets.Movement)
    end

    if (pet.hpp ~= nil and pet.hpp < 70) then
        idleSet = set_combine(idleSet, sets.PetRegen)
        windower.add_to_chat(210, '[!! Notice !!] Pet Regen Equipped')
    end

    if hasEleven() and sets.RollersRing then
        idleSet = set_combine(idleSet, sets.RollersRing)
    end

    return apply_mode_grip(idleSet)
end

--  ----------------------------------------------------------------------------------------------------
--  Checks before equipping new gear
--  ----------------------------------------------------------------------------------------------------
function job_handle_equipping_gear(playerStatus, eventArgs)
    reset_ui()
end

--  ----------------------------------------------------------------------------------------------------
--  STATUS CHANGE
--  ----------------------------------------------------------------------------------------------------
function user_status_change(newStatus, oldStatus)
    if newStatus == "Engaged" and oldStatus ~= "Engaged" then
        -- print(player.sub_job)
        if player.sub_job == 'SAM' and not buffactive["Hasso"] then
            send_command('input /ja Hasso <me>')
        end
    end
end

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
--  STATE CHANGE
--  ----------------------------------------------------------------------------------------------------
--  For overriding state change behaviour.  e.g. state.IdleMode
-- function job_state_change(stateField, newValue, oldValue)
-- end

--  ----------------------------------------------------------------------------------------------------
--  JOB BUFF CHANGE
--  ----------------------------------------------------------------------------------------------------
--  Job specific ability changes, mostly here to handy Sublimation
function job_buff_change(buff, gain, eventArgs)
    if (buff == "Sneak" or buff == "Invisible") then
        if gain then
            equip(sets.movement)
        else
            equip(customize_idle_set())
        end

    elseif ends_with_ignore_case(buff, 'roll') then

        -- print('Roll Update: ' .. buff)
        if not gain then
            remove_roll(buff)
        end

        if player.status == 'Idle' then
            customize_idle_set()
        end

    elseif player.sub_job == 'SAM' and buff == "Hasso" and not gain then
        if player.status == 'Engaged' then
            send_command('input /ja Hasso <me>')
        end
    end
end

--  ----------------------------------------------------------------------------------------------------
--  JOB SELF COMMAND / CUSTOM COMMANDS
--  ----------------------------------------------------------------------------------------------------
function job_self_command(cmdParams, eventArgs)
    local param = cmdParams[1]:lower()

    if (param == 'uniquews' and polearm_ws[player.equipment.main]) then
        -- /con gs c uniquews
        local doWeaponskill = 'input /ws "' .. polearm_ws[player.equipment.main] .. '" <t>'
        -- print(player.equipment.main)
        -- print(polearm_ws[player.equipment.main])
        send_command(doWeaponskill)
    end
end

--  ----------------------------------------------------------------------------------------------------
--  SELECT MACRO BOOK
--  ----------------------------------------------------------------------------------------------------
--  Mote-Include calls user_setup() and then this function when the subjob changes.
--  user_setup() resets the mode options to the Lib defaults (e.g. IdleMode 'Normal'),
--  which do not match the set names in the player file. Load the player modes again.
function job_sub_job_change(newSubjob, oldSubjob)
    if repopulate_gear_sets then
        repopulate_gear_sets()
    end
    reset_ui()
end

function select_default_macro_book()
    if HB_Mage_SubJob:contains(player.sub_job) then
        set_macro_page(1, 6)
    else
        set_macro_page(2, 6)
    end

    send_command('wait 2; input /lockstyleset 008')
end

--  ----------------------------------------------------------------------------------------------------
--                      User defined functions
--  ----------------------------------------------------------------------------------------------------
windower.register_event('zone change',
    function()
        equip(customize_idle_set())
    end
)


function ends_with_ignore_case(str, suffix)
    return str:sub(-#suffix):lower() == suffix:lower()
end


function add_roll(buffId, roll_value)
    local found = false

    -- Check for existing roll and update
    for _, roll in ipairs(cor_rolls) do
        if roll.id == buffId then
            roll.value = roll_value
            found = true
            break  -- stop loop once found
        end
    end

    -- If it wasn't found, insert as a new roll
    if not found then
        table.insert(cor_rolls, {
            id = buffId,
            name = rollInfo[buffId][1], -- store name for easy lookup
            value = roll_value
        })
    end

    -- Always update the UI once
    reset_ui()
end


function remove_roll(buff)
    for i, roll in ipairs(cor_rolls) do
        if roll.name .. ' Roll' == buff then
            table.remove(cor_rolls, i)
            reset_ui()
            return
        end
    end
end


function hasEleven()
    for _, roll in ipairs(cor_rolls) do
        if roll.value == 11 then
            return true
        end
    end
    return false
end

windower.register_event('action', function(act)
    local rollInfoTemp = {
        -- This goes 1-11 boost, Bust effect, Effect, Lucky, Unlucky, +1 Phantom Roll Effect, Job Bonus, Bonus Equipment and Effect,
        ['Allies\''] =      {6,7,17,9,11,13,15,17,17,5,17,'?','% Skillchain Damage',3,10, 1,{nil,0},{6,11120, 27084, 27085, 5}},                      -- Needs Eval
        ['Avenger\'s'] =    {'?','?','?','?','?','?','?','?','?','?','?','?',' Counter Rate',4,8, 0,{nil,0}},
        ['Beast'] =         {64,80,96,256,112,128,160,32,176,192,320,'0','% Pet: Attack Bonus',4,8, 32,{'bst',100}},                                  -- /1024 Confirmed
        ['Blitzer\'s'] =    {2,3.4,4.5,11.3,5.3,6.4,7.2,8.3,1.5,10.2,12.1,'-3','% Attack delay reduction',4,9, 1,{nil,0},{4,11080, 26772, 26773, 5}}, -- Limited Testing for Bust, Needs more data for sure probably /1024
        ['Bolter\'s'] =     {0.3,0.3,0.8,0.4,0.4,0.5,0.5,0.6,0.2,0.7,1.0,'0','% Movement Speed',3,9, 0.2,{nil,0}},
        ['Caster\'s'] =     {6,15,7,8,9,10,5,11,12,13,20,'-10','% Fast Cast',2,7, 3,{nil,0},{7, 11140, 27269, 27269, 10}},
        ['Chaos'] =         {64,80,96,256,112,128,160,32,176,192,320,"-9.76",'% Attack!', 4,8, 32,{'drk',100}},                                       -- /1024 Confirmed
        ['Choral'] =        {8,42,11,15,19,4,23,27,31,35,50,'+25','- Spell Interruption Rate',2,6, 4,{'brd',25}},                                     -- SE listed Values and hell if I'm testing this
        ['Companion\'s'] =  {{4,20},{20,50},{6,20},{8,20},{10,30},{12,30},{14,30},{16,40},{18,40},{3,10},{25,60},'0',' Pet: Regen/Regain',2,10, {2,5},{nil,0}},
        ['Corsair\'s'] =    {10, 11, 11, 12, 20, 13, 15, 16, 8, 17, 24,'-6','% Experience Bonus',5,9, 2,{'cor',5}},                                   -- Needs Eval on Bust/Job Bonus
        ['Courser\'s'] =    {'?','?','?','?','?','?','?','?','?','?','?','?',' Snapshot',3,9, 0,{nil,0}},                                             -- 11160, 27443, 27444
        ['Dancer\'s'] =     {3,4,12,5,6,7,1,8,9,10,16,'-4',' Regen',3,7, 2,{'dnc',4}},                                                                -- Confirmed
        ['Drachen'] =       {10,13,15,40,18,20,25,5,28,30,50,'0',' Pet: Accuracy Bonus',4,8, 5,{'drg',15}},                                           -- Confirmed
        ['Evoker\'s'] =     {1,1,1,1,3,2,2,2,1,3,4,'-1',' Refresh!',5,9, 1,{'smn',1}},                                                                -- Confirmed
        ['Fighter\'s'] =    {2,2,3,4,12,5,6,7,1,9,18,'-4','% Double-Attack!',5,9, 1,{'war',5}},
        ['Gallant\'s'] =    {48,60,200,72,88,104,32,120,140,160,240,'-11.72','% Defense Bonus',3,7, 24,{'pld',120}},                                  -- /1024 Confirmed
        ['Healer\'s'] =     {3,4,12,5,6,7,1,8,9,10,16,'-4','% Cure Potency Received',3,7, 1,{'whm',4}},                                               -- Confirmed
        ['Hunter\'s'] =     {10,13,15,40,18,20,25,5,28,30,50,'-15',' Accuracy Bonus',4,8, 5,{'rng',15}},                                              -- Confirmed
        ['Magus\'s'] =      {5,20,6,8,9,3,10,13,14,15,25,'-8',' Magic Defense Bonus',2,6, 2,{'blu',8}},
        ['Miser\'s'] =      {30,50,70,90,200,110,20,130,150,170,250,'0',' Save TP',5,7, 15,{nil,0}},
        ['Monk\'s'] =       {8,10,32,12,14,15,4,20,22,24,40,'-?',' Subtle Blow', 3,7, 4,{'mnk',10}},
        ['Naturalist\'s'] = {6,7,15,8,9,10,5,11,12,13,20,'-5','% Enhancing Magic Duration',3,7, 1,{'geo',5}},                                         -- Confirmed
        ['Ninja'] =         {10,13,15,40,18,20,25,5,28,30,50,'-15',' Evasion Bonus',4,8, 5,{'nin',15}},                                               -- Confirmed
        ['Puppet'] =        {5,8,35,11,14,18,2,22,26,30,40,'-8',' Pet: MAB/MAcc',3,7, 3,{'pup',12}},
        ['Rogue\'s'] =      {2,2,3,4,12,5,6,6,1,8,14,'-6','% Critical Hit Rate!',5,9, 1,{'thf',5}},
        ['Runeist\'s'] =    {10,13,15,40,18,20,25,5,28,30,50,'-15',' Magic Evasion Bonus',4,8, 5,{'run',15}},                                               -- Needs Eval
        ['Samurai'] =       {8,32,10,12,14,4,16,20,22,24,40,'-10',' Store TP Bonus',2,6, 4,{'sam',10}},                                               -- Confirmed 1(Was bad),2,3,4,5,6,7,8,11 (I Wing Test)
        ['Scholar\'s'] =    {2,10,3,4,4,1,5,6,7,7,12,'-3','% Conserve MP',2,6, 1,{'sch',3}},                                                          --Needs Eval Source ATM: JP Wiki
        ['Tactician\'s'] =  {10,10,10,10,30,10,10,0,20,20,40,'-10',' Regain',5,8, 2,{nil,0},{5, 11100, 26930, 26931, 10}},                            -- Confirmed
        ['Warlock\'s'] =    {10,13,15,40,18,20,25,5,28,30,50,'-15',' Magic Accuracy Bonus',4,8, 5,{'rdm',15}}, --
        ['Wizard\'s'] =     {4,6,8,10,25,12,14,17,2,20,30, "-10",' MAB',5,9, 2,{'blm',10}},
    }

    rollInfo = {}
    for key, val in pairs(rollInfoTemp) do
        rollInfo[res.job_abilities:with('english', key .. ' Roll').id] = {key, unpack(val)}
    end

    if act.category == 6 and table.containskey(rollInfo, act.param) then
        local rollId = act.param
        local rollNum = act.targets[1].actions[1].param
        local rollName = rollInfo[rollId][1]

        -- anonymous function that checks if the player.id is in the targets without wrapping it in another layer of for loops.
        if
            function(act)
                for i = 1, #act.targets do
                    if act.targets[i].id == player.id then
                        return true
                    end
                end
                return false
            end(act)
        then
            -- print('Adding:' .. rollName .. ' | ' .. rollNum)
            add_roll(rollId, rollNum)
        end
    end
end)

--  ----------------------------------------------------------------------------------------------------
--  AUTOMATIC STATE SETTING
--  ----------------------------------------------------------------------------------------------------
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

function set_modes_idle(idleSets)
    state.IdleMode:options(
        unpack(get_set_modes(idleSets))
    )
end

function set_modes_engaged(engagedSets)
    state.OffenseMode:options(
        unpack(get_set_modes(engagedSets))
    )
end
