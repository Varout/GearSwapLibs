--  Varrout GitHub: https://github.com/Varout/GearSwapLibs
res = res or require('resources')

local all_gear_slots = {
    "main", "sub",   "range",     "ammo",
    "head", "neck",  "left_ear",  "right_ear",
    "body", "hands", "left_ring", "right_ring",
    "back", "waist", "legs",      "feet",
}

local unique_ws = {
    --  Prime WS
    ['Helheim']         = 'Fimbulvetr',     --  Great Sword
    ['Foenaria']        = 'Origin',         --  Scythe
    --  Relic WS
    ['Ragnarok']        = 'Scourge',        --  Great Sword
    ['Apocalypse']      = 'Catastrophe',    --  Scythe
    --  Empyrean / Aeonic WS
    ['Caladbolg']       = 'Torcleaver',     --  Great Sword
    ['Anguta']          = 'Entropy',        --  Scythe
    --  Other
    ['Naegling']        = 'Savage Blade',   --  Sword
    ['Dolichenus']      = 'Decimation',     --  Axe
    ['Lycurgos']        = 'Steel Cyclone',  --  Great Axe
    ['Ullr']            = 'Empyreal Arrow', --  Bow
    ['Loxotic Mace +1'] = 'Judgment'        --  Club
}

--  Weaponskill Mode 'Auto': use HighBuff when at least this many attack buffs are active
local attack_buffs = {'Chaos Roll', 'Attack Boost', 'Minuet', 'Berserk', 'Last Resort'}
local high_buff_threshold = 2

--  Fencer: one-handed weapon skills (res skill ids).  Off-hand may be empty or a shield.
local one_handed_skills = S{2, 3, 5, 11}   --  Dagger, Sword, Axe, Club

--  Elemental weapon skills that benefit from an elemental obi
local magic_ws = S{
    'Infernal Scythe', 'Shadow of Death', 'Dark Harvest',  --  Scythe
    'Sanguine Blade', 'Red Lotus Blade', 'Burning Blade',  --  Sword
    'Herculean Slash', 'Frostbite', 'Freezebite',          --  Great Sword
}

--  Scarlet Delirium: both phases have the same buff name, so check the id.
--  479 = waiting for the next hit (wear sets.buff['Scarlet Delirium']), 480 = damage boost
local SCARLET_DELIRIUM_CHARGE_ID = 479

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

    --  Make sure all equipment can be changed/updated
    enable(all_gear_slots)
end

--  ----------------------------------------------------------------------------------------------------
--  User and job setup
--  ----------------------------------------------------------------------------------------------------
function user_setup()
    state.MovementMode = M{['description'] = 'Movement Mode'}
    state.Schere       = M(true, 'Schere Earring')     --  Off: swap gear.SchereAlt in for gear.Schere (saves MP)
    state.VimTorque    = M(true, 'Vim Torque')         --  Off: swap gear.VimTorqueAlt in for gear.VimTorque (saves HP)

    --  On: equip sets.Ranged (if defined), then lock range and ammo so no set can swap them out.
    --  user_setup() runs again on sub job change, so keep the current value to stay in step with the locked slots.
    state.RangeLock    = state.RangeLock or M(false, 'Range Lock')

    --  Default states for automatic gear selection, needs to be defined for Mote-Include to run autonomously
    state.IdleMode:options('DmgTaken', 'MagicEvasion')
    state.OffenseMode:options('GlassCannon', 'Turtle', 'Fencer', 'SubtleBlow')
    state.WeaponskillMode:options('Auto', 'Normal', 'HighBuff')
    state.MovementMode:options('Normal', 'Fast')

    --  Which macro book to default to when changing jobs
    select_default_macro_book()

    --  Keybinds (! = ALT / @ = WIN / ^ = CTRL)
    send_command('bind ^f9 gs c cycle IdleMode')
    send_command('bind ^f10 gs c cycle OffenseMode')
    send_command('bind ^f11 gs c cycle WeaponskillMode')
    send_command('bind ^f12 gs c cycle MovementMode')
    send_command('bind ^` gs c toggle Schere')                  --  Ctrl + `: Toggle Schere Earring
    send_command('bind !` gs c toggle VimTorque')               --  Alt + `: Toggle Vim Torque
    send_command('bind !f9 gs c toggle RangeLock')              --  Alt + F9: Toggle Range Lock

    --  Make sure the box transparency doesn't get darker on Subjob change
    if gearswap_ui_box then
        gearswap_ui_box:hide()
    end
    gearswap_ui_box = texts.new(get_ui_config())
    display_ui()

    --  Mote runs init_gear_sets() after user_setup(), so gear.Schere / gear.SchereAlt don't exist for
    --  the first draw.  Redraw once the gear sets have loaded.
    send_command('wait 1; gs c refreshui')
