-------------------------------------------------------------------------------------------------------------------
-- (Original: Motenten / Modified:  , Varrout)
-------------------------------------------------------------------------------------------------------------------
--[[    Custom Features:

        QuickDraw Selector      Cycle through the six elemental shots, and trigger with a single macro
                                  Elemental shots use sets.precast.CorsairShot['Attack']
                                  Light Shot and Dark Shot use sets.precast.CorsairShot['Accuracy']
        Haste Detection         Detects current magic haste level and equips corresponding engaged set to
                                  optimize delay reduction (automatic)
        Haste Mode              Toggles between Haste II and Haste I recieved, used by Haste Detection [WinKey-H]
        Auto-Lockstyle          Automatically locks specified equipset on file load
        Custom UI               Custom UI to show shortcuts and states
--]]

-------------------------------------------------------------------------------------------------------------------
--[[    Custom commands:

    gs c qd
        Uses the currently configured shot on the target, with either <t> or <stnpc> depending on setting.

    Configuration commands:

    gs c cycle qdelement (Windows Key + Q), gs c cycleback QdElement (Windows Key + E)
        Cycles through the available Quick Draw Elements (excluding Light & Darks Shots). Default: Fire Shot

    Offense mode is melee or ranged.  Used ranged offense mode if you are engaged
    for ranged weaponskills, but not actually meleeing.

    Weaponskill mode, if set to 'Normal', is handled separately for melee and ranged weaponskills.
--]]

-------------------------------------------------------------------------------------------------------------------
-- Text manipulation-related items
-------------------------------------------------------------------------------------------------------------------
local EARTH = 'Earth'
local WATER = 'Water'
local WIND = 'Wind'
local FIRE = 'Fire'
local ICE = 'Ice'
local THUNDER = 'Thunder'
local LIGHT = 'Light'
local DARK = 'Dark'

local element_colour_map = {
    [EARTH]    = '(255,255,  0)',
    [WATER]    = '(  0,  0,255)',
    [WIND]     = '(  0,255,128)',
    [FIRE]     = '(255,  0,  0)',
    [ICE]      = '(  0,255,255)',
    [THUNDER]  = '(255, 85,230)',
    [LIGHT]    = '(255,255,255)',
    [DARK]     = '(255,255,255)',
}

local HASTE1 = 'Haste I'
local HASTE2 = 'Haste II'
local NORMAL = 'Normal'
local HYBRID = 'Hybrid'
local MAGEVA = 'MagicEvasion'
local ATTACK = 'Attack'
local ACCURACY = 'Accuracy'
local FAST = 'Fast'
local MELEE = 'Melee'
local RANGED = 'Ranged'

local text_colour_map = {
    [RANGED] = ICE,
    [HASTE2] = WIND,
    [HYBRID] = WIND,
    [FAST]   = THUNDER,
    [MAGEVA] = ICE,
    [ATTACK] = ICE,
    [ACCURACY] = WIND,
}


function capitaliseLeadingLetter(str)
    return str:gsub("^%l", string.upper)
end


function apply_text_colour(text_string, text_colour)
    if text_colour then
        text_string = '\\cs' .. text_colour .. text_string .. '\\cr'
    end

    return capitaliseLeadingLetter(text_string)
end


