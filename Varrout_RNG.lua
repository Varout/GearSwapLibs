--  Ranger gear sets for Varrout.  Uses Lib_RNG.lua.
--  Owned items come from exports/Varrout_wearable_2026-11-13.lua (exported short names).
--  Ranged attack sets (precast and midcast) checked against exports/Varrout_full_2026-12-22.lua.
--  "TODO: not owned" = placeholder best-in-slot item.  It is not in the export.
--      GearSwap does not equip an item you do not have, so these lines do no harm.
--      Replace each one with an owned item, or remove it.
--  Names of items that are not owned are not checked.  Check them against //gs export output.
--
--  Do NOT put ammo in these sets (only exception: melee WS).  Lib_RNG.lua equips ammo from gear.TPAmmo and gear.WSAmmo.

--[[
Varrout's Ranger Merits/Job Points
Group 1:
- 5/5: Sharpshot Recast
- 5/5: Rapid Shot Rate
Group 2:
- 5/5: Snapshot
- 5/5 Recycle Rate

Job Points:     895/2100
Master Level:   0
]]

include('Mote-Globals.lua')
include('Lib_RNG.lua')

--  TODO: set to the macro book, page and lockstyle set you use for RNG
local DEFAULT_MACRO_BOOK = 13
local DEFAULT_MACRO_PAGE = 1
local DEFAULT_LOCKSTYLE_SET = '015'

--  ----------------------------------------------------------------------------------------------------
--  SELECT MACRO BOOK
--  ----------------------------------------------------------------------------------------------------
function select_default_macro_book()
    set_macro_page(DEFAULT_MACRO_PAGE, DEFAULT_MACRO_BOOK)

    send_command('wait 2; input /lockstyleset ' .. DEFAULT_LOCKSTYLE_SET)
end