end


function user_unload()
    send_command('unbind ^f9')
    send_command('unbind ^f10')
    send_command('unbind ^f11')
    send_command('unbind ^f12')
    send_command('unbind ^`')
    send_command('unbind !`')
    send_command('unbind !f9')

    enable(all_gear_slots)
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

    output = output .. '               ' .. player.name ..': Dark Knight\n'
    output = output .. '                                              \n'
    --  Mode states
    output = output .. '(Ctrl + F9)  | Idle Mode        | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.IdleMode.current) .. '\\cr\n'
    output = output .. '(Ctrl + F10) | Offense Mode     | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.OffenseMode.current) .. '\\cr\n'
    output = output .. '(Ctrl + F11) | Weaponskill Mode | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.WeaponskillMode.current) .. '\\cr\n'
    output = output .. '(Ctrl + F12) | Movement Mode    | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.MovementMode.current) .. '\\cr\n'
    output = output .. '(Alt + F9)   | Range Lock       | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.RangeLock.current) .. '\\cr'
    if gear.Schere and gear.SchereAlt then
        output = output .. '\n(Ctrl + `)   | Schere Earring   | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.Schere.current) .. '\\cr'
    end
    if gear.VimTorque and gear.VimTorqueAlt then
        output = output .. '\n(Alt + `)    | Vim Torque       | \\cs(0,255,128)' .. capitaliseLeadingLetter(state.VimTorque.current) .. '\\cr'
    end

    if #cor_rolls > 0 then
        output = output .. '\n'
        for _,roll in ipairs(cor_rolls) do
            output = output .. '\n'
            local roll_name = rollInfo[roll.id][1] .. ' Roll'
            output = output .. roll_name .. ' \\cs(0,255,128)' .. roll.value .. '\\cr'
        end
    end

    return output
end