function generate_qd_text(qd_text)
    if colourful_qd_text then
        local shot_text = 'shot'
        local shot_element = capitaliseLeadingLetter(qd_text:sub(1, #qd_text - #shot_text):trim())
        local rbg_colour_code = element_colour_map[shot_element]

        qd_text = apply_text_colour(shot_element, rbg_colour_code) .. ' Shot'
    else
        qd_text = '\\cs' .. element_colour_map[WIND] .. qd_text .. '\\cr'
    end

    return qd_text
end


-------------------------------------------------------------------------------------------------------------------
-- Setup functions for this job.  Generally should not be modified.
-------------------------------------------------------------------------------------------------------------------
-- Initialization function for this job file.
function get_sets()
    mote_include_version = 2

    -- Load and initialize the include file.
    include('Mote-Include.lua')
end


-- Setup vars that are user-independent.  state.Buff vars initialized here will automatically be tracked.
function job_setup()
    mage_subjobs = S{'WHM', 'RDM', 'SCH'}
    movement_activation = S{'sneak', 'invisible'}

    hasteStatus = ''

    state.IdleMode:options(NORMAL, MAGEVA)
    state.OffenseMode:options(NORMAL, HYBRID)
    state.WeaponskillMode:options(NORMAL, ACCURACY)
    state.MovementMode = M{['description'] = 'Movement Mode', NORMAL, FAST}
    state.HasteMode = M{['description'] = 'Haste Mode', HASTE1, HASTE2}
    --  Melee: normal engaged sets.  Ranged: sets.engaged['Ranged'] (for shooting while engaged).
    state.EngagedMode = M{['description'] = 'Engaged Mode', MELEE, RANGED}

    --  QuickDraw Selector: Element
    state.QdElement = M{['description'] = 'Quick Draw Element', 'Earth Shot', 'Water Shot', 'Wind Shot', 'Fire Shot', 'Ice Shot', 'Thunder Shot'}
    state.QdElement:set('Fire Shot')
    --  For the display window, if false, displays text in green, otherwise uses element-shot-colour matching
    colourful_qd_text = true

    -- Whether a warning has been given for low ammo
    state.warned = M(false)

    define_roll_values()
    determine_haste_group()
end


-------------------------------------------------------------------------------------------------------------------
-- User setup functions for this job.  Recommend that these be overridden in a sidecar file.
-------------------------------------------------------------------------------------------------------------------
-- Setup vars that are user-dependent.  Can override this function in a sidecar file.
function user_setup()
    gear.RAbullet = "Devastating Bullet"
    gear.WSbullet = "Chrono Bullet"
    gear.MAbullet = "Devastating Bullet"
    gear.QDbullet = "Hauksbok Bullet"
    options.ammo_warning_limit = 15

    --  Keybinds (! = ALT / @ = WIN / ^ = CTRL)
    --  Job Ability Shortcuts
    send_command('bind @b input /ja "Bolter\'s Roll" <me>')
    --  Cycle through Quick Draw elements
    send_command('bind @q gs c cycleback QdElement')
    send_command('bind @e gs c cycle QdElement')
    --  Quick Draw actions
    send_command('bind @` gs c qd')
    send_command('bind @1 gs c qdlight')
    send_command('bind @2 gs c qddark')
    --  Cycle through different modes
    send_command('bind @h gs c cycle HasteMode')
    send_command('bind @d gs c cycle EngagedMode')
    send_command('bind ^f9 gs c cycle IdleMode')
    send_command('bind ^f10 gs c cycle OffenseMode')
    send_command('bind ^f11 gs c cycle WeaponskillMode')
    send_command('bind ^f12 gs c cycle MovementMode')
    --  Sets commands for Sneak & Invisible based on Subjob
    handle_sneak_invis_assignments()

    select_default_macro_book()

    --  Make sure the box transparency doesn't get darker on Subjob change
    if gearswap_ui_box then
        gearswap_ui_box:hide()
    end
    gearswap_ui_box = texts.new(get_ui_config())
    display_ui()
end


-- Called when this job file is unloaded (eg: job change)
function user_unload()
    --  Job Ability Shortcuts
    send_command('unbind @b')   --  Bolter's Roll
    send_command('unbind ^,')   --  Sneak (or Spectral Jig)
    send_command('unbind ^.')   --  Invisible
    --  Cycle through Quick Draw elements
    send_command('unbind @q')   --  cycle QdElement
    send_command('unbind @e')   --  cycleback QdElement
    --  Quick Draw actions
    send_command('unbind @`')   --  Quick Draw with selected element
    send_command('unbind @1')   --  Light Shot
    send_command('unbind @2')   --  Dark Shot
    --  Cycle through different modes
    send_command('unbind @h')   --  HastMode
    send_command('unbind @d')   --  EngagedMode
    send_command('unbind ^f9')  --  IdleMode
    send_command('unbind ^f10') --  OffenseMode
    send_command('unbind ^f11') --  WeaponskillMode
    send_command('unbind ^f12') --  MovementMode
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
    gearswap_ui_box = texts.new(get_ui_config())
    display_ui()
end

function get_ui_text()
    output = ''
    local colourHaste = element_colour_map[text_colour_map[state.HasteMode.current]]
    local colourIdle = element_colour_map[text_colour_map[state.IdleMode.current]]
    local colourOffense = element_colour_map[text_colour_map[state.OffenseMode.current]]
    local colourWeaponskill = element_colour_map[text_colour_map[state.WeaponskillMode.current]]
    local colourMovement = element_colour_map[text_colour_map[state.MovementMode.current]]

    local title = player.name .. ': Corsair'
    local max_length = 46
    local title_buffer = (46 - #title) / 2

    --  Get your name and job centered
    output = output .. string.rep(' ', title_buffer) .. title ..'\n'
    output = output .. string.rep(' ', max_length) .. '\n'
    --  Mode states
    output = output .. 'Haste Status: '.. hasteStatus .. '\n\n'
    output = output .. '(Win  + H)   | Haste Mode       | ' .. apply_text_colour(state.HasteMode.current, colourHaste) .. '\n'
    output = output .. '(Win  + D)   | Engaged Mode     | ' .. apply_text_colour(state.EngagedMode.current, element_colour_map[text_colour_map[state.EngagedMode.current]]) .. '\n'
    output = output .. '(Ctrl + F9)  | Idle Mode        | ' .. apply_text_colour(state.IdleMode.current, colourIdle) .. '\n'
    output = output .. '(Ctrl + F10) | Offense Mode     | ' .. apply_text_colour(state.OffenseMode.current, colourOffense) .. '\n'
    output = output .. '(Ctrl + F11) | Weaponskill Mode | ' .. apply_text_colour(state.WeaponskillMode.current, colourWeaponskill) .. '\n'
    output = output .. '(Ctrl + F12) | Movement Mode    | ' .. apply_text_colour(state.MovementMode.current, colourMovement) .. '\n'
    output = output .. '\n'
    output = output .. '(Win + Q/E)  | Quick Draw Shot  | ' .. generate_qd_text(state.QdElement.current) .. '\n'
    output = output .. '(`): QDraw    (1): Light Shot    (2) Dark Shot\n'

    return output
end

function get_ui_config()
    return {
        pos = {
            x = 1725,
            y = 1086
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


-------------------------------------------------------------------------------------------------------------------
-- Job-specific hooks for standard casting events.
-------------------------------------------------------------------------------------------------------------------
-- Set eventArgs.useMidcastGear to true if we want midcast gear equipped on precast.
function job_precast(spell, action, spellMap, eventArgs)
    if spell.action_type == 'Ranged Attack' or spell.type == 'WeaponSkill' or spell.type == 'CorsairShot' then
        local precastSet = {}
        local custom_logic_used = false

        if spell.type == 'CorsairShot' then
            if spell.english == 'Light Shot' or spell.english == 'Dark Shot' then
                --  No damage: magic accuracy only.  Do not add an obi, it replaces the accuracy waist.
                precastSet = set_combine(precastSet, sets.precast.CorsairShot[ACCURACY])
            else
                --  Elemental shots deal damage: magic attack
                precastSet = set_combine(precastSet, sets.precast.CorsairShot[ATTACK])

                --  Weather check
                if spell.element == world.weather_element or spell.element == world.day_element then
                    precastSet = set_combine(precastSet, gear.ObiAll)
                end
            end
            custom_logic_used = true

        elseif spell.type == 'WeaponSkill' and sets.precast.WS[spell.english] then
            precastSet = sets.precast.WS[spell.english]

            --  Weather check
            if spell.element and (spell.element == world.weather_element or spell.element == world.day_element) then
                if gear.Obi['All'] then
                    precastSet = set_combine(precastSet, gear.Obi['All'])
                elseif gear.Obi[spell.element] then
                    precastSet = set_combine(precastSet, gear.Obi[spell.element])
                end
            end
            custom_logic_used = true

        end

        if custom_logic_used then
            equip(precastSet)
        end

        -- Check that proper ammo is available if we're using ranged attacks or similar.
        do_bullet_checks(spell, spellMap, eventArgs)
        if custom_logic_used then
            eventArgs.handled = true
        end

    elseif spell.action_type == 'Magic' and buffactive['Silence'] then
        cancel_spell()
        send_command('input /item "Echo Drops" <me>')
        send_command('input /echo *!! Silenced ~ Using Echo Drop @ '..player.inventory['Echo Drops'].count..' Left !!*')

    elseif spell.english == 'Fold' and buffactive['Bust'] == 2 then
        if sets.precast.FoldDoubleBust then
            equip(sets.precast.FoldDoubleBust)
            eventArgs.handled = true
        end
    end
end


function job_midcast(spell, action, spellMap, eventArgs)
    if spell.action_type == 'Ranged Attack' then
        --  Local States
        local has_triple_shot = buffactive["Triple Shot"] or false
        local has_aftermath = buffactive["Aftermath: Lv.1"] or buffactive["Aftermath: Lv.2"] or buffactive["Aftermath: Lv.3"] or false

        local midcastSet = sets.midcast.RA

        --  Both Empyrean and Mythic Aftermath give: Occasionally deals double or triple damage
        if has_aftermath and (player.equipment.range == gear.WeaponEmpyrean or player.equipment.range == gear.WeaponMythic) then
            midcastSet = set_combine(midcastSet, sets.midcast.RA['Armageddon']['Aftermath'])
        end

        --  Make the most of Triple Shot if it's active
        if has_triple_shot then
            midcastSet = set_combine(midcastSet, sets.midcast['Triple Shot'])
        end

        if is_in_ts_sweet_spot(spell.target.distance, spell.target.model_size) then
            midcastSet = set_combine(midcastSet, sets.midcast['Trus Shot'])
        end

        equip(midcastSet)
        eventArgs.handled = true
    end
end


-- Set eventArgs.handled to true if we don't want any automatic gear equipping to be done.
function job_aftercast(spell, action, spellMap, eventArgs)
    if spell.type == 'CorsairRoll' and not spell.interrupted then
        display_roll_info(spell)
    end
end


function job_buff_change(buff,gain)
    if S{'haste', 'march', 'mighty guard', 'embrava', 'haste samba', 'geo-haste', 'indi-haste'}:contains(buff:lower()) then
    -- If we gain or lose any haste buffs, adjust which gear set we target.
        local old_haste_status = hasteStatus
        determine_haste_group()

        --  Change gear only if the haste group changed.  A haste buff that does not change the group
        --  does not cause a gear swap.
        if hasteStatus ~= old_haste_status and player.status == 'Engaged' and not midaction() then
            handle_equipping_gear(player.status)
        end
        reset_ui()
    elseif movement_activation:contains(buff:lower()) then
        --  If we gain or lose sneak or invisible, equip/unequip movement set
        if gain then
            equip(sets.movement)
        else
            equip(customize_idle_set())
        end
    end
end


-------------------------------------------------------------------------------------------------------------------
-- User code that supplements standard library decisions.
-------------------------------------------------------------------------------------------------------------------
-- Modify the default idle set after it was constructed.
function customize_idle_set(idleSet)
    if not idleSet then
        idleSet = sets.idle[state.IdleMode.current]
    end

    if mage_subjobs:contains(player.sub_job) then
        idleSet = set_combine(idleSet, sets.idle['Refresh'])
    end

    --  If in town
    if areas.Cities:contains(world.area) then
        idleSet = set_combine(idleSet, sets.town)
    end

    --  If sneak or invisible active
    if buffactive["Sneak"] or buffactive["Invisible"] or state.MovementMode.current == 'Fast' then
        idleSet = set_combine(idleSet, sets.movement)
    end

    return idleSet
end


function customize_melee_set(meleeSet)
    --  Player files can put haste sets in the opposite order: sets.engaged[haste group][OffenseMode].
    --  Mote-Include only finds sets.engaged[OffenseMode][haste group], so also look for the other order.
    if state.OffenseMode.current ~= NORMAL and hasteStatus ~= '' and sets.engaged[hasteStatus]
        and sets.engaged[hasteStatus][state.OffenseMode.current] then
        meleeSet = sets.engaged[hasteStatus][state.OffenseMode.current]
    end

    --  Engaged Mode (Win + D): Ranged uses the ranged engaged set
    if state.EngagedMode.current == RANGED and sets.engaged[RANGED] then
        meleeSet = sets.engaged[RANGED]
    end

    --  Never change weapons from an engaged set.  A weapon change resets TP.
    --  Weapons are changed only by weapon sets or by hand.
    meleeSet = set_combine(meleeSet, {})
    meleeSet.main  = nil
    meleeSet.sub   = nil
    meleeSet.range = nil
    meleeSet.ranged = nil

    return meleeSet
end


-- Called by the 'update' self-command, for common needs.
-- Set eventArgs.handled to true if we don't want automatic equipping of gear.
function job_update(cmdParams, eventArgs)
    determine_haste_group()
end


--  ----------------------------------------------------------------------------------------------------
--  Checks before equipping new gear
--  ----------------------------------------------------------------------------------------------------
function job_handle_equipping_gear(playerStatus, eventArgs)
    reset_ui()
end


-------------------------------------------------------------------------------------------------------------------
-- User self-commands
-------------------------------------------------------------------------------------------------------------------
-- Called for custom player commands.
function job_self_command(cmdParams, eventArgs)
    if cmdParams[1]:lower() == 'qd' then
        send_command('@input /ja "' .. state.QdElement.current .. '" <t>')
    elseif cmdParams[1]:lower() == 'qdlight' then
        send_command('@input /ja "Light Shot" <t>')
    elseif cmdParams[1]:lower() == 'qddark' then
        send_command('@input /ja "Dark Shot" <t>')
    end
end


-------------------------------------------------------------------------------------------------------------------
-- Subjob Change
-------------------------------------------------------------------------------------------------------------------
function sub_job_change(newSubjob, oldSubjob)
    handle_sneak_invis_assignments()
end


-------------------------------------------------------------------------------------------------------------------
-- Utility functions specific to this job.
-------------------------------------------------------------------------------------------------------------------
--[[
    The min and max values here seem to be static, and it is useful to use the distance add-on
    while on COR and your sweet-spot will be when the colours are blue
    Code inspired by the work done in DistancePlus by Sammeh
]]
function is_in_ts_sweet_spot(target_distance, target_model_size)
    -- local t = windower.ffxi.get_mob_by_target('t')
    -- local s = windower.ffxi.get_mob_by_target('me')

    -- local trueshotmin = s.model_size + t.model_size + 3.0209
    -- local trueshotmax = s.model_size + t.model_size + 4.3189
    -- if t.model_size > 1.6 then
    --     trueshotmax = trueshotmax + 0.1
    --     trueshotmin = trueshotmin + 0.1
    -- end

    -- return (t.distance:sqrt() <= trueshotmax and t.distance:sqrt() >= trueshotmin)
    return false
end


function determine_haste_group()
    -- Gearswap can't detect the difference between Haste I and Haste II
    -- so use winkey-H to manually set Haste spell level.

    -- Haste (buffactive[33]) - 15%
    -- Haste II (buffactive[33]) - 30%
    -- Haste Samba - 5%/10%
    -- Victory March +0/+3/+4/+5    9.4%/14%/15.6%/17.1%
    -- Advancing March +0/+3/+4/+5  6.3%/10.9%/12.5%/14%
    -- Embrava - 30%
    -- Mighty Guard (buffactive[604]) - 15%
    -- Geo-Haste (buffactive[580]) - 40%

    local geo_haste = 580
    local haste = 33
    local mighty_guard = 604

    classes.CustomMeleeGroups:clear()
    hasteStatus = ''    --  Clear the old group.  It stays empty if no haste buff matches below.

    if state.HasteMode.value == 'Haste II' then
        if(((buffactive[haste] or buffactive[geo_haste] or buffactive.embrava) and (buffactive.march or buffactive[mighty_guard])) or
            (buffactive[haste] and (buffactive[geo_haste] or buffactive.embrava)) or
            (buffactive.march == 2 and buffactive[mighty_guard])) then
            --add_to_chat(215, '---------- <<<< | Magic Haste Level: 43% | >>>> ----------')
            classes.CustomMeleeGroups:append('MaxHaste')
            hasteStatus = 'MaxHaste'
        elseif ((buffactive[haste] or buffactive.march == 2 or buffactive[geo_haste]) and buffactive['haste samba']) then
            --add_to_chat(004, '---------- <<<< | Magic Haste Level: 35% | >>>> ----------')
            classes.CustomMeleeGroups:append('HighHaste')
            hasteStatus = 'HighHaste'
        elseif ((buffactive[geo_haste] or buffactive[haste] or buffactive.march == 2) or
            (buffactive.march == 1 and buffactive[mighty_guard])) then
            --add_to_chat(008, '---------- <<<< | Magic Haste Level: 30% | >>>> ----------')
            classes.CustomMeleeGroups:append('MidHaste')
            hasteStatus = 'MidHaste'
        elseif (buffactive.march == 1 or buffactive[mighty_guard]) then
            --add_to_chat(007, '---------- <<<< | Magic Haste Level: 15% | >>>> ----------')
            classes.CustomMeleeGroups:append('LowHaste')
            hasteStatus = 'LowHaste'
        end
    else
        if (buffactive[geo_haste] and ( buffactive.march or buffactive[haste] or buffactive.embrava or buffactive[mighty_guard]) ) or
            (buffactive.embrava and (buffactive.march or buffactive[haste] or buffactive[mighty_guard])) or
            (buffactive.march == 2 and (buffactive[haste] or buffactive[mighty_guard])) or
            (buffactive[haste] and buffactive[mighty_guard] and buffactive.march ) then
            --add_to_chat(215, '---------- <<<< | Magic Haste Level: 43% | >>>> ----------')
            classes.CustomMeleeGroups:append('MaxHaste')
            hasteStatus = 'MaxHaste'
        elseif ((buffactive[mighty_guard] or buffactive[haste]) and buffactive['haste samba'] and buffactive.march == 1) or
            (buffactive.march == 2 and buffactive['haste samba']) or
            (buffactive[geo_haste] and buffactive['haste samba']) then
            --add_to_chat(004, '---------- <<<< | Magic Haste Level: 35% | >>>> ----------')
            classes.CustomMeleeGroups:append('HighHaste')
            hasteStatus = 'HighHaste'
        elseif (buffactive.march == 2) or
            ((buffactive[haste] or buffactive[mighty_guard]) and buffactive.march == 1 ) or  -- MG or haste + 1 march
            (buffactive[geo_haste]) or  -- geo haste
            (buffactive[haste] and buffactive[mighty_guard]) then
            --add_to_chat(008, '---------- <<<< | Magic Haste Level: 30% | >>>> ----------')
            classes.CustomMeleeGroups:append('MidHaste')
            hasteStatus = 'MidHaste'
        elseif buffactive[haste] or buffactive[mighty_guard] or buffactive.march == 1 then
            --add_to_chat(007, '---------- <<<< | Magic Haste Level: 15% | >>>> ----------')
            classes.CustomMeleeGroups:append('LowHaste')
            hasteStatus = 'LowHaste'
        end
    end
end


function define_roll_values()
    rolls = {
        ["Corsair's Roll"]      = { lucky = 5, unlucky = 9,  bonus = "Experience Points" },
        ["Ninja Roll"]          = { lucky = 4, unlucky = 8,  bonus = "Evasion" },
        ["Hunter's Roll"]       = { lucky = 4, unlucky = 8,  bonus = "Accuracy" },
        ["Chaos Roll"]          = { lucky = 4, unlucky = 8,  bonus = "Attack" },
        ["Magus's Roll"]        = { lucky = 2, unlucky = 6,  bonus = "Magic Defense" },
        ["Healer's Roll"]       = { lucky = 3, unlucky = 7,  bonus = "Cure Potency Received" },
        ["Drachen Roll"]        = { lucky = 4, unlucky = 8,  bonus = "Pet Magic Accuracy/Attack" },
        ["Choral Roll"]         = { lucky = 2, unlucky = 6,  bonus = "Spell Interruption Rate" },
        ["Monk's Roll"]         = { lucky = 3, unlucky = 7,  bonus = "Subtle Blow" },
        ["Beast Roll"]          = { lucky = 4, unlucky = 8,  bonus = "Pet Attack" },
        ["Samurai Roll"]        = { lucky = 2, unlucky = 6,  bonus = "Store TP" },
        ["Evoker's Roll"]       = { lucky = 5, unlucky = 9,  bonus = "Refresh" },
        ["Rogue's Roll"]        = { lucky = 5, unlucky = 9,  bonus = "Critical Hit Rate" },
        ["Warlock's Roll"]      = { lucky = 4, unlucky = 8,  bonus = "Magic Accuracy" },
        ["Fighter's Roll"]      = { lucky = 5, unlucky = 9,  bonus = "Double Attack Rate" },
        ["Puppet Roll"]         = { lucky = 3, unlucky = 7,  bonus = "Pet Magic Attack/Accuracy" },
        ["Gallant's Roll"]      = { lucky = 3, unlucky = 7,  bonus = "Defense" },
        ["Wizard's Roll"]       = { lucky = 5, unlucky = 9,  bonus = "Magic Attack" },
        ["Dancer's Roll"]       = { lucky = 3, unlucky = 7,  bonus = "Regen" },
        ["Scholar's Roll"]      = { lucky = 2, unlucky = 6,  bonus = "Conserve MP" },
        ["Naturalist's Roll"]   = { lucky = 3, unlucky = 7,  bonus = "Enh. Magic Duration" },
        ["Runeist's Roll"]      = { lucky = 4, unlucky = 8,  bonus = "Magic Evasion" },
        ["Bolter's Roll"]       = { lucky = 3, unlucky = 9,  bonus = "Movement Speed" },
        ["Caster's Roll"]       = { lucky = 2, unlucky = 7,  bonus = "Fast Cast" },
        ["Courser's Roll"]      = { lucky = 3, unlucky = 9,  bonus = "Snapshot" },
        ["Blitzer's Roll"]      = { lucky = 4, unlucky = 9,  bonus = "Attack Delay" },
        ["Tactician's Roll"]    = { lucky = 5, unlucky = 8,  bonus = "Regain" },
        ["Allies's Roll"]       = { lucky = 3, unlucky = 10, bonus = "Skillchain Damage" },
        ["Miser's Roll"]        = { lucky = 5, unlucky = 7,  bonus = "Save TP" },
        ["Companion's Roll"]    = { lucky = 2, unlucky = 10, bonus = "Pet Regain and Regen" },
        ["Avenger's Roll"]      = { lucky = 4, unlucky = 8,  bonus = "Counter Rate" },
    }
end


function display_roll_info(spell)
    rollinfo = rolls[spell.english]

    if rollinfo then
        add_to_chat(104, '[ Lucky: ' .. tostring(rollinfo.lucky) .. ' / Unlucky: ' .. tostring(rollinfo.unlucky) .. ' ] ' .. spell.english..': ' .. rollinfo.bonus)
    end
end


-- Determine whether we have sufficient ammo for the action being attempted.
function do_bullet_checks(spell, spellMap, eventArgs)
    local bullet_name
    local bullet_min_count = 1

    if spell.type == 'WeaponSkill' then
        if spell.skill == "Marksmanship" then
            if spell.element == 'None' then
                --  Physical weaponskills
                bullet_name = gear.WSbullet
            else
                --  Magical weaponskills
                bullet_name = gear.MAbullet
            end
        else
            --  Ignore non-ranged weaponskills
            return
        end
    elseif spell.type == 'CorsairShot' then
        bullet_name = gear.QDbullet
    elseif spell.action_type == 'Ranged Attack' then
        bullet_name = gear.RAbullet
        if buffactive['Triple Shot'] then
            bullet_min_count = 3
        end
    end

    local available_bullets = player.inventory[bullet_name] or player.wardrobe[bullet_name]

    -- If no ammo is available, give appropriate warning and end.
    if not available_bullets then
        if spell.type == 'CorsairShotShot' and player.equipment.ammo ~= 'empty' then
            add_to_chat(104, 'No Quick Draw ammo left.  Using what\'s currently equipped ('..player.equipment.ammo..').')
            return
        elseif spell.type == 'WeaponSkill' and player.equipment.ammo == gear.RAbullet then
            add_to_chat(104, 'No weaponskill ammo left.  Using what\'s currently equipped (standard ranged bullets: '..player.equipment.ammo..').')
            return
        else
            add_to_chat(104, 'No ammo ('..tostring(bullet_name)..') available for that action.')
            eventArgs.cancel = true
            return
        end
    end

    -- Don't allow shooting or weaponskilling with ammo reserved for quick draw.
    if spell.type ~= 'CorsairShot' and bullet_name == gear.QDbullet and available_bullets.count <= bullet_min_count then
        add_to_chat(104, 'No ammo will be left for Quick Draw.  Cancelling.')
        eventArgs.cancel = true
        return
    end

    -- Low ammo warning.
    if spell.type ~= 'CorsairShot' and state.warned.value == false
        and available_bullets.count > 1 and available_bullets.count <= options.ammo_warning_limit then
        local msg = '*****  LOW AMMO WARNING: '..bullet_name..' *****'
        local border = ""
        for i = 1, #msg do
            border = border .. "*"
        end

        add_to_chat(104, border)
        add_to_chat(104, msg)
        add_to_chat(104, border)

        state.warned:set()
    elseif available_bullets.count > options.ammo_warning_limit and state.warned then
        state.warned:reset()
    end
end


-- Select default macro book on initial load or subjob change.
function select_default_macro_book()
    set_macro_page(1, 2)
    send_command('wait 2; input /lockstyleset 003')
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


--[[
-- Example function to rebuild and re-equip your melee set
function refresh_melee_gear()
    if player.status ~= 'Engaged' then return end

    -- Get base engaged set (depends on OffenseMode and other state vars)
    local meleeSet = get_current_melee_set()

    -- Pass it through user customization
    meleeSet = customize_melee_set(meleeSet)

    -- Equip the resulting gear
    equip(meleeSet)
end


function get_current_melee_set()
    local meleeSet = sets.engaged

    if meleeSet[state.OffenseMode.current] then
        meleeSet = meleeSet[state.OffenseMode.current]
    end

    -- If you use haste groups or other custom groupings like:
    -- sets.engaged['Acc']['HighHaste']
    if classes and classes.CustomMeleeGroups then
        for _, group in ipairs(classes.CustomMeleeGroups) do
            if meleeSet[group] then
                meleeSet = meleeSet[group]
            end
        end
    end

    return meleeSet
end


local last_distance = nil
local threshold = 0.1       -- Change sensitivity (in yalms)
local last_check_time = 0   -- For 1-second timer

windower.register_event('prerender', function()
    local current_time = os.clock()
    if current_time - last_check_time < 1 then
        return -- Skip until 1 second has passed
    end
    last_check_time = current_time

    local player = windower.ffxi.get_player()
    if not player or player.status ~= 1 then  -- 1 = Engaged
        last_distance = nil
        return
    end

    local target = windower.ffxi.get_mob_by_target('t')
    if target and target.distance then
        local current_distance = math.sqrt(target.distance)
        if not last_distance or math.abs(current_distance - last_distance) > threshold then
            last_distance = current_distance
            -- 👉 Insert your custom logic here:
            -- e.g., call a function, trigger behavior, etc.
        end
    else
        last_distance = nil
    end
end)
]]


windower.register_event(
    'zone change',
    function()
        equip(customize_idle_set())
    end
)
