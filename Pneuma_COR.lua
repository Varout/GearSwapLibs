--[[
Pneuma
Race: Galka
Merits:
- Group 1
    - Phantom Roll Recast   5/5
    - Random Deal Recast    5/5
- Group 2
    - Fold                  1/5
    - Snake Eye             4/5
    - Loaded Deck           5/5
Job Points:   2100/2100
Master Level: 9
]]

include('Mote-Globals.lua')
include('Lib_COR.lua')

--  Built from exports/Pneuma_wearable_2026-12-31.lua, plus Reiki Yotai (moved to a wardrobe after the export).

--  Race-locked armour: 'CS' = Hume female, 'EL' = Galka.  The two sets have almost the same stats.
local race_armour = 'EL'

--  ----------------------------------------------------------------------------------------------------
--  SELECT MACRO BOOK
--  ----------------------------------------------------------------------------------------------------
function select_default_macro_book()
    -- TODO: set to Pneuma's COR macro book / lockstyle  (WHM uses 1, RDM uses 2)
    set_macro_page(1, 2)
    send_command('wait 2; input /lockstyleset 002')
end

--  ----------------------------------------------------------------------------------------------------
--  BULLETS
--  Lib_COR sets its own bullet names in user_setup, and runs it again on each subjob change.
--  It cancels a shot if the named bullet is missing, so replace the names each time.
--  ----------------------------------------------------------------------------------------------------
local lib_user_setup = user_setup

function user_setup()
    lib_user_setup()

    gear.RAbullet = "Bronze Bullet"
    gear.WSbullet = "Bronze Bullet"
    gear.MAbullet = "Bronze Bullet"
    gear.QDbullet = "Bronze Bullet"
end

--  ----------------------------------------------------------------------------------------------------
--  DUAL WIELD
--  Mote-Include calls this function each time it builds the engaged set.
--  COR can use Dual Wield only with /NIN or /DNC, and only without a shield.
--  ----------------------------------------------------------------------------------------------------
function user_customize_melee_set(meleeSet)
    local dual_wield = S{'NIN', 'DNC'}:contains(player.sub_job) and player.equipment.sub ~= 'Nusku Shield'

    --  Engaged Mode "Ranged" is a defence set, so do not change it
    if dual_wield and state.EngagedMode.current ~= 'Ranged' then
        meleeSet = set_combine(meleeSet, sets.DualWield)
    end

    return meleeSet
end

