-------------------------------------------------------------------------------------------------------------------
-- (Original: Motenten / Modified: Arislan, Varrout)
-- Ranger library.  Based on Lib_COR.lua.
-- The old Arislan version of this file is in Backup/Lib_RNG_arislan.lua
-------------------------------------------------------------------------------------------------------------------
--[[    Custom Features:

        Weapon Sets             Cycle through ranged weapon sets that the player file defines [Win + Q/E]
        Ammo Control            Equips the correct ammo for ranged attacks, physical WS and magical WS.
                                  Stops the action if no ammo is available.  Gives a low ammo warning.
        True Shot               Equips sets.TrueShot when the target is in the True Shot range for the
                                  equipped weapon type (Gun / Xbow / Bow).  Ranges come from DistancePlus.
        Flurry Detection        Reads the action packet to tell Flurry I from Flurry II (automatic)
        Haste Detection         Reads the action packet to tell Haste I from Haste II (automatic).
                                  Use Win + H to set the Haste Mode manually if it is wrong.
        Elemental Obi           Selects Hachirin-no-Obi or Orpheus's Sash for elemental WS (automatic)
        Hover Shot              UI shows if you moved 1 yalm from the last shot (Ready / MOVE / New target),
                                  and an estimate of the stacks.
        Melee WS Ammo Guard     A melee WS set can have ammo.  If that ammo does not fit the ranged weapon
                                  (for example an arrow with a gun), the ammo does not change.
        Custom UI               Custom UI to show shortcuts and states

    Player file requirements (see Varrout_RNG.lua):

        gear.RangedWeapons[<range item name>] = { type = 'Gun' | 'Xbow' | 'Bow', RA = <ammo>, WS = <ammo>, MagicWS = <ammo> }
                                                RA, WS and MagicWS are optional if gear.TPAmmo and gear.WSAmmo have the type.
                                                Optional: distance_plus = 'dp gun' | 'dp xbow' | 'dp bow' (DistancePlus add-on command)
        gear.DoNotShoot                       = S{<ammo name>, ...}   Ammo used only with Unlimited Shot.
                                                The action stops if this ammo would be shot without Unlimited Shot.
        sets.WeaponSet[<set name>]            = { main = ..., sub = ..., range = ... }
        state.WeaponSet:options(<set name>, ...)
        Do NOT put ammo in gear sets.  The library controls the ammo slot.

    Optional sets the library uses if they exist:

        sets.precast.RA['Flurry1'], sets.precast.RA['Flurry2']
        sets.midcast.RA['Accuracy']               (Ranged Mode)
        sets.buff['Double Shot'], sets.buff['Barrage'], sets.buff['Camouflage'], sets.buff['Doom']
        sets.midcast.RA['Aftermath']              (Armageddon / Gandiva AM3: critical hit set)
        sets.TrueShot
        sets.idle['Refresh'], sets.town, sets.movement
        sets.engaged['Ranged']                    (engaged with a weapon set that is not in gear.MeleeWeaponSets)
        gear.MeleeWeaponSets = S{<set name>, ...} (weapon sets that use the normal engaged sets, for example Naegling)
        gear.TPAmmo = { Bow = <ammo>, Xbow = <ammo>, Gun = <ammo> }
                                                  (equipped in idle / engaged when the ammo slot is empty,
                                                   and the RA ammo when the weapon has no RA ammo)
        gear.WSAmmo = { Bow = { Physical = <ammo>, Magic = <ammo>, [<WS name>] = <ammo> }, Xbow = {...}, Gun = {...} }
                                                  (ranged WS ammo for each weapon type.  See get_ws_ammo for the order.)
        gear.Obi, gear.Orpheus                    ({ waist = ... })
--]]

-------------------------------------------------------------------------------------------------------------------
-- Constants
-------------------------------------------------------------------------------------------------------------------
local NORMAL   = 'Normal'
local HYBRID   = 'Hybrid'
local MAGEVA   = 'MagicEvasion'
local ACCURACY = 'Accuracy'
local FAST     = 'Fast'
local HASTE1   = 'Haste I'
local HASTE2   = 'Haste II'

--  Spell IDs (action packet category 4: spell finished)
local SPELL_HASTE    = 57
local SPELL_HASTE2   = 511
local SPELL_FLURRY   = 845
local SPELL_FLURRY2  = 846

--  True Shot sweet spot, in yalms, added to the player and target model sizes.
--  Values copied from addons/DistancePlus/DistancePlus.lua.
--  Add-ons run in their own Lua state, so GearSwap cannot call DistancePlus directly.
local true_shot_ranges = {
    ['Gun']  = { min = 3.0209, max = 4.3189 },
    ['Xbow'] = { min = 5.0007, max = 8.3999 },
    ['Bow']  = { min = 6.02,   max = 9.5199 },
}
local LARGE_TARGET_SIZE   = 1.6   --  DistancePlus adds 0.1 yalms for targets larger than this
local LARGE_TARGET_ADJUST = 0.1

--  Magical WS: use MagicWS ammo, and get the obi check
local magic_ws = S{
    'Trueflight', 'Wildfire',                                   --  Ranged
    'Aeolian Edge', 'Cyclone', 'Gust Slash',                    --  Dagger
    'Burning Blade', 'Red Lotus Blade', 'Seraph Blade',         --  Sword
    'Shining Blade', 'Sanguine Blade',
    'Cloudsplitter',                                            --  Axe
}
--  Hybrid WS: physical ammo, but the magic part gets the obi bonus
local hybrid_ws = S{'Hot Shot', 'Flaming Arrow'}

local ranged_skills = S{'Marksmanship', 'Archery'}