--  ----------------------------------------------------------------------------------------------------
--  GEAR SETS
--  ----------------------------------------------------------------------------------------------------
function init_gear_sets()
    --  ----------------------------------------------------------------------------------------------------
    --   Weapons and Ammo
    --  ----------------------------------------------------------------------------------------------------
    --  One line for each ranged weapon.  type: 'Gun', 'Xbow' or 'Bow' (selects the ammo and the True Shot range).
    --  Set the ammo for each type in gear.TPAmmo (ranged attacks) and gear.WSAmmo (WS) below.
    --  If one weapon needs different ammo, add RA, WS or MagicWS to its line, for example:
    --      ["Some Bow"] = { type = 'Bow', RA = "Some Arrow" },
    --  distance_plus (optional): the DistancePlus command to send when a weapon set with this weapon is selected:
    --      'dp gun', 'dp xbow' or 'dp bow'
    gear.RangedWeapons = {
        -- ['Fomalhaut']    = { type = 'Gun' },     --  TODO: not owned
        -- ['Armageddon']   = { type = 'Gun' },     --  TODO: not owned
        -- ['Gastraphetes'] = { type = 'Xbow' },    --  TODO: not owned
        -- ['Gandiva']      = { type = 'Bow' },     --  TODO: not owned
        ["Gleti's Crossbow"] = { type = 'Xbow', distance_plus = 'dp xbow' },
        ["Mpaca's Bow"]      = { type = 'Bow', distance_plus = 'dp bow' },
    }

    --  Magian bow with TP Bonus +1000, for the Naegling weapon set.
    --  The name must be the exact item name: "Accipiter", "Sparrowhawk +3" or "Sparrowhawk +2".
    gear.TPBonusBow = "Accipiter"

    --  A ranged weapon without an entry above: the lib does not change the ammo, and gives one chat message.
    --  Set this to false to stop the message.
    options.unlisted_weapon_warning = false

    --  Ammo to use only with Unlimited Shot.  Without Unlimited Shot, Lib_RNG.lua stops any
    --  ranged attack, ranged WS or ammo ability that would shoot it.
    --  With Unlimited Shot, equip this ammo by hand.  The lib then does not swap it out.
    --  Use the full item name (as in player.equipment.ammo), not the short export name.
    gear.DoNotShoot = S{
        "Hauksbok Bullet",
        "Hauksbok Arrow",
        "Hauksbok Bolt",
        "Animikii Bullet",
    }

    --  TP ammo: when the ammo slot is empty, Lib_RNG.lua equips this ammo for the ranged weapon type,
    --  if you have some.
    --  The weapon type comes from gear.RangedWeapons.  A bow that is not listed there is found automatically.
    --  A gun or crossbow that is not listed needs an entry (type only is enough), for example:
    --      ['Some Gun'] = { type = 'Gun' },
    gear.TPAmmo = {
        Bow     = "Horn Arrow",       --  TODO: change to the arrow you use
        Xbow    = "Crossbow Bolt",      --  TODO: change to the bolt you use
        Gun     = "Chrono Bullet",      --  TODO: change to the bullet you use
    }

    --  Ranged WS ammo for each weapon type.  Lib_RNG.lua uses the first one of these that you have:
    --      1. Named WS (for example ['Last Stand'])
    --      2. WS / MagicWS in the gear.RangedWeapons entry for the weapon
    --      3. Physical (also Hybrid WS: Hot Shot, Flaming Arrow) or Magic (Trueflight, Wildfire)
    --      4. The RA ammo (gear.RangedWeapons RA, or gear.TPAmmo)
    --  Ammo in gear.DoNotShoot here stops the WS when Unlimited Shot is not active.
    --  UnlimitedShot: used for every ranged WS while Unlimited Shot is active (if you have some).
    --  It can be gear.DoNotShoot ammo.  After the WS, the lib puts the TP ammo back on.
    gear.WSAmmo = {
        Bow = {
            Physical        = "Horn Arrow",             --  TODO: change to the arrow you use
            Magic           = "Horn Arrow",             --  TODO
            UnlimitedShot   = "Hauksbok Arrow",
            --  ["Jishnu's Radiance"] = "...",
        },
        Xbow = {
            Physical        = "Crossbow Bolt",          --  TODO
            Magic           = "Crossbow Bolt",          --  TODO
            UnlimitedShot   = "Hauksbok Bolt",
        },
        Gun = {
            Physical        = "Chrono Bullet",          --  TODO
            Magic           = "Devastating Bullet",     --  TODO
            UnlimitedShot   = "Hauksbok Bullet",        --  Or "Animikii Bullet"
            --  ['Last Stand'] = "...",
        },
    }

    --  Weapon sets: Win + Q / Win + E cycle through them in this order
    --  The set names are labels.  The range item name selects the gear.RangedWeapons entry (ammo, True Shot).
    state.WeaponSet:options('Bow', 'Gun', 'Xbow', 'Naegling')

    --  Weapon sets that use the melee engaged sets.  All other weapon sets use sets.engaged['Ranged'].
    gear.MeleeWeaponSets = S{'Naegling'}

    sets.WeaponSet = {}
    sets.WeaponSet['Bow'] = {
        -- main        = { name = "Kustawi +1", augments = {'Path: A',}},  --  TODO: not owned
        main        = "Perun +1",
        sub         = "Nusku Shield",
        range       = "Mpaca's Bow",
    }
    sets.WeaponSet['Gun'] = set_combine(sets.WeaponSet['Bow'], {
        main        = "Perun +1",
        sub         = "Nusku Shield",
        range       = "Fomalhaut",                                      --  TODO: not owned.  Or "Armageddon".
    })
    sets.WeaponSet['Xbow'] = set_combine(sets.WeaponSet['Bow'], {
        main        = "Perun +1",
        sub         = "Nusku Shield",
        range       = "Gleti's Crossbow",
    })
    --  Savage Blade.  The bow lets Savage Blade equip Hauksbok Arrow.
    --  Do not put non-arrow ammo (for example Coiste Bodhar) in the melee sets: it removes the bow and resets TP.
    sets.WeaponSet['Naegling'] = {
        main        = "Naegling",
        sub         = "Nusku Shield",
        range       = gear.TPBonusBow,
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Job Specific Armour (names from exports/Varrout_wearable_2026-12-31.lua)
    --  ----------------------------------------------------------------------------------------------------
    gear.ArtefactHead   = "Orion Beret +1"          --  Rapid Shot+14
    gear.ArtefactBody   = "Orion Jerkin +1"         --  Camouflage duration +100
    gear.ArtefactHands  = "Orion Bracers +4"        --  Barrage+3, Barrage accuracy+32, Shadowbind+16, Rng.Acc.+58
    gear.ArtefactLegs   = "Orion Braccae +1"        --  Sharpshot+12
    gear.ArtefactFeet   = "Orion Socks +2"          --  Scavenge+9, movement speed +12%

    gear.RelicHead      = "Arcadian Beret +4"       --  Rapid Shot+14, Recycle+38, Rng.Acc.+42, Rng.Atk.+72
    gear.RelicBody      = "Arc. Jerkin +2"          --  Rapid Shot+14, "Double Shot" damage +9.  Augment with 5/5 Snapshot merits: Double Shot+5%, always on
    gear.RelicHands     = "Arc. Bracers +2"         --  Snapshot+5
    gear.RelicLegs      = "Arc. Braccae +3"         --  Snapshot+7, WSD+10%, enhances Eagle Eye Shot
    gear.RelicFeet      = "Arcadian Socks +3"       --  Rapid Shot+10, crit. rate +8%, Rng.Atk.+81, enhances Stealth Shot

    gear.EmpyreanHead   = "Amini Gapette +3"
    gear.EmpyreanBody   = "Amini Caban +3"
    gear.EmpyreanHands  = "Amini Glove. +3"
    gear.EmpyreanLegs   = "Amini Bragues +3"
    gear.EmpyreanFeet   = "Amini Bottillons +3"

    gear.EmpyreanEarring = "Amini Earring +1"       --  Owned: Accuracy+11, Mag. Acc.+11
    --  Scout's Gorget +1, Rank: 15.  Base: Rng.Acc.+20, Mag. Acc.+20, Snapshot+3.
    --  Path A at R20 (max): AGI+20, Store TP+6, Physical damage limit +8%.  R15 has less: check the item in game.
    gear.DynamisNeck    = "Scout's Gorget +1"       --  TODO: change to "Scout's Gorget +2" when owned

    --  Ambuscade capes (Belenus's Cape).  Augments are from exports/Varrout_wearable_2026-12-29.lua.
    --  If you add augments to a cape, update its line here: GearSwap must match the augments.
    --  TODO: finish WS (no damage taken augment), MagicWS (no AGI+10) and MeleeWS (STR+9, max is +10).
    gear.AmbuCape = {}
    gear.AmbuCape['RA']         = { name="Belenus's Cape", augments={'AGI+20','Rng.Acc.+20 Rng.Atk.+20','AGI+10','"Store TP"+10','Damage taken-5%',}}
    gear.AmbuCape['WS']         = { name="Belenus's Cape", augments={'AGI+20','Rng.Acc.+20 Rng.Atk.+20','AGI+10','Weapon skill damage +10%',}}
    gear.AmbuCape['MagicWS']    = { name="Belenus's Cape", augments={'AGI+20','Mag. Acc+20 /Mag. Dmg.+20','Weapon skill damage +10%','Damage taken-5%',}}
    gear.AmbuCape['Snapshot']   = { name="Belenus's Cape", augments={'"Snapshot"+10',}}
    gear.AmbuCape['MeleeWS']    = { name="Belenus's Cape", augments={'STR+20','Accuracy+20 Attack+20','STR+9','Weapon skill damage +10%','Damage taken-5%',}}
    --  Null Shawl (Store TP+7, DA+7) for melee TP.  wsdist, ML0 /WAR: 3-4% more DPS than a Store TP+10 cape, equal to a DA+10% cape
    gear.AmbuCape['MeleeTP']    = "Null Shawl"

    --  ----------------------------------------------------------------------------------------------------
    --   Other Armour (owned unless marked)
    --  ----------------------------------------------------------------------------------------------------
    --  Nyame Rank: 25
    gear.NyameHead  = { name = "Nyame Helm",      augments = {'Path: B',}}
    gear.NyameBody  = { name = "Nyame Mail",      augments = {'Path: B',}}
    gear.NyameHands = { name = "Nyame Gauntlets", augments = {'Path: B',}}
    gear.NyameLegs  = { name = "Nyame Flanchard", augments = {'Path: B',}}
    gear.NyameFeet  = { name = "Nyame Sollerets", augments = {'Path: B',}}

    gear.MalignanceHead  = "Malignance Chapeau"     --  TODO: not owned
    gear.MalignanceBody  = "Malignance Tabard"      --  TODO: not owned
    gear.MalignanceHands = "Malignance Gloves"
    gear.MalignanceLegs  = "Malignance Tights"
    gear.MalignanceFeet  = "Malignance Boots"

    --  Ikenga Rank: 0
    gear.IkengaHead  = "Ikenga's Hat"
    gear.IkengaBody  = "Ikenga's Vest"
    gear.IkengaHands = "Ikenga's Gloves"
    gear.IkengaLegs  = "Ikenga's Trousers"
    gear.IkengaFeet  = "Ikenga's Clogs"

    --  DEX+57, Rng.Acc.+50, Rng.Atk.+40, Snapshot+9, critical hit rate +8%, DT-3%
    gear.RaylessHands = "Rayless Bracers"
    --  AGI+61, Rng.Acc.+50, Rng.Atk.+40, Snapshot+7, movement speed +18%, DT-2%
    gear.RaylessFeet  = "Rayless Socks"

    gear.Moonshade  = { name = "Moonshade Earring", augments = {'Accuracy+4','TP Bonus +250',}}
    gear.Sailfi     = { name = "Sailfi Belt +1", augments = {'Path: A',}}
    gear.Murky      = { name = "Murky Ring", augments = {'Path: A',}}

    --  Elemental WS waist pieces.  Lib_RNG.lua selects the better one.
    gear.Obi        = { waist = "Hachirin-no-Obi" }
    --  TODO: not owned.  When owned, change to: gear.Orpheus = { waist = "Orpheus's Sash" }
    --  It must be nil until then: if not, the lib can select the sash in place of the obi, and the waist does not change.
    gear.Orpheus    = nil

    --  ----------------------------------------------------------------------------------------------------
    --   Utility Sets
    --  ----------------------------------------------------------------------------------------------------
    sets.movement = {
        feet        = gear.RaylessFeet,             --  Movement speed +18%, DT-2% (keeps Nyame legs on in the idle set)
    }

    sets.town = set_combine(sets.movement, {})

    sets.buff = {}
    sets.buff['Doom'] = {
        waist       = "Gishdubar Sash",
    }
    --  No sets.buff['Camouflage'] on purpose: the lib locks the body slot for as long as Camouflage is active.
    --  sets.precast.JA['Camouflage'] equips the Orion body when you use the ability, for the duration bonus.
    --  Barrage+3.  Accuracy for Barrage: 58 + 32 = 90 (Amini hands: 62).  No Rng.Atk. (Amini hands: +62).
    sets.buff['Barrage'] = {
        hands       = gear.ArtefactHands,
    }
    --  More Double Shot while the ability is active.  The other NQ Oshosi pieces give no gain here.
    sets.buff['Double Shot'] = {
        --  No head piece: Arcadian Beret stays on (Recycle).  Oshosi Mask is now on Pneuma
        body        = "Oshosi Vest",                --  "Double Shot"+7%, Store TP+7
    }

    --  Equipped when the target is in the True Shot range for the weapon type.
    --  The lib equips it on top of sets.midcast.RA (both modes) and on top of ranged WS sets.
    --  Owned "True Shot" armour: Amini Bragues +3 (+8) and Tellen Belt (+5).  Both are already in sets.midcast.RA.
    --  Empty on purpose:
    --      RA Accuracy mode keeps Null Belt (Rng.Acc.+30) in place of Tellen Belt.
    --      WS sets keep Fotia Belt and Nyame legs until a wsdist sim shows True Shot gear is better.
    --  Upgrades (level 99, from res/items.lua): Osh. Trousers +1 (+5), Nisroch Jerkin (+5)
    sets.TrueShot = {}

    --  ----------------------------------------------------------------------------------------------------
    --   Idle
    --  ----------------------------------------------------------------------------------------------------
    --  One idle set: DT to the -50% cap first, then Magic Evasion in all other slots.
    --  DT values are from the comments in Varrout_WAR.lua.  Check the total in game.
    --      Nyame (5 pieces)    -38% DT
    --      Murky Ring          -10% DT
    --      Alabaster Earring   DT (gets the total past -50%)
    sets.idle = {
        head        = gear.NyameHead,
        body        = gear.NyameBody,
        hands       = gear.NyameHands,
        legs        = gear.NyameLegs,
        feet        = gear.NyameFeet,
        right_ear   = { name = "Alabaster Earring", augments = {'Path: A',}},
        right_ring  = gear.Murky,
        --  Magic Evasion / resistance (same pieces as the Varrout_WAR.lua Magic Evasion idle set)
        neck        = { name = "Warder's Charm +1", augments = {'Path: A',}},
        waist       = "Null Belt",
        left_ear    = "Hearty Earring",
        left_ring   = "Shadow Ring",
        back        = "Null Shawl",
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Engaged
    --  ----------------------------------------------------------------------------------------------------
    --  Set order (Mote-Include): sets.engaged['DW'][OffenseMode][haste group]
    --  Haste groups: LowHaste, MidHaste, HighHaste, MaxHaste (Lib_RNG.lua)
    --  Melee weapon sets only (Naegling).
    sets.engaged = {
        head        = gear.NyameHead,               --  TODO: gear.MalignanceHead when owned
        body        = gear.NyameBody,               --  TODO: gear.MalignanceBody when owned
        hands       = gear.MalignanceHands,
        legs        = gear.EmpyreanLegs,            --  Was Malignance Tights.  With Sherida Earring: +3% to +5% DPS (wsdist)
        feet        = gear.MalignanceFeet,
        neck        = "Null Loop",
        waist       = gear.Sailfi,
        left_ear    = "Sherida Earring",            --  Double Attack+5%, Store TP+5.  Was Telos Earring
        right_ear   = "Dedition Earring",
        left_ring   = "Chirich Ring +1",
        right_ring  = "Ilabrat Ring",
        back        = gear.AmbuCape['MeleeTP'],     --  Null Shawl: no Belenus's Cape needed
    }
    --  Amini hands (DT-11%) and legs (DT-13%) have more DT than Malignance, with similar Accuracy and Store TP
    sets.engaged['Hybrid'] = set_combine(sets.engaged, {
        hands       = gear.EmpyreanHands,
        legs        = gear.EmpyreanLegs,
        right_ring  = gear.Murky,
    })

    --  /NIN or /DNC.  TODO: add Dual Wield gear for each haste group
    sets.engaged['DW'] = set_combine(sets.engaged, {})
    sets.engaged['DW']['Hybrid'] = set_combine(sets.engaged['Hybrid'], {})

    --  Engaged with a ranged weapon set (any set not in gear.MeleeWeaponSets)
    sets.engaged['Ranged'] = sets.idle

    --  ----------------------------------------------------------------------------------------------------
    --   Precast: Job Abilities
    --  ----------------------------------------------------------------------------------------------------
    sets.precast.JA = {}
    sets.precast.JA['Bounty Shot']    = { hands = gear.EmpyreanHands }
    sets.precast.JA['Camouflage']     = { body  = gear.ArtefactBody }
    sets.precast.JA['Scavenge']       = { feet  = gear.ArtefactFeet }
    sets.precast.JA['Shadowbind']     = { hands = gear.ArtefactHands }
    sets.precast.JA['Sharpshot']      = { legs  = gear.ArtefactLegs }
    sets.precast.JA['Eagle Eye Shot'] = { legs  = gear.RelicLegs }
    sets.precast.JA['Velocity Shot']  = { body  = gear.EmpyreanBody }
    sets.precast.JA['Unlimited Shot'] = { feet  = gear.EmpyreanFeet }

    --  Utsusemi etc.  Fast Cast only.
    sets.precast.FC = {
        hands       = "Leyline Gloves",             --  Fast Cast+8%
        neck        = "Baetyl Pendant",
        left_ear    = "Loquac. Earring",
        right_ear   = "Etiolation Earring",
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Precast: Ranged Attack
    --  ----------------------------------------------------------------------------------------------------
    --  Snapshot first, then Rapid Shot.  Snapshot cap: 70% (gear + merits + Flurry).
    --  Stats are from Windower res/items.lua (base, no augments).  Items from exports/Varrout_wearable_2026-12-29.lua.
    --  Snapshot: Amini head 9, Oshosi body 12, Rayless hands 9, Oshosi legs 10, Rayless feet 7, Crepuscular Ring 3,
    --      Scout's Gorget +1 3, cape 10 = 63.  Merits 5/5 (2% each) +10 = 73
    --  Relic hands (Snapshot+5) and legs (Snapshot+7) are lower than Rayless hands and Oshosi legs: not used.
    --  TODO: when owned: neck "Scout's Gorget +2" (Snapshot+4), waist "Yemaya Belt"
    sets.precast.RA = {
        head        = gear.EmpyreanHead,            --  Snapshot+9 (Ikenga's Hat: +6)
        body        = "Oshosi Vest",                --  Snapshot+12 (Ikenga's Vest: +9)
        hands       = gear.RaylessHands,            --  Snapshot+9 (Ikenga's Gloves: +7)
        legs        = "Oshosi Trousers",            --  Snapshot+10 (Ikenga's Trousers: +8)
        feet        = gear.RaylessFeet,             --  Snapshot+7 (Ikenga's Clogs: +5)
        neck        = gear.DynamisNeck,             --  Snapshot+3
        left_ring   = "Crepuscular Ring",           --  Snapshot+3
        back        = gear.AmbuCape['Snapshot'],    --  Snapshot+10
    }
    --  Extra Snapshot over the cap is changed to Rapid Shot.  Rapid Shot is not part of the 70% cap.
    --  The Amini set bonus is not used here: it lets Rapid Shot deal double damage at times, and does not decrease the delay.
    --  Flurry I (+15): 73 + 15 = 88.  Relic head replaces Amini head (Snapshot+9), relic feet replace Rayless feet
    --  (Snapshot+7): 72.  Rapid Shot+24.
    sets.precast.RA['Flurry1'] = set_combine(sets.precast.RA, {
        head        = gear.RelicHead,               --  Rapid Shot+14 (same as Orion Beret +1).  Also the midcast head
        feet        = gear.RelicFeet,               --  Rapid Shot+10
    })
    --  Flurry II (+30): 73 + 30 = 103.  The same head and feet, and relic body replaces Oshosi body (Snapshot+12): 75.
    --  Rapid Shot+38.
    sets.precast.RA['Flurry2'] = set_combine(sets.precast.RA, {
        head        = gear.RelicHead,               --  Rapid Shot+14 (same as Orion Beret +1).  Also the midcast head
        body        = gear.RelicBody,               --  Rapid Shot+14
        feet        = gear.RelicFeet,               --  Rapid Shot+10
    })

    --  ----------------------------------------------------------------------------------------------------
    --   Midcast: Ranged Attack
    --  ----------------------------------------------------------------------------------------------------
    --  Normal: Store TP first.  Store TP total: 11+11+12+7 (armour) +4 (belt) +5+8 (ears) +6 (ring) +10 (back) = 74, plus the neck (R20: +6)
    --  Malignance Gloves (Store TP+12) and Boots (+9) have more Store TP, but no Rng.Atk.: not used.
    --  Arcadian Beret with 5/5 Recycle merits: +9% compared with Ikenga's Hat (wsdist, TP included)
    sets.midcast.RA = {
        head        = gear.RelicHead,               --  50 TP each time Recycle procs (92% rate).  Rng.Acc.+42, Rng.Atk.+72
        body        = gear.IkengaBody,              --  Store TP+11, Rng.Acc.+40, Rng.Atk.+40
        hands       = gear.EmpyreanHands,           --  Store TP+11, Rng.Acc.+62, Rng.Atk.+62, DT-11%
        legs        = gear.EmpyreanLegs,            --  Store TP+12, Rng.Acc.+63, Rng.Atk.+73, "True Shot"+8, crit. rate +6%, DT-13%
        feet        = gear.IkengaFeet,              --  Store TP+7,  Rng.Acc.+40, Rng.Atk.+40.  Arcadian Socks +3: +9% damage, -3% TP, equal in total (wsdist)
        neck        = gear.DynamisNeck,             --  Rng.Acc.+20, AGI, Store TP, Physical damage limit
        waist       = "Tellen Belt",                --  AGI+5, "True Shot"+5, Store TP+4.  R15 Path A: Rng.Acc.+15 (R20+: Rng.Atk., R25+: Enmity-)
        left_ear    = "Telos Earring",              --  Store TP+5, Rng.Acc.+10, Rng.Atk.+10
        right_ear   = "Dedition Earring",           --  Store TP+8, Rng.Acc.-10, Rng.Atk.-10
        left_ring   = "Crepuscular Ring",           --  Store TP+6, Rng.Acc.+10 (Ilabrat Ring: Store TP+5, its Attack is melee only)
        right_ring  = "Regal Ring",                 --  STR+10, AGI+10, Rng.Atk.+20.  For more Store TP: "Varar Ring +1" (Store TP+6, Rng.Acc.+10)
        back        = gear.AmbuCape['RA'],          --  AGI+30, Store TP+10, Rng.Acc.+20, Rng.Atk.+20
    }
    --  Rng.Acc. over the Normal set: Amini head +19, body +24, feet +20, Null Loop +30, Null Belt +15, Crep. Earring +20,
    --  Cacoethic Ring +15, Null Shawl +30 = +173
    sets.midcast.RA['Accuracy'] = set_combine(sets.midcast.RA, {
        head        = gear.EmpyreanHead,            --  Rng.Acc.+61
        body        = gear.EmpyreanBody,            --  Rng.Acc.+64
        feet        = gear.EmpyreanFeet,            --  Rng.Acc.+60
        neck        = "Null Loop",                  --  Rng.Acc.+50, DT-5% (Scout's Gorget +1: Rng.Acc.+20)
        waist       = "Null Belt",                  --  Rng.Acc.+30 (Tellen Belt R15: Rng.Acc.+15, AGI+5)
        right_ear   = "Crep. Earring",              --  Rng.Acc.+10, Store TP+5 (in place of Dedition: Rng.Acc.-10)
        right_ring  = "Cacoethic Ring",             --  Rng.Acc.+15.  Owned, but not in the 2026-12-31 wearable export
        back        = "Null Shawl",                 --  Rng.Acc.+50 (RA cape: +20)
    })
    --  Empyrean weapon (Armageddon or Gandiva) with Aftermath Lv.3 only: critical hit set.  It goes on top of the set above.
    --  Critical hit rate: body 8, hands 8, legs 6, ear 3 = 25%
    sets.midcast.RA['Aftermath'] = {
        body        = "Clemen. Hara.",              --  Critical hit rate +8%, Rng.Acc.+42, Rng.Atk.+42, DT-8%
        hands       = gear.RaylessHands,            --  Critical hit rate +8%
        legs        = gear.EmpyreanLegs,            --  Critical hit rate +6%
        left_ear    = gear.EmpyreanEarring,         --  Critical hit rate +3% (augment)
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Weapon Skills
    --  ----------------------------------------------------------------------------------------------------
    --  WS sets have 'Normal' and 'Accuracy'.  Ranged Mode 'Accuracy' selects the Accuracy WS sets.
    sets.precast.WS = {
        head        = gear.NyameHead,
        body        = gear.NyameBody,
        hands       = gear.NyameHands,
        legs        = gear.NyameLegs,
        feet        = gear.NyameFeet,
        neck        = gear.DynamisNeck,
        waist       = "Fotia Belt",
        left_ear    = gear.Moonshade,
        right_ear   = "Ishvara Earring",
        left_ring   = "Epaminondas's Ring",
        right_ring  = "Regal Ring",
        back        = gear.AmbuCape['WS'],
    }
    sets.precast.WS['Normal']   = sets.precast.WS
    sets.precast.WS['Accuracy'] = set_combine(sets.precast.WS, {
        neck        = "Null Loop",
        waist       = "Null Belt",
        back        = "Null Shawl",                 --  Rng.Acc.+50 (WS cape: +20)
    })

    --  Physical ranged, single hit, AGI: Last Stand, Coronach, Sniper Shot, Slug Shot, Split Shot
    sets.precast.WS['Physical'] = {}
    --  Nyame legs R25: 1-3% more than Arc. Braccae +3 (wsdist, bow WS).
    --  Amini feet +3: WSD+12%, AGI+56.  Only in the ranged sets: they have no Attack or Mag.Atk.Bns.
    sets.precast.WS['Physical']['Normal']   = set_combine(sets.precast.WS['Normal'],   { feet = gear.EmpyreanFeet })
    sets.precast.WS['Physical']['Accuracy'] = set_combine(sets.precast.WS['Accuracy'], { feet = gear.EmpyreanFeet })

    --  Magical ranged: Trueflight (light), Wildfire (fire).  The lib adds the obi.
    sets.precast.WS['Magic'] = {}
    sets.precast.WS['Magic']['Normal'] = set_combine(sets.precast.WS['Normal'], {
        neck        = "Baetyl Pendant",             --  TODO: Scout's Gorget +2 when owned
        waist       = "Eschan Stone",               --  Mag.Atk.Bns.+7.  The lib changes it to Hachirin-no-Obi when the day or weather matches
        --  TODO: Skrymir Cord +1 or Orpheus's Sash when owned
        left_ear    = gear.Moonshade,
        right_ear   = "Hecate's Earring",           --  Mag.Atk.Bns.+6.  RNG cannot wear Malignance Earring.  TODO: Friomisi Earring when owned
        left_ring   = "Regal Ring",                 --  AGI+10.  RNG cannot wear Freke Ring.  TODO: Dingir Ring when owned
        right_ring  = "Epaminondas's Ring",
        back        = gear.AmbuCape['MagicWS'],
    })
    sets.precast.WS['Magic']['Accuracy'] = set_combine(sets.precast.WS['Magic']['Normal'], {
        right_ear   = gear.EmpyreanEarring,         --  Mag. Acc.+11
        back        = "Null Shawl",                 --  Mag. Acc.+50 (MagicWS cape: +20)
    })

    --  Critical hit ranged: Jishnu's Radiance (bow, 80% DEX).  TODO: add more crit gear
    --  Critical hit rate: Rayless hands +8% (also DEX+57), Amini legs +6%
    --  Amini body: 7-9% more Jishnu's Radiance damage than Nyame body with Velocity Shot active (wsdist)
    --  Amini feet: 2% more than Arcadian Socks +3.  Amini legs: 5% more than Arc. Braccae +3 (wsdist)
    sets.precast.WS['Crit'] = {}
    sets.precast.WS['Crit']['Normal'] = set_combine(sets.precast.WS['Physical']['Normal'], {
        body        = gear.EmpyreanBody,
        hands       = gear.RaylessHands,
        legs        = gear.EmpyreanLegs,
    })
    sets.precast.WS['Crit']['Accuracy'] = set_combine(sets.precast.WS['Physical']['Accuracy'], {
        body        = gear.EmpyreanBody,
        hands       = gear.RaylessHands,
        legs        = gear.EmpyreanLegs,
    })

    --  Marksmanship (Gun / Xbow)
    sets.precast.WS['Last Stand']       = sets.precast.WS['Physical']
    sets.precast.WS['Coronach']         = sets.precast.WS['Physical']
    sets.precast.WS['Sniper Shot']      = sets.precast.WS['Physical']
    sets.precast.WS['Slug Shot']        = sets.precast.WS['Physical']
    sets.precast.WS['Split Shot']       = sets.precast.WS['Physical']
    sets.precast.WS['Detonator']        = sets.precast.WS['Physical']
    sets.precast.WS['Blast Shot']       = sets.precast.WS['Physical']
    sets.precast.WS['Heavy Shot']       = sets.precast.WS['Physical']
    sets.precast.WS['Numbing Shot']     = sets.precast.WS['Physical']
    sets.precast.WS['Hot Shot']         = sets.precast.WS['Magic']       --  Hybrid
    sets.precast.WS['Trueflight']       = sets.precast.WS['Magic']
    sets.precast.WS['Wildfire']         = sets.precast.WS['Magic']

    --  Archery (Bow)
    sets.precast.WS["Jishnu's Radiance"] = sets.precast.WS['Crit']
    sets.precast.WS['Apex Arrow']        = sets.precast.WS['Physical']
    sets.precast.WS['Empyreal Arrow']    = sets.precast.WS['Physical']
    sets.precast.WS['Namas Arrow']       = sets.precast.WS['Physical']
    sets.precast.WS['Refulgent Arrow']   = sets.precast.WS['Physical']
    sets.precast.WS['Piercing Arrow']    = sets.precast.WS['Physical']
    sets.precast.WS['Dulling Arrow']     = sets.precast.WS['Physical']
    sets.precast.WS['Sidewinder']        = sets.precast.WS['Physical']
    sets.precast.WS['Blast Arrow']       = sets.precast.WS['Physical']
    sets.precast.WS['Arching Arrow']     = sets.precast.WS['Physical']
    sets.precast.WS['Flaming Arrow']     = sets.precast.WS['Magic']      --  Hybrid

    --  Melee: Sword (Naegling).  STR, WSD.
    sets.precast.WS['Savage Blade'] = {}
    sets.precast.WS['Savage Blade']['Normal'] = set_combine(sets.precast.WS['Normal'], {
        --  A melee WS does not use up the ammo.  The DoNotShoot check applies only to ranged actions.
        --  After the WS, Lib_RNG.lua puts the TP ammo (gear.TPAmmo) back on.
        --  With a gun or crossbow in the range slot, Lib_RNG.lua keeps the equipped ammo (an arrow removes the gun and resets TP).
        ammo        = "Hauksbok Arrow",
        neck        = "Rep. Plat. Medal",
        waist       = gear.Sailfi,
        right_ear   = "Ishvara Earring",
        right_ring  = "Regal Ring",                 --  Was Sroda Ring: -28% to +3% against Regal Ring, depends on accuracy (wsdist)
        back        = gear.AmbuCape['MeleeWS'],
    })
    sets.precast.WS['Savage Blade']['Accuracy'] = set_combine(sets.precast.WS['Savage Blade']['Normal'], {
        neck        = "Null Loop",
        right_ear   = gear.EmpyreanEarring,         --  Accuracy+11 (in place of Ishvara Earring)
        back        = "Null Shawl",                 --  Accuracy+50 (MeleeWS cape: +20)
    })
end