function get_ui_config()
    return {
        pos = {
            -- x = 1007,
            -- y = 652
            x = 1725,
            y = 1152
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
    -- add_to_chat(123, spell.type .. ' | ' .. spell.english)

    -- check_special_ring_equipped()
    check_debuff_silenced(spell, eventArgs)

    --  Make sure not to use specific weapon skills on certain mobs due to their ws properties
    local target = windower.ffxi.get_mob_by_target('t')

    local equipSet
    if player.sub_job == 'DNC' then
        if spell.english == 'Spectral Jig' and buffactive['Sneak'] then
            cast_delay(0.2)
            send_command('cancel Sneak')
        elseif spell.type == 'Waltz' and sets.precast.Waltz then
            equipSet = sets.precast.Waltz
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

    elseif spell.type == 'JobAbility' then
        equipSet = sets.precast.JA
        if equipSet[spell.english] then
            equipSet = equipSet[spell.english]
        end
    elseif spell.action_type == 'Magic' then
        equipSet = sets.precast.FC
    end

    equip(equipSet)
end

function job_post_precast(spell, action, spellMap, eventArgs)
    if spell.type == 'WeaponSkill' then
        if magic_ws:contains(spell.english) then
            equip_obi_if_worthwhile(spell)
        end

        local wsSet = get_ws_set(spell, spellMap)

        local swap = get_schere_swap(wsSet)
        if swap then
            equip(swap)
        end

        swap = get_vim_torque_swap(wsSet)
        if swap then
            equip(swap)
        end
    end
end

--  The WS set Mote picks: sets.precast.WS[<ws name>] (or the base), then [<ws mode>]
function get_ws_set(spell, spellMap)
    local wsSet = sets.precast.WS[spell.english] or sets.precast.WS
    local mode = get_custom_wsmode(spell, spellMap, state.WeaponskillMode.current) or state.WeaponskillMode.current

    return wsSet[mode] or wsSet
end

--  Schere Earring costs MP per hit.  When toggled off, returns { <ear slot> = gear.SchereAlt } for
--  whichever ear the given set puts it in, otherwise nil.
function get_schere_swap(equipSet)
    if state.Schere.value or not gear.Schere or not gear.SchereAlt or not equipSet then
        return nil
    end

    local schere_name = type(gear.Schere) == 'table' and gear.Schere.name or gear.Schere

    for _, slot in ipairs({'left_ear', 'right_ear', 'ear1', 'ear2'}) do
        local item = equipSet[slot]
        local item_name = type(item) == 'table' and item.name or item
        if item_name == schere_name then
            return { [slot] = gear.SchereAlt }
        end
    end

    return nil
end

--  Vim Torque drains HP.  When toggled off, returns { neck = gear.VimTorqueAlt } if the given set
--  uses gear.VimTorque, otherwise nil.
function get_vim_torque_swap(equipSet)
    if state.VimTorque.value or not gear.VimTorque or not gear.VimTorqueAlt or not equipSet then
        return nil
    end

    local vim_name = type(gear.VimTorque) == 'table' and gear.VimTorque.name or gear.VimTorque
    local item = equipSet.neck
    local item_name = type(item) == 'table' and item.name or item

    if item_name == vim_name then
        return { neck = gear.VimTorqueAlt }
    end

    return nil
end

--  Mote hook: called when choosing the weaponskill set. Only acts when WeaponskillMode is 'Auto'.
function get_custom_wsmode(spell, spellMap, ws_mode)
    if state.WeaponskillMode.current ~= 'Auto' then
        return
    end

    local count = 0
    for _, buff in ipairs(attack_buffs) do
        if buffactive[buff] then
            count = count + 1
        end
    end

    return (count >= high_buff_threshold) and 'HighBuff' or 'Normal'
end

--  ----------------------------------------------------------------------------------------------------
--  MIDCAST
--  ----------------------------------------------------------------------------------------------------
function job_post_midcast(spell, action, spellMap, eventArgs)
    -- add_to_chat(123, spell.action_type .. ' | ' .. spell.english)
    if spell.type == 'Trust' then
        return
    end

    if spellMap == 'Drain' or spellMap == 'Aspir' or spell.skill == 'Elemental Magic' then
        equip_obi_if_worthwhile(spell)
    end
end

function job_aftercast(spell, action, spellMap, eventArgs)

end
--  ----------------------------------------------------------------------------------------------------
--  IDLE
--  ----------------------------------------------------------------------------------------------------
--  GlassCannon automatically becomes Fencer when /WAR with a one-handed weapon and an empty or shield off-hand.
--  Turtle is never overridden.  Fencer can still be selected manually.
function customize_melee_set(meleeSet)
    if state.OffenseMode.current == 'GlassCannon' and is_fencer() and sets.engaged['Fencer'] then
        meleeSet = sets.engaged['Fencer']
    end

    local swap = get_schere_swap(meleeSet)
    if swap then
        meleeSet = set_combine(meleeSet, swap)
    end

    swap = get_vim_torque_swap(meleeSet)
    if swap then
        meleeSet = set_combine(meleeSet, swap)
    end

    meleeSet = apply_scarlet_delirium(meleeSet)

    return meleeSet
end

--  While Scarlet Delirium waits for the next hit, put sets.buff['Scarlet Delirium'] on top of the given set
function apply_scarlet_delirium(equipSet)
    if is_scarlet_delirium_charging() and sets.buff and sets.buff['Scarlet Delirium'] then
        return set_combine(equipSet, sets.buff['Scarlet Delirium'])
    end

    return equipSet
end

function is_scarlet_delirium_charging()
    for _, id in pairs(player.buffs or {}) do
        if id == SCARLET_DELIRIUM_CHARGE_ID then
            return true
        end
    end

    return false
end

--  Fencer (/WAR trait): one-handed main, with nothing or a shield in the off-hand.
--  A grip can't go with a one-handed main, so the only off-hand that breaks Fencer is a second weapon.
function is_fencer()
    if player.sub_job ~= 'WAR' then
        return false
    end

    local main = player.equipment.main
    if not main or main == 'empty' then
        return false
    end

    local main_item = res.items:with('en', main)
    if not main_item or not one_handed_skills:contains(main_item.skill) then
        return false
    end

    local sub = player.equipment.sub
    if not sub or sub == 'empty' then
        return true
    end

    local sub_item = res.items:with('en', sub)
    return not (sub_item and one_handed_skills:contains(sub_item.skill))
end

--  ----------------------------------------------------------------------------------------------------
--  IDLE
--  ----------------------------------------------------------------------------------------------------
function customize_idle_set()
    local idleSet = sets.idle[state.IdleMode.current]

    if buffactive["Sneak"] or buffactive["Invisible"] or areas.Cities:contains(world.area) or state.MovementMode.current == 'Fast' then
        idleSet = set_combine(idleSet, sets.Movement)
    end

    if hasEleven() and sets.RollersRing then
        idleSet = set_combine(idleSet, sets.RollersRing)
    end

    idleSet = apply_scarlet_delirium(idleSet)

    return idleSet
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

end


--  ----------------------------------------------------------------------------------------------------
--  STATE CHANGE
--  ----------------------------------------------------------------------------------------------------
--  For overriding state change behaviour.  e.g. state.IdleMode
function job_state_change(stateField, newValue, oldValue)
    if stateField == 'Range Lock' then
        if newValue then
            --  Equip before locking: equip() ignores locked slots
            if sets.Ranged then
                equip(sets.Ranged)
            end
            disable('range', 'ammo')
        else
            --  Mote re-equips the current set after this, which puts the normal ammo back
            enable('range', 'ammo')
        end
    end
end

--  ----------------------------------------------------------------------------------------------------
--  JOB BUFF CHANGE
--  ----------------------------------------------------------------------------------------------------
--  Job specific ability changes, mostly here to handy Sublimation
function job_buff_change(buff, gain, eventArgs)
    if (buff == "Sneak" or buff == "Invisible") then
        if gain then
            equip(sets.Movement)
        else
            equip(customize_idle_set())
        end

    elseif buff:lower() == 'doom' then
        if gain then
            if sets.buff and sets.buff.Doom then
                equip(sets.buff.Doom)
            end
            disable('neck', 'ring1', 'ring2', 'waist')
        else
            enable('neck', 'ring1', 'ring2', 'waist')
            handle_equipping_gear(player.status)
        end

    elseif buff == 'Scarlet Delirium' then
        --  Fires for both phases (479 then 480).  Wait so player.buffs has the new id, then re-equip
        send_command('wait 0.3; gs c update')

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

    if (param == 'uniquews' and unique_ws[player.equipment.main]) then
        -- /con gs c uniquews
        local doWeaponskill = 'input /ws "' .. unique_ws[player.equipment.main] .. '" <t>'
        -- print(player.equipment.main)
        -- print(unique_ws[player.equipment.main])
        send_command(doWeaponskill)
    elseif param == 'refreshui' then
        -- /con gs c refreshui
        reset_ui()
        eventArgs.handled = true
    end
end

--  ----------------------------------------------------------------------------------------------------
--  SUB JOB CHANGE
--  ----------------------------------------------------------------------------------------------------
-- function sub_job_change(newSubjob, oldSubjob)
-- end


--  ----------------------------------------------------------------------------------------------------
--                      User defined functions
--  ----------------------------------------------------------------------------------------------------
windower.register_event('zone change',
    function()
        equip(customize_idle_set())
    end
)


--  Net day/weather bonus (%) for an element when an elemental obi forces it to always apply.
--  Weather: single +10% / double +25%.  Day: +10%.  Opposing day/weather subtracts the same amount.
--  e.g. single Dark weather on Lightsday = 0 (not worth it), double Dark weather on Lightsday = +15.
function get_day_weather_bonus(element)
    local bonus = 0

    local intensity = get_weather_intensity()
    local weather_value = (intensity == 2 and 25) or (intensity == 1 and 10) or 0
    if world.weather_element == element then
        bonus = bonus + weather_value
    elseif elements.weak_to[world.weather_element] == element then
        bonus = bonus - weather_value
    end

    if world.day_element == element then
        bonus = bonus + 10
    elseif elements.weak_to[world.day_element] == element then
        bonus = bonus - 10
    end

    return bonus
end

--  Equips sets.Obi (defined in the player file) only when the net bonus is positive
function equip_obi_if_worthwhile(spell)
    if sets.Obi and spell.element and get_day_weather_bonus(spell.element) > 0 then
        equip(sets.Obi)
    end
end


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
        -- Okay, this goes 1-11 boost, Bust effect, Effect, Lucky, Unlucky, +1 Phantom Roll Effect, Job Bonus, Bonus Equipment and Effect,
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

function check_debuff_silenced(spell, eventArgs)
    -- add_to_chat(060, spell.type .. ' | ' .. spell.action_type)
    if spell.action_type == 'Magic' and buffactive['Silence'] then
        -- If silenced, use what's available to remove it
        cancel_spell()
        remove_silence()
    end
end

function capitaliseLeadingLetter(str)
    return str:gsub("^%l", string.upper)
end