--  Empyrean ranged weapons: the only weapons that use sets.midcast.RA['Aftermath']
local empyrean_ranged_weapons = S{'Armageddon', 'Gandiva'}

--  Job abilities that shoot (and use) ammo.  TODO: check in game that each one uses ammo.
local ammo_abilities = S{'Eagle Eye Shot', 'Shadowbind'}

local bags_for_ammo = {'inventory', 'wardrobe', 'wardrobe2', 'wardrobe3', 'wardrobe4',
                       'wardrobe5', 'wardrobe6', 'wardrobe7', 'wardrobe8'}

--  Item skill IDs (resources)
local SKILL_ARCHERY      = 25
local SKILL_MARKSMANSHIP = 26

--[[
    Hover Shot (from BG-Wiki):
      +1 stack when a ranged attack or ranged WS completes at least 1 yalm from where the last one completed.
      Less than 1 yalm: stacks go back to 1.  A different target: stacks go back to 1.
      Using Hover Shot: stacks go to 0.  Maximum 25 stacks.
    The stack count in the UI is an estimate made from the action packets.
]]
local HOVER_SHOT_MIN_MOVE   = 1.0   --  yalms
local HOVER_SHOT_MAX_STACKS = 25
local HOVER_SHOT_UI_DELAY   = 0.2   --  seconds between UI updates while Hover Shot is active
local resources             = require('resources')     --  'res' is not a global in a GearSwap job file
local hover_shot_ability    = resources.job_abilities:with('en', 'Hover Shot')
local hover_shot_id         = hover_shot_ability and hover_shot_ability.id
local range_type_cache = {} --  Range item name -> 'Bow' / 'Marksmanship' / false (from the item data)
local last_distance_plus = nil  --  Last command sent to DistancePlus
local warned_weapons = {}  --  Ranged weapons without a gear.RangedWeapons entry that were already reported
local hover = { stacks = 0, x = nil, y = nil, target = nil, ui_text = nil, last_update = 0 }

-------------------------------------------------------------------------------------------------------------------
-- Text colours (same as Lib_COR.lua)
-------------------------------------------------------------------------------------------------------------------
local colour = {
    green  = '(  0,255,128)',
    yellow = '(255,255,  0)',
    purple = '(255, 85,230)',
    cyan   = '(  0,255,255)',
    red    = '(255,  0,  0)',
}

local text_colour_map = {
    [HASTE2]   = colour.green,
    [HYBRID]   = colour.green,
    [FAST]     = colour.purple,
    [MAGEVA]   = colour.cyan,
    [ACCURACY] = colour.green,
}

function apply_text_colour(text_string, text_colour)
    text_string = tostring(text_string)
    if text_colour then
        text_string = '\\cs' .. text_colour .. text_string .. '\\cr'
    end

    return text_string
end


-------------------------------------------------------------------------------------------------------------------
-- Setup functions for this job.  Generally should not be modified.
-------------------------------------------------------------------------------------------------------------------
function get_sets()
    mote_include_version = 2

    -- Load and initialize the include file.
    include('Mote-Include.lua')
end


-- Setup vars that are user-independent.  state.Buff vars initialized here will automatically be tracked.
function job_setup()
    texts = texts or require('texts')

    mage_subjobs = S{'WHM', 'RDM', 'SCH'}
    dw_subjobs = S{'NIN', 'DNC'}
    movement_activation = S{'sneak', 'invisible'}

    state.Buff['Barrage']       = buffactive['Barrage'] or false
    state.Buff['Camouflage']    = buffactive['Camouflage'] or false
    state.Buff['Double Shot']   = buffactive['Double Shot'] or false
    state.Buff['Unlimited Shot'] = buffactive['Unlimited Shot'] or false

    hasteStatus = 'None'
    flurryLevel = 0

    state.IdleMode:options(NORMAL)     --  One idle set (sets.idle): DT cap, then Magic Evasion
    state.OffenseMode:options(NORMAL, HYBRID)
    state.RangedMode:options(NORMAL, ACCURACY)
    state.WeaponskillMode:options(NORMAL, ACCURACY)
    state.MovementMode = M{['description'] = 'Movement Mode', NORMAL, FAST}
    state.HasteMode = M{['description'] = 'Haste Mode', HASTE1, HASTE2}

    --  The player file sets the real options with state.WeaponSet:options(...) in init_gear_sets()
    state.WeaponSet = M{['description'] = 'Weapon Set', 'None'}

    -- Whether a warning has been given for low ammo
    state.warned = M(false)

    update_combat_form()
    determine_haste_group()
    determine_flurry_group()
end


-------------------------------------------------------------------------------------------------------------------
-- User setup functions for this job.
-------------------------------------------------------------------------------------------------------------------
function user_setup()
    gear.RangedWeapons = gear.RangedWeapons or {}
    gear.DoNotShoot = gear.DoNotShoot or S{}
    gear.MeleeWeaponSets = gear.MeleeWeaponSets or S{}
    options.ammo_warning_limit = 15

    --  Keybinds (! = ALT / @ = WIN / ^ = CTRL)
    send_command('bind @` input /ra <t>')
    --  Weapon sets and ranged mode
    send_command('bind @q gs c cycleback WeaponSet')
    send_command('bind @e gs c cycle WeaponSet')
    send_command('bind @r gs c cycle RangedMode')
    --  Cycle through different modes
    send_command('bind @h gs c cycle HasteMode')
    send_command('bind ^f10 gs c cycle OffenseMode')
    send_command('bind ^f11 gs c cycle WeaponskillMode')
    send_command('bind ^f12 gs c cycle MovementMode')
    --  Sets commands for Sneak & Invisible based on Subjob
    handle_sneak_invis_assignments()

    select_default_macro_book()

    --  Gear sets do not exist yet (init_gear_sets runs after this), so equip the weapon set later
    send_command('wait 3; gs c weapons')

    --  Make sure the box transparency doesn't get darker on Subjob change
    if gearswap_ui_box then
        gearswap_ui_box:hide()
    end
    gearswap_ui_box = texts.new(get_ui_config())
    display_ui()
