--  Thief library.  The gear sets are in <PlayerName>_THF.lua.
--
--  Sets that this library uses (all optional, except sets.TreasureHunter):
--      sets.idle
--      sets.engaged, sets.engaged['Acc']             Offense Mode
--      sets.precast.WS, sets.precast.WS['<WS name>']
--      sets.precast.JA['<ability name>']
--      sets.defense.PDT, sets.defense.MDT            Defense Mode
--      sets.TreasureHunter                           Treasure Mode (see Mote-TreasureHunter.lua)
--      sets.buff['Sneak Attack'], sets.buff['Trick Attack']
--                                                    Go on top of the engaged set while the buff is active

--  Actions that use sets.TreasureHunter when Treasure Mode is not 'None'
local th_abilities = S{'Provoke', 'Quickstep', 'Box Step', 'Stutter Step',
    'Animated Flourish', 'Desperate Flourish', 'Violent Flourish', 'Aeolian Edge'}

--  The same actions as action packet IDs, for th_action_check()
local th_ja_ids = S{35, 204}                        --  Provoke, Animated Flourish
local th_unblinkable_ja_ids = S{201, 202, 203, 205, 207}   --  Steps, Desperate / Violent Flourish
local th_ws_ids = S{30}                             --  Aeolian Edge

--  ----------------------------------------------------------------------------------------------------
--  Initialization function for this job file.
--  ----------------------------------------------------------------------------------------------------
function get_sets()
    mote_include_version = 2

    --  Must come before Mote-Include, which runs user_setup() (and so setup_ui()) while it loads
    include('ui_box.lua')

    -- Load and initialize the include file.
    include('Mote-Include.lua')
end

--  ----------------------------------------------------------------------------------------------------
--  Setup vars that are user-independent.  state.Buff vars initialized here will automatically be tracked
--  ----------------------------------------------------------------------------------------------------
function job_setup()
    include('Mote-TreasureHunter')
    include('common_lists.lua')
    include('common_functions.lua')

    state.Buff['Sneak Attack'] = buffactive['Sneak Attack'] or false
    state.Buff['Trick Attack'] = buffactive['Trick Attack'] or false

    --  Make sure all equipment can be changed/updated
    equipment_unlock_all()
end

--  ----------------------------------------------------------------------------------------------------
--  User and job setup
--  ----------------------------------------------------------------------------------------------------
function user_setup()
    state.OffenseMode:options('Normal', 'Acc')

    --  Which macro book to default to when changing jobs
    select_default_macro_book()

    --  Mote runs user_setup() again on subjob change, so keep the current selection
    state.ScreenRes = state.ScreenRes or M{['description'] = 'UI Screen Resolution', '2460', '1820', 'off'}

    ui_box_positions = {
        ['2460'] = { x = 1725, y = 1152 },      --  FFXI Resolution: 2460 x 1300
        ['1820'] = { x = 1030, y = 667 },       --  FFXI Resolution: 1820 x 920
    }

    --  Windows Key + Z: move the UI, or turn it off.  The other keys are bound in setup_ui()
    send_command('bind @z gs c cycle ScreenRes')

    setup_ui()
end

function user_unload()
    send_command('unbind @z')
    ui_box.unload()             --  Hides the box and unbinds its keys

    equipment_unlock_all()
end

--  ----------------------------------------------------------------------------------------------------
--  UI BOX (see UI_Box.lua)
--  ----------------------------------------------------------------------------------------------------
--  Builds the box and binds its keys (^ = CTRL).  Safe to call again: ui_box.setup removes the previous box and binds.
function setup_ui()
    local screen_res = state.ScreenRes.current

    ui_box.setup({
        bind_keys = true,
        visible   = screen_res ~= 'off',
        pos       = ui_box_positions[screen_res],
        states = {
            {key = '^f10', state = 'OffenseMode',  label = 'Offense Mode'},     --  Normal, Acc
            {key = '^f11', state = 'DefenseMode',  label = 'Defense Mode'},     --  None, Physical, Magical (sets.defense)
            {key = '^=',   state = 'TreasureMode', label = 'Treasure Mode'},    --  None, Tag (default), SATA, Fulltime
        },
    })
end

--  Mote-TreasureHunter.lua replaces this function, and calls this version after its own
function job_state_change(stateField, newValue, oldValue)
    if stateField == 'UI Screen Resolution' then
        setup_ui()
    end
end

--  ----------------------------------------------------------------------------------------------------
--  PRECAST
--  ----------------------------------------------------------------------------------------------------
function job_precast(spell, action, spellMap, eventArgs)
    check_debuff_silenced(spell, eventArgs)
end

function job_post_precast(spell, action, spellMap, eventArgs)
    local is_sata_or_ws = spell.type == 'WeaponSkill' or spell.english == 'Sneak Attack' or spell.english == 'Trick Attack'

    if (state.TreasureMode.value ~= 'None' and th_abilities:contains(spell.english)) or
        (is_sata_or_ws and use_th_gear()) then
        equip(sets.TreasureHunter)
    end
end

--  ----------------------------------------------------------------------------------------------------
--  ENGAGED
--  ----------------------------------------------------------------------------------------------------
function customize_melee_set(meleeSet)
    for _, buff in ipairs({'Trick Attack', 'Sneak Attack'}) do
        if state.Buff[buff] and sets.buff[buff] then
            meleeSet = set_combine(meleeSet, sets.buff[buff])
        end
    end

    if use_th_gear() then
        meleeSet = set_combine(meleeSet, sets.TreasureHunter)
    end

    return meleeSet
end

--  ----------------------------------------------------------------------------------------------------
--  Checks before equipping new gear
--  ----------------------------------------------------------------------------------------------------
function job_handle_equipping_gear(playerStatus, eventArgs)
    check_special_ring_equipped()
    ui_box.refresh()            --  Runs after each mode change
end

--  ----------------------------------------------------------------------------------------------------
--  JOB BUFF CHANGE
--  ----------------------------------------------------------------------------------------------------
function job_buff_change(buff, gain, eventArgs)
    if state.Buff[buff] ~= nil and not midaction() then
        handle_equipping_gear(player.status)
    end
end

--  ----------------------------------------------------------------------------------------------------
--  TREASURE HUNTER
--  ----------------------------------------------------------------------------------------------------
--  True when Treasure Mode keeps the gear on now.  Mote-TreasureHunter handles 'Tag' (first hit) itself.
function use_th_gear()
    return state.TreasureMode.value == 'Fulltime' or
        (state.TreasureMode.value == 'SATA' and (state.Buff['Sneak Attack'] or state.Buff['Trick Attack']))
end

--  Called by the 'update' self-command
function job_update(cmdParams, eventArgs)
    th_update(cmdParams, eventArgs)
end

--  Called by Mote-TreasureHunter: does this action packet tag the target?
function th_action_check(category, param)
    return (category == 3 and th_ws_ids:contains(param)) or
        (category == 6 and th_ja_ids:contains(param)) or
        (category == 14 and th_unblinkable_ja_ids:contains(param))
end