--  ----------------------------------------------------------------------------------------------------
--  GEAR SETS
--  ----------------------------------------------------------------------------------------------------
function init_gear_sets()
    --  Job-specific armour
    gear.ArtefactHead  = "Laksa. Tricorne +1"
    gear.ArtefactBody  = "Laksa. Frac +1"
    gear.DynamisNeck   = { name="Comm. Charm +1", augments={'Path: A',}}
    --  TODO: Lanun (Relic), Chasseur's (Empyrean), Camulus's Mantles

    --  Race armour.  Each piece: Acc/Att/R.Acc/R.Att/M.Acc +40, Magic Atk. Bonus +35, and Damage taken-
    local race_sets = {
        CS = { body = "CS Vest +1",    hands = "CSF Gloves +1", legs = "CS Pants +1",     feet = "CSF Boots +1" },
        EL = { body = "EL Surcoat +1", hands = "EL Bracers +1", legs = "EL Braguette +1", feet = "EL Sandals +1" },
    }
    local race = race_sets[race_armour]

    --  Weapons.  Lanun Knife augments work only in the main hand.
    gear.KnifeAttack = { name="Lanun Knife", augments={'Path: B',}}     -- Follow-up attacks
    gear.KnifeRoll   = { name="Lanun Knife", augments={'Path: C',}}     -- Phantom Roll potency and duration
    gear.Gun         = { name="Anarchy +1", augments={'Weapon Skill:DMG:+10%',}}    -- TODO: item level 119 gun

    gear.Alabaster   = { name="Alabaster Earring", augments={'Path: A',}}
    gear.Murky       = { name="Murky Ring", augments={'Path: A',}}
    gear.Loricate    = { name="Loricate Torque +1", augments={'Path: A',}}

    --  Lib_COR reads these tables.  Pneuma has no obis yet.
    gear.Obi    = {}
    gear.ObiAll = {}

    --  ----------------------------------------------------------------------------------------------------
    --  Weapon Sets
    --  Change by macro, for example:  /console gs equip sets.weapons.Ranged
    --  A weapon change resets TP, so no other set changes weapons.
    --  ----------------------------------------------------------------------------------------------------
    sets.weapons = {}

    --  Rolls and shooting
    sets.weapons.Ranged = {
        main        = gear.KnifeRoll,
        sub         = "Nusku Shield",                   -- Ranged Accuracy +20, Ranged Attack +20
        range       = gear.Gun,
        ammo        = "Bronze Bullet",
    }

    --  Melee with /NIN or /DNC (Dual Wield)
    sets.weapons.Dagger = {
        main        = gear.KnifeAttack,
        sub         = gear.KnifeRoll,
        range       = gear.Gun,
        ammo        = "Bronze Bullet",
    }

    --  Savage Blade, any subjob
    sets.weapons.Sword = {
        main        = "Blurred Sword",
        sub         = "Nusku Shield",
        range       = gear.Gun,
        ammo        = "Bronze Bullet",
    }

    --  Savage Blade with /NIN or /DNC (Dual Wield)
    sets.weapons.SwordDW = set_combine(sets.weapons.Sword, {
        sub         = gear.KnifeAttack,
    })

    --  ----------------------------------------------------------------------------------------------------
    --  Idle Sets  (IdleMode options: Normal, MagicEvasion)
    --  Do not add Staunch Tathlum: it cannot be equipped together with a gun.
    --  ----------------------------------------------------------------------------------------------------
    sets.idle = {}

    --  Damage taken -47%, Physical damage taken -50%
    sets.idle['Normal'] = {
        head        = gear.ArtefactHead,
        body        = race.body,                        -- DT -8%
        hands       = race.hands,                       -- DT -6%
        legs        = race.legs,                        -- DT -7%
        feet        = race.feet,                        -- DT -5%
        neck        = gear.Loricate,                    -- DT -6%
        waist       = "Null Belt",                      -- Magic Evasion +30, Regen +3
        left_ear    = gear.Alabaster,                   -- DT -5%
        right_ear   = "Hearty Earring",                 -- Status resistance
        left_ring   = gear.Murky,                       -- DT -10%
        right_ring  = "Warden's Ring",                  -- PDT -3%
        back        = "Null Shawl",                     -- Magic Evasion +50
    }

    sets.idle['MagicEvasion'] = set_combine(sets.idle['Normal'], {
        neck        = "Warder's Charm +1",              -- Elemental resistance, magic absorption
    })

    --  Lib_COR adds these on top of the idle set
    sets.idle['Refresh'] = {}                           -- Mage subjob.  TODO: Rawhide Mask
    sets.movement        = {                            -- Sneak, Invisible, or Movement Mode "Fast" (Ctrl + F12)
        feet        = "Rayless Socks",                  -- Movement speed +18%
    }
    sets.town            = {
        -- body     = "Councilor's Garb",               -- Movement speed +25% in Adoulin.  Not in the 2026-12-31 export
        feet        = "Rayless Socks",                  -- Movement speed +18%
    }

    --  ----------------------------------------------------------------------------------------------------
    --  Engaged Sets  (OffenseMode options: Normal, Hybrid)
    --  These sets give more than the 25% gear haste cap, so one set is used for all haste levels.
    --  ----------------------------------------------------------------------------------------------------
    --  Damage taken -46%, Physical damage taken -49%
    sets.engaged = {
        head        = gear.ArtefactHead,                -- Haste +8%
        body        = race.body,                        -- DT -8%
        legs        = race.legs,                        -- Haste +9%, DT -7%
        hands       = race.hands,
        feet        = race.feet,
        neck        = "Null Loop",                      -- Accuracy +50, DT -5%
        waist       = "Null Belt",                      -- Accuracy +30.  Dual Wield: see user_customize_melee_set
        left_ear    = gear.Alabaster,                   -- Haste +5%, DT -5%
        right_ear   = "Dominance Earring",              -- DEX +3, Accuracy
        left_ring   = gear.Murky,                       -- DT -10%
        right_ring  = "Warden's Ring",                  -- PDT -3%
        back        = "Null Shawl",                     -- Accuracy +50, Double Attack +7%, Store TP +7
    }

    --  Damage taken -47%, Physical damage taken -50%
    sets.engaged['Hybrid'] = set_combine(sets.engaged, {
        neck        = gear.Loricate,                    -- DT -6%
    })

    --  Goes on top of the Normal and Hybrid engaged sets during Dual Wield
    sets.DualWield = {
        waist       = "Reiki Yotai",                    -- Dual Wield +7, Store TP +4, Accuracy +10
    }

    --  Engaged Mode "Ranged" (Win + D): defence between shots
    sets.engaged['Ranged'] = sets.idle['Normal']

    --  ----------------------------------------------------------------------------------------------------
    --  Precast: Job Abilities
    --  ----------------------------------------------------------------------------------------------------
    sets.precast.JA = {}
    -- TODO: Snake Eye (Lanun Trews), Wild Card (Lanun Bottes), Random Deal (Lanun Frac), Fold (Lanun Gants)

    --  For the full bonus, equip sets.weapons.Ranged (Lanun Knife Path C) before you roll
    sets.precast.CorsairRoll = set_combine(sets.idle['Normal'], {
        neck        = "Regal Necklace",                 -- Phantom Roll +7, duration +20
        --  left_ring = "Luzaf's Ring",
        --  hands = Chasseur's Gants,
        --  head = Lanun Tricorne
    })

    --  ----------------------------------------------------------------------------------------------------
    --  Precast: Quick Draw  (Attack: six elemental shots.  Accuracy: Light Shot and Dark Shot)
    --  ----------------------------------------------------------------------------------------------------
    sets.precast.CorsairShot = {}

    sets.precast.CorsairShot['Attack'] = {
        ammo        = "Bronze Bullet",
        head        = gear.ArtefactHead,                -- Quick Draw +10
        body        = race.body,
        hands       = race.hands,
        legs        = race.legs,
        feet        = race.feet,
        neck        = "Sanctity Necklace",              -- Magic Atk. Bonus +10
        waist       = "Null Belt",
        left_ear    = gear.Alabaster,
        right_ear   = "Hearty Earring",
        left_ring   = "Kishar Ring",                    -- Magic Accuracy +5
        right_ring  = "Metamor. Ring +1",               -- Magic Accuracy
        back        = "Null Shawl",
    }

    --  Light Shot and Dark Shot
    sets.precast.CorsairShot['Accuracy'] = set_combine(sets.precast.CorsairShot['Attack'], {
        neck        = "Null Loop",                      -- Magic Accuracy +50
        hands       = "Rayless Bracers",                -- Magic Accuracy +50
        feet        = "Rayless Socks",                  -- Magic Accuracy +50, AGI +61
    })

    --  ----------------------------------------------------------------------------------------------------
    --  Precast: Fast Cast
    --  ----------------------------------------------------------------------------------------------------
    sets.precast.FC = set_combine(sets.idle['Normal'], {
        left_ring   = "Kishar Ring",                    -- Fast Cast +4%
        right_ring  = "Naji's Loop",                    -- Fast Cast +1%
    })

    --  ----------------------------------------------------------------------------------------------------
    --  Ranged Attack
    --  ----------------------------------------------------------------------------------------------------
    sets.precast.RA = set_combine(sets.idle['Normal'], {
        ammo        = "Bronze Bullet",
        body        = gear.ArtefactBody,                -- Rapid Shot +16
        hands       = "Rayless Bracers",                -- Snapshot +9
        feet        = "Rayless Socks",                  -- Snapshot +7
        neck        = gear.DynamisNeck,                 -- Snapshot +3
    })

    sets.midcast.RA = {
        ammo        = "Bronze Bullet",
        head        = "Oshosi Mask",                    -- Ranged Accuracy +35, AGI +39, Triple Shot +4%, Triple Shot damage +10
        body        = race.body,
        hands       = "Rayless Bracers",                -- Ranged Accuracy +50, Ranged Attack +40, Critical hit rate +8%
        legs        = race.legs,
        feet        = "Rayless Socks",                  -- Ranged Accuracy +50, Ranged Attack +40, AGI +61
        neck        = "Null Loop",                      -- Ranged Accuracy +50
        waist       = "Null Belt",                      -- Ranged Accuracy +30
        left_ear    = gear.Alabaster,
        right_ear   = "Hearty Earring",
        left_ring   = gear.Murky,
        right_ring  = "Warden's Ring",
        back        = "Null Shawl",                     -- Ranged Accuracy +50, Store TP +7
    }

    --  Lib_COR adds this set while Triple Shot is active
    sets.midcast['Triple Shot'] = {}                    -- TODO: body = Chasseur's Frac, hands = Lanun Gants
    --  Oshosi Gloves and Leggings (NQ) are not used.  wsdist, Triple Shot active, ranged attacks + Last Stand:
    --      Ranged Accuracy below the cap: Oshosi loses up to 50%.  At the cap: gloves -2% to +2%, leggings 0% to +3%.

    --  ----------------------------------------------------------------------------------------------------
    --  Weapon Skills
    --  ----------------------------------------------------------------------------------------------------
    --  Melee physical: default set, also used by each weapon skill that has no set below
    sets.precast.WS = {
        head        = gear.ArtefactHead,
        body        = race.body,                        -- Accuracy +40, Attack +40
        legs        = race.legs,                        -- Accuracy +40, Attack +40
        hands       = race.hands,
        feet        = race.feet,
        neck        = "Null Loop",
        waist       = "Null Belt",
        left_ear    = gear.Alabaster,
        right_ear   = "Dominance Earring",
        left_ring   = gear.Murky,
        right_ring  = "Warden's Ring",
        back        = "Null Shawl",
        -- TODO: Moonshade Earring, Nyame armour, Cornelia's Ring, Camulus's Mantle (Weapon skill damage)
    }
    sets.precast.WS['Savage Blade'] = set_combine(sets.precast.WS, {})
    sets.precast.WS['Evisceration'] = set_combine(sets.precast.WS, {})
    sets.precast.WS['Requiescat']   = set_combine(sets.precast.WS, {})

    --  Ranged physical
    local ranged_ws = set_combine(sets.midcast.RA, {})
    sets.precast.WS['Last Stand']  = ranged_ws
    sets.precast.WS['Split Shot']  = ranged_ws
    sets.precast.WS['Sniper Shot'] = ranged_ws
    sets.precast.WS['Slug Shot']   = ranged_ws
    sets.precast.WS['Detonator']   = ranged_ws
    sets.precast.WS['Numbing Shot'] = ranged_ws

    --  Part physical, part fire damage: keep the ranged accuracy, add Magic Atk. Bonus
    sets.precast.WS['Hot Shot'] = set_combine(ranged_ws, {
        neck        = "Sanctity Necklace",
        hands       = race.hands,                       -- Magic Atk. Bonus +35
        feet        = race.feet,                        -- Magic Atk. Bonus +35
    })

    --  Magical
    local magic_ws = set_combine(sets.precast.CorsairShot['Attack'], {})
    sets.precast.WS['Wildfire'] = magic_ws
    sets.precast.WS['Leaden Salute'] = set_combine(magic_ws, {
        head        = "Pixie Hairpin +1",               -- Dark Magic Atk. Bonus +28
    })

    --  Melee magical
    sets.precast.WS['Aeolian Edge'] = magic_ws
end