end


-- Called when this job file is unloaded (eg: job change)
function user_unload()
    send_command('unbind @`')   --  Ranged attack
    send_command('unbind ^,')   --  Sneak (or Spectral Jig)
    send_command('unbind ^.')   --  Invisible
    send_command('unbind @q')   --  cycleback WeaponSet
    send_command('unbind @e')   --  cycle WeaponSet
    send_command('unbind @r')   --  cycle RangedMode
    send_command('unbind @h')   --  HasteMode
    send_command('unbind ^f10') --  OffenseMode
    send_command('unbind ^f11') --  WeaponskillMode
    send_command('unbind ^f12') --  MovementMode
    if gearswap_ui_box then
        gearswap_ui_box:hide()
    end
end


--  ----------------------------------------------------------------------------------------------------
--                      Textbox functions & config
--  ----------------------------------------------------------------------------------------------------
function display_ui()
    if not gearswap_ui_box then return end
    gearswap_ui_box:text(get_ui_text())
    gearswap_ui_box:show()
end

function reset_ui()
    if gearswap_ui_box then
        gearswap_ui_box:hide()
    end
    gearswap_ui_box = texts.new(get_ui_config())
    display_ui()
end

function get_ui_text()
    local output = ''
    local title = player.name .. ': Ranger'
    local flurry_text = 'None'
    if flurryLevel > 0 then
        flurry_text = 'Flurry ' .. string.rep('I', flurryLevel)
    end

    --  TP (RA) ammo and WS ammo for the equipped weapon, and how many are left
    local tp_ammo_text = 'Unknown weapon'
    local ws_ammo_text = 'Unknown weapon'
    local weapon = get_ranged_weapon_info()
    if weapon then
        tp_ammo_text = format_ammo_count(weapon.RA)
        ws_ammo_text = format_ammo_count(get_ui_ws_ammo(weapon))
    end

    --  The blank line below has this width, so the box keeps one width.
    --  It must be at least as long as the longest line.  Checked in game: 51.
    local max_length = 51
    local title_buffer = math.floor((max_length - #title) / 2)

    output = output .. string.rep(' ', title_buffer) .. title .. '\n'
    output = output .. string.rep(' ', max_length) .. '\n'
    output = output .. 'Haste Status: ' .. hasteStatus .. '\n'
    output = output .. 'Flurry:       ' .. flurry_text .. '\n'
    output = output .. 'TP Ammo:      ' .. tp_ammo_text .. '\n'
    output = output .. 'WS Ammo:      ' .. ws_ammo_text .. '\n'
    hover.ui_text = get_hover_shot_text()
    output = output .. 'Hover Shot:   ' .. hover.ui_text .. '\n\n'
    local engaged_text = is_melee_weapon_set() and 'Melee' or 'Ranged'
    output = output .. '(Win  + Q/E) | Weapon Set       | ' .. apply_text_colour(state.WeaponSet.current, colour.yellow)
                    .. ' (' .. engaged_text .. ')\n'
    output = output .. '(Win  + R)   | Ranged Mode      | ' .. apply_text_colour(state.RangedMode.current, text_colour_map[state.RangedMode.current]) .. '\n'
    output = output .. '(Win  + H)   | Haste Mode       | ' .. apply_text_colour(state.HasteMode.current, text_colour_map[state.HasteMode.current]) .. '\n'
    output = output .. '(Ctrl + F10) | Offense Mode     | ' .. apply_text_colour(state.OffenseMode.current, text_colour_map[state.OffenseMode.current]) .. '\n'
    output = output .. '(Ctrl + F11) | Weaponskill Mode | ' .. apply_text_colour(state.WeaponskillMode.current, text_colour_map[state.WeaponskillMode.current]) .. '\n'
    output = output .. '(Ctrl + F12) | Movement Mode    | ' .. apply_text_colour(state.MovementMode.current, text_colour_map[state.MovementMode.current]) .. '\n'
    output = output .. '(Win  + `)   | Ranged Attack'

    return output
end

--  "Horn Arrow (120)" with the count in colour: green, yellow at the low-ammo limit or less, red at 0
function format_ammo_count(ammo_name)
    local count = count_ammo(ammo_name)
    local ammo_colour = colour.green
    if count == 0 then
        ammo_colour = colour.red
    elseif count <= options.ammo_warning_limit then
        ammo_colour = colour.yellow
    end

    return ammo_name .. ' (' .. apply_text_colour(count, ammo_colour) .. ')'
end


--  The WS ammo the UI shows: Unlimited Shot ammo while Unlimited Shot is active,
--  else the physical WS ammo (same order as get_ws_ammo, without a named WS).
function get_ui_ws_ammo(weapon)
    local by_type = (gear.WSAmmo and gear.WSAmmo[weapon.type]) or {}
    if buffactive['Unlimited Shot'] and by_type.UnlimitedShot then
        return by_type.UnlimitedShot
    end
    return weapon.WS or by_type.Physical or weapon.RA
end


function get_ui_config()
    return {
        pos = {
            x = 1725,
            y = 1060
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
            },
        },
        bg = {
            alpha = 75
        },
        flags = {}
    }
end


-------------------------------------------------------------------------------------------------------------------
-- Job-specific hooks for standard casting events.
-------------------------------------------------------------------------------------------------------------------
function job_precast(spell, action, spellMap, eventArgs)
    selected_ammo = nil

    if spell.action_type == 'Ranged Attack' or spell.type == 'WeaponSkill' or ammo_abilities:contains(spell.english) then
        determine_flurry_group()
        selected_ammo = do_ammo_checks(spell, eventArgs)

    elseif spell.action_type == 'Magic' and buffactive['Silence'] then
        cancel_spell()
        send_command('input /item "Echo Drops" <me>')
        eventArgs.cancel = true
    end
end


function job_post_precast(spell, action, spellMap, eventArgs)
    if spell.type == 'WeaponSkill' then
        if magic_ws:contains(spell.english) or hybrid_ws:contains(spell.english) then
            equip(get_obi_set(spell))
        elseif ranged_skills:contains(spell.skill) and sets.TrueShot and is_in_true_shot_range(spell.target) then
            equip(sets.TrueShot)
        end

        --  Melee WS: the WS set can have ammo (for example Hauksbok Arrow for Savage Blade).
        --  Ammo of the wrong type removes the ranged weapon and resets TP, so keep the equipped ammo.
        if not ranged_skills:contains(spell.skill) then
            local ws_ammo = get_precast_set(spell, spellMap).ammo
            if type(ws_ammo) == 'table' then
                ws_ammo = ws_ammo.name
            end
            if ws_ammo and not ammo_fits_range_weapon(ws_ammo, player.equipment.range) then
                add_to_chat(104, ws_ammo .. ' does not fit ' .. tostring(player.equipment.range) .. '.  Ammo not changed.')
                equip({ ammo = player.equipment.ammo })
            elseif is_do_not_shoot(ws_ammo) then
                selected_ammo = ws_ammo     --  job_aftercast puts the TP ammo back on
            end
        end
    end

    if selected_ammo then
        equip({ ammo = selected_ammo })
    end
end


function job_post_midcast(spell, action, spellMap, eventArgs)
    if spell.action_type ~= 'Ranged Attack' then
        return
    end

    if buffactive['Double Shot'] and sets.buff['Double Shot'] then
        equip(sets.buff['Double Shot'])
    end

    --  Empyrean Aftermath Lv.3: critical hits.  Only with an Empyrean ranged weapon equipped.
    if buffactive['Aftermath: Lv.3'] and empyrean_ranged_weapons:contains(player.equipment.range) and sets.midcast.RA['Aftermath'] then
        equip(sets.midcast.RA['Aftermath'])
    end

    if sets.TrueShot and is_in_true_shot_range(spell.target) then
        equip(sets.TrueShot)
    end

    if buffactive['Barrage'] and sets.buff['Barrage'] then
        equip(sets.buff['Barrage'])
    end

    if selected_ammo then
        equip({ ammo = selected_ammo })
    end
end


function job_aftercast(spell, action, spellMap, eventArgs)
    --  After a WS with gear.DoNotShoot ammo (Unlimited Shot, or a melee WS such as Savage Blade), put the TP ammo back on.
    --  Then a ranged attack made without GearSwap cannot shoot the protected ammo.
    if selected_ammo and is_do_not_shoot(selected_ammo) then
        local weapon = get_ranged_weapon_info()
        if weapon and weapon.RA and not is_do_not_shoot(weapon.RA) and count_ammo(weapon.RA) > 0 then
            equip({ ammo = weapon.RA })
        end
    end
    selected_ammo = nil

    if spell.action_type == 'Ranged Attack' or spell.type == 'WeaponSkill' then
        display_ui()    --  Update the ammo count
    end
end


function job_buff_change(buff, gain)
    local buff_name = buff:lower()

    if S{'haste', 'march', 'mighty guard', 'embrava', 'haste samba', 'geo-haste', 'indi-haste'}:contains(buff_name) then
        local old_haste_status = hasteStatus
        determine_haste_group()

        --  Change gear only if the haste group changed, and only with Dual Wield (the only sets that use it).
        --  A haste buff that does not change the group does not cause a gear swap.
        if hasteStatus ~= old_haste_status and state.CombatForm.value == 'DW'
            and player.status == 'Engaged' and not midaction() then
            handle_equipping_gear(player.status)
        end
        display_ui()

    elseif buff_name == 'flurry' then
        if not gain then
            flurryLevel = 0
        end
        determine_flurry_group()
        display_ui()

    elseif buff_name == 'unlimited shot' then
        display_ui()    --  The UI shows the Unlimited Shot WS ammo while the buff is active

    elseif buff_name == 'hover shot' then
        if not gain then
            reset_hover_shot()
        end
        display_ui()

    elseif buff_name == 'camouflage' and sets.buff['Camouflage'] then
        if gain then
            equip(sets.buff['Camouflage'])
            disable('body')
        else
            enable('body')
        end

    elseif buff_name == 'doom' and sets.buff['Doom'] then
        if gain then
            equip(sets.buff['Doom'])
            disable('waist')
        else
            enable('waist')
            handle_equipping_gear(player.status)
        end

    elseif movement_activation:contains(buff_name) then
        if gain then
            equip(sets.movement)
        else
            equip(customize_idle_set())
        end
    end
end


function job_state_change(stateField, newValue, oldValue)
    if stateField == 'Weapon Set' then
        equip_weapon_set()
    end
    display_ui()
end


-------------------------------------------------------------------------------------------------------------------
-- User code that supplements standard library decisions.
-------------------------------------------------------------------------------------------------------------------
function customize_idle_set(idleSet)
    if not idleSet then
        idleSet = sets.idle[state.IdleMode.current] or sets.idle
    end

    if mage_subjobs:contains(player.sub_job) and sets.idle['Refresh'] then
        idleSet = set_combine(idleSet, sets.idle['Refresh'])
    end

    if areas.Cities:contains(world.area) and sets.town then
        idleSet = set_combine(idleSet, sets.town)
    end

    if buffactive["Sneak"] or buffactive["Invisible"] or state.MovementMode.current == FAST then
        idleSet = set_combine(idleSet, sets.movement)
    end

    return add_tp_ammo(idleSet)
end


--  True if the current weapon set is in gear.MeleeWeaponSets (for example, Naegling)
function is_melee_weapon_set()
    return gear.MeleeWeaponSets ~= nil and gear.MeleeWeaponSets:contains(state.WeaponSet.current)
end


function customize_melee_set(meleeSet)
    --  Melee weapon set: normal engaged sets.  Other weapon sets: sets.engaged['Ranged'].
    if not is_melee_weapon_set() and sets.engaged['Ranged'] then
        meleeSet = sets.engaged['Ranged']
    end

    return add_tp_ammo(meleeSet)
end


--[[
    TP ammo: if the ammo slot is empty, equip gear.TPAmmo for the ranged weapon type (Bow / Xbow / Gun).
    Does nothing if: the set already has ammo,
    no ranged weapon is equipped, the weapon type is not known, the ammo is in gear.DoNotShoot,
    or none of that ammo is in the inventory or wardrobes.
]]
function add_tp_ammo(gearSet)
    if not gear.TPAmmo or gearSet.ammo then
        return gearSet
    end

    local equipped_ammo = player.equipment.ammo
    if equipped_ammo and equipped_ammo ~= 'empty' then
        return gearSet
    end

    local range_name = player.equipment.range
    if not range_name or range_name == 'empty' then
        return gearSet
    end

    local ammo_name = gear.TPAmmo[get_range_weapon_type(range_name)]
    if not ammo_name or is_do_not_shoot(ammo_name) or count_ammo(ammo_name) == 0 then
        return gearSet
    end

    return set_combine(gearSet, { ammo = ammo_name })
end


function job_update(cmdParams, eventArgs)
    update_combat_form()
    determine_haste_group()
    determine_flurry_group()
end


function job_handle_equipping_gear(playerStatus, eventArgs)
    display_ui()
end


-------------------------------------------------------------------------------------------------------------------
-- User self-commands
-------------------------------------------------------------------------------------------------------------------
function job_self_command(cmdParams, eventArgs)
    if cmdParams[1]:lower() == 'weapons' then
        last_distance_plus = nil    --  Send the command again: DistancePlus goes back to Default on a job or subjob change
        equip_weapon_set()
        display_ui()
        eventArgs.handled = true
    end
end


-------------------------------------------------------------------------------------------------------------------
-- Subjob Change
-------------------------------------------------------------------------------------------------------------------
function job_sub_job_change(newSubjob, oldSubjob)
    update_combat_form()
    handle_sneak_invis_assignments()
end


-------------------------------------------------------------------------------------------------------------------
-- Utility functions specific to this job.
-------------------------------------------------------------------------------------------------------------------
function update_combat_form()
    if dw_subjobs:contains(player.sub_job) then
        state.CombatForm:set('DW')
    else
        state.CombatForm:reset()
    end
end


function equip_weapon_set()
    if sets.WeaponSet and sets.WeaponSet[state.WeaponSet.current] then
        equip(sets.WeaponSet[state.WeaponSet.current])
        --  A new ranged weapon can remove ammo of the wrong type.  After the swap, update the gear to fill the ammo slot.
        send_command('wait 1; gs c update')
        update_distance_plus(sets.WeaponSet[state.WeaponSet.current].range)
    end
end


--  Sends the distance_plus command from gear.RangedWeapons (for example 'dp bow') to the DistancePlus add-on.
--  DistancePlus writes many chat lines for each command, so send it only when the command changes.
function update_distance_plus(range_item)
    local range_name = type(range_item) == 'table' and range_item.name or range_item
    local info = range_name and gear.RangedWeapons and gear.RangedWeapons[range_name]
    local command = info and info.distance_plus
    if command and command ~= last_distance_plus then
        send_command(command)
        last_distance_plus = command
    end
end


--  Returns the gear.RangedWeapons entry for the equipped ranged weapon, or nil
function get_ranged_weapon_info()
    local range_name = player.equipment.range
    if not range_name or range_name == 'empty' then
        return nil
    end

    --  A weapon that is not in gear.RangedWeapons: the type comes from the item data (bows only).
    local info = (gear.RangedWeapons and gear.RangedWeapons[range_name]) or {}
    local weapon_type = info.type or get_range_weapon_type(range_name)
    if not true_shot_ranges[weapon_type] then
        return nil     --  Not 'Bow', 'Xbow' or 'Gun'
    end

    --  No RA ammo in the entry: use gear.TPAmmo for the type.
    --  No ammo found: same as no entry, so the lib does not change the ammo.
    local ra_ammo = info.RA or (gear.TPAmmo and gear.TPAmmo[weapon_type])
    if not ra_ammo then
        return nil
    end
    return { type = weapon_type, RA = ra_ammo, WS = info.WS, MagicWS = info.MagicWS }
end


--  Counts an ammo item over the inventory and all wardrobes
function count_ammo(ammo_name)
    local count = 0
    for _, bag in ipairs(bags_for_ammo) do
        if player[bag] and player[bag][ammo_name] then
            count = count + (player[bag][ammo_name].count or 0)
        end
    end
    return count
end


--  True if the ammo is in gear.DoNotShoot (ammo kept for Unlimited Shot)
function is_do_not_shoot(ammo_name)
    return ammo_name ~= nil and gear.DoNotShoot ~= nil and gear.DoNotShoot:contains(ammo_name)
end


function stop_for_protected_ammo(spell, ammo_name, eventArgs)
    add_to_chat(167, '*****  ' .. spell.english .. ' stopped: ' .. ammo_name .. ' is in gear.DoNotShoot, and Unlimited Shot is not active  *****')
    eventArgs.cancel = true
end


--  'Bow', 'Xbow' or 'Gun' from the ammo name.  nil if the ammo does not need a ranged weapon (for example Coiste Bodhar).
function get_ammo_type(ammo_name)
    if not ammo_name then return nil end
    if ammo_name:find('Arrow') then return 'Bow' end
    if ammo_name:find('Bolt') then return 'Xbow' end
    if ammo_name:find('Bullet') then return 'Gun' end
    return nil
end


--  'Bow', 'Xbow', 'Gun', 'Marksmanship' (gun or crossbow, not known which), or nil (not known)
function get_range_weapon_type(range_name)
    if gear.RangedWeapons and gear.RangedWeapons[range_name] and gear.RangedWeapons[range_name].type then
        return gear.RangedWeapons[range_name].type
    end

    --  The item search is slow, so keep each result
    if range_type_cache[range_name] == nil then
        local item = resources.items:with('en', range_name)
        local found = false
        if item and item.skill == SKILL_ARCHERY then
            found = 'Bow'
        elseif item and item.skill == SKILL_MARKSMANSHIP then
            found = 'Marksmanship'
        end
        range_type_cache[range_name] = found
    end
    return range_type_cache[range_name] or nil
end


--  True if the ammo can be equipped without removing the ranged weapon.  If not sure, returns false.
function ammo_fits_range_weapon(ammo_name, range_name)
    local ammo_type = get_ammo_type(ammo_name)
    if not ammo_type or not range_name or range_name == 'empty' then
        return true
    end
    return get_range_weapon_type(range_name) == ammo_type
end


-------------------------------------------------------------------------------------------------------------------
-- Hover Shot tracking
-------------------------------------------------------------------------------------------------------------------
function reset_hover_shot()
    hover.stacks = 0
    hover.x = nil
    hover.y = nil
    hover.target = nil
end


--  Called when a ranged attack or ranged WS completes
function record_hover_shot(target_id)
    local me = windower.ffxi.get_mob_by_target('me')
    if not me then return end

    if hover.x == nil then
        hover.stacks = 1
    elseif target_id ~= hover.target then
        hover.stacks = 1
    elseif get_hover_shot_distance(me) >= HOVER_SHOT_MIN_MOVE then
        hover.stacks = math.min(hover.stacks + 1, HOVER_SHOT_MAX_STACKS)
    else
        hover.stacks = 1
    end

    hover.x = me.x
    hover.y = me.y
    hover.target = target_id
end


--  Distance in yalms (flat, x and y) from where the last shot completed
function get_hover_shot_distance(me)
    if not me or hover.x == nil then
        return 0
    end
    local dx = me.x - hover.x
    local dy = me.y - hover.y
    return math.sqrt(dx * dx + dy * dy)
end


function get_hover_shot_text()
    if not buffactive['Hover Shot'] then
        return 'Off'
    end

    local stacks_text = '  (Stacks ' .. hover.stacks .. ')'
    if hover.x == nil then
        return apply_text_colour('Ready', colour.green) .. stacks_text
    end

    local target = windower.ffxi.get_mob_by_target('t')
    if target and hover.target and target.id ~= hover.target then
        return apply_text_colour('New target', colour.yellow) .. stacks_text
    end

    local distance = get_hover_shot_distance(windower.ffxi.get_mob_by_target('me'))
    local distance_text = string.format('%.1fy', distance)
    if distance >= HOVER_SHOT_MIN_MOVE then
        return apply_text_colour('Ready ' .. distance_text, colour.green) .. stacks_text
    end
    return apply_text_colour('MOVE  ' .. distance_text, colour.red) .. stacks_text
end


--[[
    True Shot sweet spot check.  Logic and values from the DistancePlus add-on by Sammeh.
    Distance is measured centre to centre, so both model sizes are added to the range.
]]
function is_in_true_shot_range(target)
    local weapon = get_ranged_weapon_info()
    if not weapon or not target or not target.id then
        return false
    end

    local range = true_shot_ranges[weapon.type]
    local me = windower.ffxi.get_mob_by_target('me')
    local mob = windower.ffxi.get_mob_by_id(target.id)
    if not range or not me or not mob or not mob.distance then
        return false
    end

    local base = me.model_size + mob.model_size
    if mob.model_size > LARGE_TARGET_SIZE then
        base = base + LARGE_TARGET_ADJUST
    end

    local distance = math.sqrt(mob.distance)    --  mob.distance is squared
    return distance >= (base + range.min) and distance <= (base + range.max)
end


--[[
    Select the waist piece that gives the most elemental damage.
    Hachirin-no-Obi: day +10%, weather +10% (single) / +25% (double).  Opposing day/weather removes the same.
    Orpheus's Sash:  +15% at 1 yalm or less, then -1% per yalm, to +1% at 15 yalms.
]]
function get_obi_set(spell)
    local element = spell.element
    local obi_bonus = 0

    if world.day_element == element then
        obi_bonus = obi_bonus + 10
    elseif world.day_element == elements.strong_to[element] then
        obi_bonus = obi_bonus - 10
    end

    local weather_bonus = (get_weather_intensity() == 2) and 25 or 10
    if world.weather_element == element then
        obi_bonus = obi_bonus + weather_bonus
    elseif world.weather_element == elements.strong_to[element] then
        obi_bonus = obi_bonus - weather_bonus
    end

    local orpheus_bonus = 0
    local mob = spell.target and spell.target.id and windower.ffxi.get_mob_by_id(spell.target.id)
    if gear.Orpheus and mob and mob.distance then
        local distance = math.sqrt(mob.distance)    --  mob.distance is squared
        orpheus_bonus = math.max(1, math.min(15, 16 - distance))
    end

    if gear.Obi and obi_bonus > 0 and obi_bonus >= orpheus_bonus then
        return gear.Obi
    elseif gear.Orpheus and orpheus_bonus > 0 then
        return gear.Orpheus
    end

    return {}
end


--[[
    Select the ammo for the action, and check that it is available.
    Returns the ammo name to equip, or nil if the ammo slot must not change.
]]
function do_ammo_checks(spell, eventArgs)
    if spell.type == 'WeaponSkill' and not ranged_skills:contains(spell.skill) then
        return nil  --  Melee WS: do not change the ammo
    end

    local weapon = get_ranged_weapon_info()
    local equipped_ammo = player.equipment.ammo
    local unlimited_shot = buffactive['Unlimited Shot']

    --  Ranged WS with Unlimited Shot: use gear.WSAmmo[<type>].UnlimitedShot if you have some.
    --  Unlimited Shot means the WS does not use up the ammo, so gear.DoNotShoot ammo is allowed here.
    if unlimited_shot and spell.type == 'WeaponSkill' and weapon then
        local by_type = (gear.WSAmmo and gear.WSAmmo[weapon.type]) or {}
        if by_type.UnlimitedShot then
            if count_ammo(by_type.UnlimitedShot) > 0 then
                return by_type.UnlimitedShot
            end
            add_to_chat(104, 'No ' .. by_type.UnlimitedShot .. ' for Unlimited Shot.  Using the normal WS ammo.')
        end
    end

    --  Unlimited Shot is active and protected ammo is equipped: use it, and do not change the ammo
    if unlimited_shot and is_do_not_shoot(equipped_ammo) then
        return nil
    end

    if not weapon then
        --  One message for each weapon after a reload.  Set options.unlisted_weapon_warning = false to turn it off.
        local range_name = tostring(player.equipment.range)
        if options.unlisted_weapon_warning ~= false and not warned_weapons[range_name] then
            add_to_chat(104, 'No gear.RangedWeapons entry for "' .. range_name .. '".  Ammo not changed.')
            warned_weapons[range_name] = true
        end
        if is_do_not_shoot(equipped_ammo) then
            stop_for_protected_ammo(spell, equipped_ammo, eventArgs)
        end
        return nil
    end

    local ammo_name = weapon.RA
    if spell.type == 'WeaponSkill' then
        ammo_name = get_ws_ammo(spell, weapon)
    end

    --  gear.RangedWeapons names protected ammo, and Unlimited Shot is not active
    if is_do_not_shoot(ammo_name) and not unlimited_shot then
        stop_for_protected_ammo(spell, ammo_name, eventArgs)
        return nil
    end

    local available = count_ammo(ammo_name)
    if available == 0 then
        add_to_chat(104, 'No ammo (' .. tostring(ammo_name) .. ') available for that action.')
        eventArgs.cancel = true
        return nil
    end

    --  Low ammo warning (RA ammo only)
    if ammo_name == weapon.RA then
        if available <= options.ammo_warning_limit and not state.warned.value then
            local msg = '*****  LOW AMMO WARNING: ' .. ammo_name .. ' (' .. available .. ') *****'
            local border = string.rep('*', #msg)
            add_to_chat(104, border)
            add_to_chat(104, msg)
            add_to_chat(104, border)
            state.warned:set()
        elseif available > options.ammo_warning_limit and state.warned.value then
            state.warned:reset()
        end
    end

    return ammo_name
end


--[[
    Select the ammo for a ranged WS.  The first ammo in this list that you have is used:
      1. gear.WSAmmo[<type>][<WS name>]          (named WS, for example ['Last Stand'])
      2. gear.RangedWeapons[<weapon>].WS or .MagicWS
      3. gear.WSAmmo[<type>].Physical or .Magic  (Hybrid WS, for example Hot Shot, use Physical)
      4. RA ammo
    If you have none of them, returns the first name, and the count check stops the WS.
]]
function get_ws_ammo(spell, weapon)
    local by_type = (gear.WSAmmo and gear.WSAmmo[weapon.type]) or {}
    local candidates = {}

    local function add_candidate(ammo)
        if ammo then
            candidates[#candidates + 1] = ammo
        end
    end

    add_candidate(by_type[spell.english])
    if magic_ws:contains(spell.english) then
        add_candidate(weapon.MagicWS)
        add_candidate(by_type.Magic)
    else
        add_candidate(weapon.WS)
        add_candidate(by_type.Physical)
    end
    add_candidate(weapon.RA)

    for _, ammo in ipairs(candidates) do
        if count_ammo(ammo) > 0 then
            if ammo ~= candidates[1] then
                add_to_chat(104, 'No ' .. candidates[1] .. ' left.  Using ' .. ammo .. '.')
            end
            return ammo
        end
    end
    return candidates[1]
end


--  Flurry groups are used by sets.precast.RA['Flurry1'] and sets.precast.RA['Flurry2']
function determine_flurry_group()
    classes.CustomRangedGroups:clear()

    if not buffactive['Flurry'] then
        flurryLevel = 0
        return
    end

    --  Buff is active, but the cast was not seen (for example, after a file reload): assume Flurry I
    if flurryLevel == 0 then
        flurryLevel = 1
    end
    classes.CustomRangedGroups:append('Flurry' .. flurryLevel)
end


--  Same as Lib_COR.lua.  Groups: LowHaste / MidHaste / HighHaste / MaxHaste.  Used by DW engaged sets.
function determine_haste_group()
    local geo_haste = 580
    local haste = 33
    local mighty_guard = 604

    classes.CustomMeleeGroups:clear()
    hasteStatus = 'None'

    if state.HasteMode.value == HASTE2 then
        if(((buffactive[haste] or buffactive[geo_haste] or buffactive.embrava) and (buffactive.march or buffactive[mighty_guard])) or
            (buffactive[haste] and (buffactive[geo_haste] or buffactive.embrava)) or
            (buffactive.march == 2 and buffactive[mighty_guard])) then
            hasteStatus = 'MaxHaste'
        elseif ((buffactive[haste] or buffactive.march == 2 or buffactive[geo_haste]) and buffactive['haste samba']) then
            hasteStatus = 'HighHaste'
        elseif ((buffactive[geo_haste] or buffactive[haste] or buffactive.march == 2) or
            (buffactive.march == 1 and buffactive[mighty_guard])) then
            hasteStatus = 'MidHaste'
        elseif (buffactive.march == 1 or buffactive[mighty_guard]) then
            hasteStatus = 'LowHaste'
        end
    else
        if (buffactive[geo_haste] and (buffactive.march or buffactive[haste] or buffactive.embrava or buffactive[mighty_guard])) or
            (buffactive.embrava and (buffactive.march or buffactive[haste] or buffactive[mighty_guard])) or
            (buffactive.march == 2 and (buffactive[haste] or buffactive[mighty_guard])) or
            (buffactive[haste] and buffactive[mighty_guard] and buffactive.march) then
            hasteStatus = 'MaxHaste'
        elseif ((buffactive[mighty_guard] or buffactive[haste]) and buffactive['haste samba'] and buffactive.march == 1) or
            (buffactive.march == 2 and buffactive['haste samba']) or
            (buffactive[geo_haste] and buffactive['haste samba']) then
            hasteStatus = 'HighHaste'
        elseif (buffactive.march == 2) or
            ((buffactive[haste] or buffactive[mighty_guard]) and buffactive.march == 1) or
            (buffactive[geo_haste]) or
            (buffactive[haste] and buffactive[mighty_guard]) then
            hasteStatus = 'MidHaste'
        elseif buffactive[haste] or buffactive[mighty_guard] or buffactive.march == 1 then
            hasteStatus = 'LowHaste'
        end
    end

    --  hasteStatus is always calculated for the UI.  The set group is used only with Dual Wield (/NIN, /DNC).
    if hasteStatus ~= 'None' and state.CombatForm.value == 'DW' then
        classes.CustomMeleeGroups:append(hasteStatus)
    end
end


function select_default_macro_book()
    set_macro_page(1, 1)
end


function handle_sneak_invis_assignments()
    if player.sub_job == 'DNC' then
        send_command('bind ^, input /ja "Spectral Jig" <me>')
        send_command('unbind ^.')
    elseif mage_subjobs:contains(player.sub_job) then
        send_command('bind ^, input /ma "Sneak" <stpc>')
        send_command('bind ^. input /ma "Invisible" <stpc>')
    else
        send_command('bind ^, input /item "Silent Oil" <me>')
        send_command('bind ^. input /item "Prism Powder" <me>')
    end
end


-------------------------------------------------------------------------------------------------------------------
-- Events
-------------------------------------------------------------------------------------------------------------------
--  Read the action packet to tell Haste I from Haste II, and Flurry I from Flurry II.
--  Also tracks Hover Shot (categories 2, 3 and 6 from the player).
windower.register_event('action', function(act)
    local me = windower.ffxi.get_player()
    if not me then
        return
    end

    if act.actor_id == me.id then
        local target_id = act.targets and act.targets[1] and act.targets[1].id
        if act.category == 2 then
            --  Ranged attack completed (a miss also counts)
            record_hover_shot(target_id)
            display_ui()
        elseif act.category == 3 then
            --  Weapon skill completed: only Archery and Marksmanship WS count
            local ws = resources.weapon_skills[act.param]
            if ws and (ws.skill == SKILL_ARCHERY or ws.skill == SKILL_MARKSMANSHIP) then
                record_hover_shot(target_id)
                display_ui()
            end
        elseif act.category == 6 and hover_shot_id and act.param == hover_shot_id then
            --  Hover Shot used: stacks go to 0
            reset_hover_shot()
            display_ui()
        end
    end

    if act.category ~= 4 then
        return
    end

    for _, target in ipairs(act.targets) do
        if target.id == me.id then
            --  Message 75 = "No effect" (for example, Haste I on top of Haste II).  Ignore it.
            if target.actions and target.actions[1] and target.actions[1].message == 75 then
                return
            end

            if act.param == SPELL_FLURRY2 then
                flurryLevel = 2
            elseif act.param == SPELL_FLURRY and flurryLevel ~= 2 then
                flurryLevel = 1
            elseif act.param == SPELL_HASTE2 then
                state.HasteMode:set(HASTE2)
            elseif act.param == SPELL_HASTE then
                state.HasteMode:set(HASTE1)
            else
                return
            end
            --  Do not call determine_flurry_group() here: the buff can arrive after this packet
            display_ui()
            return
        end
    end
end)


windower.register_event('zone change', function()
    flurryLevel = 0
    reset_hover_shot()
    equip(customize_idle_set())
end)


--  Update the Hover Shot line while you move.  Redraws the box only when the text changes.
windower.register_event('prerender', function()
    if not buffactive['Hover Shot'] or not gearswap_ui_box then
        return
    end

    local now = os.clock()
    if now - hover.last_update < HOVER_SHOT_UI_DELAY then
        return
    end
    hover.last_update = now

    if get_hover_shot_text() ~= hover.ui_text then
        display_ui()
    end
end)
