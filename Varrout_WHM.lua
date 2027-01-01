include('Mote-Globals.lua')
include('Lib_WHM.lua')

characterPocketMode = false
AllowAutoAwakeOverride = false
ShowMeleeLockOverride = true

local IDLE_REFRESH = 'Refresh'
local IDLE_MAGIC_EVASION = 'MagicEvasion'
local IDLE_RESIST_SILENCE = 'ResSilence'

local function weapon(weapon_name)
    return { name = weapon_name, priority = 10 }
end

local function sub(sub_name)
    return { name = sub_name, priority = 5}
end

--  ----------------------------------------------------------------------------------------------------
--  SELECT MACRO BOOK
--  ----------------------------------------------------------------------------------------------------
function select_default_macro_book()
    -- Default macro set/book
    set_macro_page(1, 4)
    send_command('wait 2; input /lockstyleset 003')
end

--  ----------------------------------------------------------------------------------------------------
--  GEAR SETS
--  ----------------------------------------------------------------------------------------------------
function init_gear_sets()
    mains = {
        --  Clubs
        Aeonic        = weapon('Tishtrya'),
        Beneficus     = weapon('Beneficus'),        -- Enhancing Maigc +15
        Bolelabunga   = weapon('Bolelabunga'),      -- Regen Potency +10%
        Daybreak      = weapon('Daybreak'),         -- +50 Light Elemental Damage, Dispelga
        Empyrean      = weapon('Gambanteinn'),      -- Cursna +100
        Gada          = weapon('Gada'),             -- Enhancing Magic Duration +6%
        MesyoshiRod   = weapon('Mes\'yohi Rod'),    -- Banish Effect vs Undead +8
        Mythic        = weapon('Yagrush'),          -- Area of Effect -na/erase
        Prime         = weapon('Lorg Mor'),         -- Dagda, -07% DT (Stage 4)
        RaeticRod     = weapon('Raetic Rod +1'),    -- Cure +23%, Cure Pot. II +10, Cure +50
        Relic         = weapon('Mjollnir'),         -- Randgrith
        VadoseRod     = weapon('Vadose Rod'),       -- Healing Magic cast time -5%
        --  Staves
        Ababinili     = weapon('Ababinili +1'),     -- Cure Cast Time -11%
        BoonwellStaff = weapon('Boonwell Staff'),   -- hMP +18
        Oranyan       = weapon('Oranyan'),          -- Fast Cast +7%
        MpacasStaff   = weapon('Mpaca\'s Staff'),   -- Refresh +2
    }

    subs = {
        --  Grips
        AriesianGrip   = sub('Ariesian Grip'),      -- hMP +1
        ClerisyStrap   = sub('Clerisy Strap'),      -- Fast Cast +2%
        EnkiStrap      = sub('Enki Strap'),         -- Magic Accuracy +10
        --  Shields
        AmmurapiShield = sub('Ammurapi Shield'),    -- Enhancing magic duration +10%
        ArchdukeShield = sub('Archduke\'s Shield'), -- Refresh +1
        Culminus       = sub('Culminus'),           -- Spell Interruption Down 10%
        DiamondAspis   = sub('Diamond Aspis'),      -- VIT +30, Self Ability Duration +25%
        GenmeiShield   = sub('Genmei Shield'),
    }

    --  JSE Armour
    gear.ArtefactHead  = "Theophany Cap +4"
    gear.ArtefactBody  = "Theophany Bliaut +4"
    gear.ArtefactHands = "Theophany Mitts +4"
    gear.ArtefactLegs  = "Theophany Pantaloons +4"
    gear.ArtefactFeet  = "Theophany Duckbills +4"

    gear.RelicHead  = "Piety Cap +3"
    gear.RelicBody  = "Piety Bliaut +4"
    gear.RelicHands = "Piety Mitts +3"
    gear.RelicLegs  = "Piety Pantaloons +3"
    gear.RelicFeet  = "Piety Duckbills +4"

    gear.EmpyreanHead  = "Ebers Cap +3"
    gear.EmpyreanBody  = "Ebers Bliaut +3"
    gear.EmpyreanHands = "Ebers Mitts +3"
    gear.EmpyreanLegs  = "Ebers Pantaloons +3"
    gear.EmpyreanFeet  = "Ebers Duckbills +3"

    gear.EmpyreanEarring = "Ebers Earring +1"
    gear.DynamisNeck     = "Cleric's Torque +2"

    gear.AmbuscadeCapeIdle = { name="Alaunus's Cape", augments={'MND+20','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','Enmity -10','Occ. inc. resist. to stat. ailments+10',}}
    gear.AmbuscadeCapeFC   = { name="Alaunus's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20','Mag. Acc.+10','"Fast Cast"+10','Spell interruption rate down-10%',}}
    gear.AmbuscadeMagicAcc = gear.AmbuscadeCapeFC
    gear.AmbuscadeCapeCure = { name="Alaunus's Cape", augments={'MND+20','Eva.+20 /Mag. Eva.+20','MND+10','"Cure" potency +10%','Spell interruption rate down-10%',}}
    gear.AmbuscadeCapeTP   = { name="Alaunus's Cape", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dbl.Atk."+10','System: 1 ID: 640 Val: 4',}}
    gear.AmbuscadeCapeWS   = { name="Alaunus's Cape", augments={'STR+20','Accuracy+20 Attack+20','MND+10','Weapon skill damage +10%','Phys. dmg. taken-10%',}}

    --  REMA Weapons
    gear.ClubRelic    = mains.Relic
    gear.ClubMythic   = mains.Mythic
    gear.ClubEmpyrean = mains.Empyrean
    gear.ClubAeonic   = mains.Aeonic
    gear.ClubPrime    = mains.Prime

    --  Telchine Gear Set
    gear.TelchineHead  = { name     = "Telchine Cap",
                           augments = {'Mag. Evasion+25','"Elemental Siphon"+35','Enh. Mag. eff. dur. +10',}}
    gear.TelchineBody  = { name     = "Telchine Chas.",
                           augments = {'"Elemental Siphon"+30','Enh. Mag. eff. dur. +10',}}
    gear.TelchineHands = { name     = "Telchine Gloves",
                           augments = {'Mag. Evasion+23','"Elemental Siphon"+35','Enh. Mag. eff. dur. +10',}}
    gear.TelchineLegs  = { name     = "Telchine Braconi",
                           augments = {'Mag. Evasion+22','"Elemental Siphon"+35','Enh. Mag. eff. dur. +10',}}
    gear.TelchineFeet  = { name     = "Telchine Pigaches",
                           augments = {'Mag. Evasion+25','"Elemental Siphon"+35','Enh. Mag. eff. dur. +10',}}

    --  Gear sets for specific conditions and commands
    --  Equipment that enhances the charge rate of Sublimation
    sets.sublimation = {
        waist      = "Embla Sash",                      --  Sublimation +3
    }

    sets.ToAURing = {
        right_ring = "Balrahn's Ring",                  --  +1 Refresh when in Assault/Salvage area
    }

    --  Equipment only active during reives
    sets.Reives = {
        neck       = "Arciela's Grace +1",
    }

    --  Added last when you cast one of these spells on yourself
    sets.Received = {}
    sets.Received['Cure'] = {
        waist       = "Gishdubar Sash",                 --  Cure received +10%. Not used when the day/weather is Light
    }
    sets.Received['Cursna'] = {
        waist       = "Gishdubar Sash",                 --  Cursna received +10
    }
    sets.Received['Refresh'] = {
        waist       = "Gishdubar Sash",                 --  Refresh received +20 seconds
    }

    --  Worn while Doomed, so that Cursna from any player is stronger. The lib locks the waist
    sets.buff.Doom = {
        waist       = "Gishdubar Sash",                 --  Cursna received +10
    }

    --  Used to wake the player (assumes Stage 1 or 2)
    sets.slept = {
        main        = gear.ClubPrime,
        sub         = subs.GenmeiShield,
    }

    --  Set for summoning Trusts. All iLevel 119
    sets.Trust = {
        main        = gear.ClubEmpyrean,
        sub         = subs.Culminus,
        ammo        = "Homiliary",
        head        = gear.EmpyreanHead,
        body        = gear.EmpyreanBody,
        hands       = gear.EmpyreanHands,
        legs        = gear.EmpyreanLegs,
        feet        = gear.EmpyreanFeet,
    }

--  ---------------------------------------------------------------------------
--                      Idle Sets
--  --------------------------------------------------------------------------


    --  +15 Idle Refresh (+17 with latent effects)
    sets.idle = {}

    -- sets.idle.order = {
    --     'Refresh',
    --     'MagicEvasion',
    --     'ResistSilence',
    -- }

    sets.idle['Refresh'] = {
        order       = 1,
        main        = mains.MpacasStaff,                --  Refresh +2
        sub         = subs.EnkiStrap,
        ammo        = "Homiliary",                      --  Refresh +1
        head        = { name     = "Chironic Hat",      --  Refresh +2
                        augments = {'Pet: Phys. dmg. taken -1%','"Dbl.Atk."+3','"Refresh"+2','Accuracy+11 Attack+11','Mag. Acc.+5 "Mag.Atk.Bns."+5',}},
        body        = gear.EmpyreanBody,                --  Refresh +3, Regen +4
        hands       = { name     = "Chironic Gloves",   --  Refresh +2
                        augments = {'Pet: MND+10','Attack+5','"Refresh"+2','Mag. Acc.+5 "Mag.Atk.Bns."+5',}},
        legs        = { name     = "Chironic Hose",     --  Refresh +2
                        augments = {'Accuracy+7','CHR+5','"Refresh"+2','Mag. Acc.+1 "Mag.Atk.Bns."+1',}},
        feet        = { name     = "Chironic Slippers", --  Refresh +2
                        augments = {'Pet: DEX+15','VIT+8','"Refresh"+2','Accuracy+12 Attack+12',}},
        neck        = { name     = "Loricate Torque +1",
                        augments = {'Path: A',}},
        waist       = "Null Belt",
        left_ear    = "Etiolation Earring",
        right_ear   = "Alabaster Earring",
        left_ring   = "Gurebu-Ogurebu's Ring",          --  Refresh +2, Regen +2
        right_ring  = "Stikini Ring +1",                --  Refresh +1
        back        = gear.AmbuscadeCapeIdle,
    }

    --  Damage Taken & Magic Evasion Set
    -- * -52% DT (cap -50%),
    -- * +764 Magic Evasion,
    -- * +20 Fire/Aero/Thunder/Blizzard/Earth/Water resist
    -- * +15~25 Light resist (Arete del Luna, Unity ranking)
    -- * +41 Status Ailment Resistance
    -- * +20 Resist Stun/Bind/Gravity
    -- * Occasionally absorbs magic damage taken (Warder's Charm +1) ~5%
    -- * Occasionally annuls magic damage taken (Shadow Ring) ~12%
    -- * +Resist Death ~25%
    sets.idle['MagicEvasion'] = {
        order       = 2,
        main        = mains.Prime,              --  Regen +5, -07% DT (Stage 4)
        sub         = subs.DiamondAspis,        --  VIT +30, Evasion +30, Magic Evasion +30
        ammo        = "Staunch Tathlum +1",     --  -03% DT, +11 Ailment Resist
        head        = "Bunzi's Hat",            --  -07% DT, +123 Magic Evasion, +8 Magic Defense Bonus
        body        = gear.EmpyreanBody,        --  +130 Magic Evasion, +11 Magic Defense Bonus
        hands       = gear.EmpyreanHands,       --  -11% DT, +87 Magic Evasion, +7 Magic Defense Bonus
        legs        = gear.EmpyreanLegs,        --  -13% DT, +157 Magic Evasion, +10 Magic Defense Bonus
        feet        = gear.EmpyreanFeet,        --  -11% DT, +157 Magic Evasion, +9 Magic Defense Bonus
        neck        = "Warder's Charm +1",      --  +20 Resist: Stone, Water, Fire, Aero, Blizzard, Thunder, Occ. Absorbs Magic Damage
        waist       = "Null Belt",              --  +30 Magic Evasion, +3 Magic Defense Bonus
        right_ear   = "Arete del Luna +1",      --  Light resist +15~25, Resist Stun/Bind/Gravity +20
        left_ear    = "Hearty Earring",         --  +05% Resistance to all status ailments
        left_ring   = "Gurebu's Ring",          --  +20 Magic Evasion, +20 Ailment Resist
        right_ring  = "Shadow Ring",            --  Occ. Annuls Magic Damage, Enhances "Death" resist
        back        = gear.AmbuscadeCapeIdle,   --  +30 Magic Evasion, +10 Ailment Resist
    }

    sets.idle['ResSilence'] = set_combine(sets.idle['MagicEvasion'], {
        order       = 3,
        left_ear    = "Etiolation Earring",
    })

    sets.latentRefresh50 = {
        waist       = "Fucho-no-Obi",           --  Latent: Refresh +1 when MP < 50%
    }

    --  Current idle set uses club on main
    sets.latentRefresh75 = {
        -- sub         = "Oneiros Grip",           --  Latent: Refresh +1 when MP <= 75%
    }

    sets.movement = {
        feet        = "Herald's Gaiters",       --  +12% Movement Speed
    }

    --  Setting the base set: precast
    sets.precast = {}

    --  --------------------
    --  AF/Relic JA Sets
    --  --------------------
    sets.precast.JA = {
        main        = mains.Prime,
        sub         = subs.DiamondAspis,
    }

    sets.precast.JA["Devotion"]    = set_combine(sets.precast.JA, { head = gear.RelicHead })
    sets.precast.JA["Benediction"] = set_combine(sets.precast.JA, { body = gear.RelicBody })

    --  Total fast cast for this set is: 84%, or 75% with Melee Lock on (no staff or grip). The cap is 80%.
    --  Extra Spell Interruption Down is: 54%
    sets.precast.FC = {
        main        = mains.Oranyan,                    -- FC +7%
        sub         = subs.ClerisyStrap,                -- FC +2%
        ammo        = "Incantor Stone",                 -- FC +2%
        head        = gear.EmpyreanHead,
        neck        = gear.DynamisNeck,                 -- FC +10%
        left_ear    = "Loquac. Earring",                -- FC +2%
        right_ear   = "Malignance Earring",             -- FC +4%
        body        = "Inyanga Jubbah +2",              -- FC +14%
        hands       = { name     = "Fanatic Gloves",    -- FC +7%
                        augments = {'MP+50','Healing magic skill +10','"Conserve MP"+7','"Fast Cast"+7',}},
        left_ring   = "Freke Ring",                     -- Spell Interruption Down 10%
        right_ring  = "Kishar Ring",                    -- FC +4%
        back        = gear.AmbuscadeCapeFC,             -- FC +10%, Spell Interruption Down 10%
        waist       = "Witful Belt",                    -- FC +3%, Quick cast +3%
        legs        = { name     = "Kaykaus Tights",    -- FC +6%, Spell Interruption Down 10%
                        augments = {'MP+60','Spell interruption rate down +10%','"Cure" spellcasting time -5%',}},
        feet        = gear.ArtefactFeet,                -- Spell Interruption Down 29%
    }

    --  Mote only reads spell precast sets from inside sets.precast.FC
    --  These sets only need to add 5%, to reach the 80% cap while Melee Lock is on
    sets.precast.FC['Enhancing Magic'] = set_combine(sets.precast.FC, {
        waist       = "Siegel Sash",                    -- Enhancing Magic cast time -8%
    })

    sets.precast.FC['Healing Magic'] = set_combine(sets.precast.FC, {
        legs        = gear.EmpyreanLegs,                -- Healing Magic Cast Time -15%
    })
    sets.precast['Healing Magic'] = sets.precast.FC['Healing Magic']  --  Lib_WHM uses this name for Cursna

    sets.precast.FC['Cure'] = set_combine(sets.precast.FC, {
        feet        = "Hygieia Clogs +1",               -- Cure Cast Time -18%
    })
    sets.precast.FC['Curaga'] = sets.precast.FC['Cure']
    sets.precast.FC['Cura']   = sets.precast.FC['Cure']

    --------------------
    --  midcast Sets  --
    --------------------
    sets.midcast = {}

    sets.midcast.Caress = {
        hands       = gear.EmpyreanHands,                -- Divine Caress +4
        back        = "Mending Cape",                    -- Divine Caress +1
    }

    --  Equipment which increases spell potency when the day or weather match the spell element
    sets.midcast.WeatherBoost = {
        back        = "Twilight Cape",                   -- Bonus +5%
        waist       = "Hachirin-no-Obi",                 -- Bonus +10%
    }

    --  Cure Potency 55% (cap 50), Cure Potency II 28% (cap 30), DT -51% (cap -50)
    --  Healing skill and MND are left out: Cure I-VI stop gaining base HP at 700 power, and this set is above that
    sets.midcast.Cure = {
        main        = mains.RaeticRod,                  -- Cure +23%, Cure Pot. II +10%, Cure +50
        sub         = subs.AmmurapiShield,
        ammo        = "Staunch Tathlum +1",             -- -03% DT
        head        = gear.EmpyreanHead,                -- Cure +22%
        body        = gear.ArtefactBody,                -- Cure Pot. II +6%
        hands       = gear.ArtefactHands,               -- Cure Pot. II +4%
        legs        = gear.EmpyreanLegs,                -- -13% DT, 8% of Cure to MP
        feet        = gear.EmpyreanFeet,                -- -11% DT
        neck        = "Loricate Torque +1",             -- -06% DT
        waist       = "Plat. Mog. Belt",                -- -03% DT
        left_ear    = "Glorious Earring",               -- Cure Pot. II +2%
        right_ear   = "Alabaster Earring",              -- -05% DT
        left_ring   = "Janniston Ring +1",              -- Cure Pot. II +6%
        right_ring  = "Murky Ring",                     -- -10% DT
        back        = gear.AmbuscadeCapeCure,           -- Cure +10%, Solace Stoneskin +10%
    }

    --  Day/weather match. DT -48%
    sets.midcast.CureBonus = set_combine(sets.midcast.Cure, {
        waist       = "Hachirin-no-Obi",
    })

    --  Added to Cure/CureBonus for Cure I-VI while Afflatus Solace is active (not Curaga or Cura)
    sets.midcast.CureSolace = {
        body        = gear.EmpyreanBody,                -- Solace Stoneskin +18%
    }

    --  Added to Cure/CureBonus while Melee Lock is on, to replace the potency from Raetic Rod +1
    --  This is also the melee set for Cura (Afflatus Misery) and Curaga
    --  Cure Potency 54% (cap 50), Cure Potency II 18%, DT -34%
    sets.midcast.CureLocked = {
        neck        = gear.DynamisNeck,                 -- Cure +10%
        feet        = { name     = "Vanya Clogs",       -- Cure +12%
                        augments = {'MP+50','"Cure" potency +7%','Enmity-6',}},
    }

    --  Healing Magic: 708 at M50
    sets.midcast.NASpell = {
        main        = gear.ClubMythic,                  -- AoE Status Removal
        sub         = subs.GenmeiShield,
        ammo        = "Incantor Stone",
        head        = { name     = "Vanya Hood",        -- Healing Magic +20
                        augments = {'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        body        = gear.EmpyreanBody,                -- Healing Magic +34
        hands       = gear.ArtefactHands,               -- Healing Magic +21
        legs        = gear.EmpyreanLegs,                -- Divine Benison +3
        feet        = { name     = "Vanya Clogs",       -- Healing Magic +40, Cursna +5
                        augments = {'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        neck        = "Incanter's Torque",              -- Healing Magic +10
        waist       = "Bishop's Sash",                  -- Healing Magic +05
        left_ear    = "Meili Earring",                  -- Healing Magic +10
        right_ear   = gear.EmpyreanEarring,             -- Healing Magic +11
        left_ring   = "Sirona's Ring",                  -- Healing Magic +10
        right_ring  = "Menelaus's Ring",                -- Cure +5%, Healing Magic +15, Cursna +20
        back        = "Altruistic Cape",                -- Healing Magic +05
    }

    --  Healing Magic: 679, Cursna: +116%
    sets.midcast.CursnaBase = set_combine(sets.midcast.NASpell, {
        ammo        = "Incantor Stone",
        neck        = "Debilis Medallion",              -- Healing Magic +00, Cursna +15
        hands       = "Fanatic Gloves",                 -- Healing Magic +10, Cursna +15
        left_ring   = "Haoma's Ring",                   -- Healing Magic +08, Cursna +15
        right_ring  = "Menelaus's Ring",                -- Healing Magic +15, Cursna +20
        back        = gear.AmbuscadeCapeFC,             -- Healing Magic +00, Cursna +25
        legs        = gear.ArtefactLegs,                -- Healing Magic +00, Cursna +21
    })

    sets.midcast.Cursna = {}
    --  Doom Removal: Healing Magic: 679, Cursna: +216%
    sets.midcast.Cursna['Potency'] = set_combine(sets.midcast.CursnaBase,{
        main        = gear.ClubEmpyrean,
        sub         = subs.Culminus,
    })
    sets.midcast.Cursna['Potency'].order = 1

    --  Curse Removal: Healing Magic: 679, Area of Effect
    sets.midcast.Cursna['AoE'] = set_combine(sets.midcast.CursnaBase,{
        main        = gear.ClubMythic,
        sub         = subs.Culminus,
    })
    sets.midcast.Cursna['AoE'].order = 2

    sets.midcast.CursnaNIN = set_combine(sets.midcast.CursnaBase, {
        main        = gear.ClubMythic,                  -- AoE (Only works if in main hand)
        sub         = gear.ClubEmpyrean,                -- Cursna +100
    })

    --  Enhancing Magic: 585
    sets.midcast['Enhancing Magic'] = {
        main        = mains.Gada,                       -- Enhancing Maigc +18, Enhancing magic duration +6%
        sub         = subs.AmmurapiShield,              -- Enhancing magic duration +10%
        ammo        = "Incantor Stone",                 -- All Magic +10
        head        = "Befouled Crown",                 -- Enhancing Maigc +16
        body        = "Anhur Robe",                     -- Enhancing Maigc +12
        hands       = gear.TelchineHands,               -- Enhancing Magic Duration +10%
        legs        = gear.RelicLegs,                   -- Enhancing Maigc +26
        feet        = gear.ArtefactFeet,                -- Enhancing Magic +21, Enhancing Magic Duration +10%
        neck        = "Incanter's Torque",              -- Enhancing Maigc +10
        waist       = "Olympus Sash",                   -- Enhancing Maigc +5
        left_ear    = "Mimir Earring",                  -- Enhancing Maigc +10
        right_ear   = "Andoaa Earring",                 -- Enhancing Maigc +5
        left_ring   = "Stikini Ring",                   -- All magic +5
        right_ring  = "Stikini Ring +1",                -- All magic +8
        back        = "Fi Follet Cape +1",               -- Enhancing Maigc +9
    }

    sets.midcast['Duration'] = set_combine(sets.midcast['Enhancing Magic'], {
        main        = mains.Gada,                       -- Enhancing magic duration +6%
        sub         = subs.AmmurapiShield,              -- Enhancing magic duration +10%
        head        = gear.TelchineHead,                -- Enhancing magic duration +10%
        body        = gear.TelchineBody,                -- Enhancing magic duration +10%
        hands       = gear.TelchineHands,               -- Enhancing magic duration +10%
        legs        = gear.TelchineLegs,                -- Enhancing magic duration +10%
        feet        = gear.ArtefactFeet,                -- Enhancing magic duration +10%
        waist       = 'Embla Sash',                     -- Enhancing magic duration +10%
    })

    sets.midcast['BarElement'] = set_combine(sets.midcast['Enhancing Magic'], {
        main        = mains.Beneficus,                  -- Barspells +5 MDB
        sub         = subs.AmmurapiShield,              -- Enhancing magic duration +10%
        head        = gear.EmpyreanHead,                -- Set: Occationally negates damage with correct barpsell
        body        = gear.EmpyreanBody,                -- Set: Occationally negates damage with correct barpsell, Barspells +18 MDB
        hands       = gear.EmpyreanHands,               -- Set: Occationally negates damage with correct barpsell
        legs        = gear.RelicLegs,                   -- Barspells +36 Potency
        feet        = gear.EmpyreanFeet,                -- Set: Occationally negates damage with correct barpsell
        back        = gear.AmbuscadeCapeIdle,           -- Barspells +10 MDB
    })

    sets.midcast['BarAilment'] = set_combine(sets.midcast['Enhancing Magic'], {
        neck        = "Sroda Necklace",                 --  Ailment Resistance Magic effect +20, Duration -50%
    })

    sets.midcast['Stoneskin'] = set_combine(sets.midcast['Enhancing Magic'], {
        neck        = "Nodens Gorget",                  -- Stoneskin +30
        left_ear    = "Earthcry Earring",               -- Stoneskin +10
        waist       = "Siegel Sash",                    -- Stoneskin +20
        legs        = "Shedir Seraweels",               -- Stoneskin +35
    })

    --  Regen Potency/Duration set
    sets.midcast['Regen'] = set_combine(sets.midcast['Duration'], {
        main        = mains.Bolelabunga,                -- Regen Potency +10%
        sub         = subs.AmmurapiShield,              -- Enhancing magic duration +10%
        head        = "Inyanga Tiara +2",               -- Regen Potency +14%
        body        = gear.RelicBody,                   -- Regen Potency +52%
        hands       = gear.EmpyreanHands,               -- Regen Duration +24
        legs        = gear.ArtefactLegs,                -- Regen Duration +24
        feet        = "Bunzi's Sabots",                 -- Bunzi's Sabots +1-10 Regen
    })

    sets.midcast['Protect'] = set_combine(sets.midcast['Duration'], {
        left_ring   = "Sheltered Ring",                 -- Enhances Protect & Shell
    })
    sets.midcast['Protectra'] = sets.midcast['Protect']
    sets.midcast['Shell'] = sets.midcast['Protect']
    sets.midcast['Shellra'] = sets.midcast['Protect']

    sets.midcast['Auspice'] = set_combine(sets.midcast['Enhancing Magic'], {
        feet        = gear.EmpyreanFeet,                -- Auspice +19
    })

    sets.midcast['Aquaveil'] = set_combine(sets.midcast['Duration'], {
        main        = mains.VadoseRod,                  -- Aquaveil +1
        sub         = subs.AmmurapiShield,              -- Enhancing magic duration +10%
        head        = { name     = "Chironic Hat",      -- Aquaveil +1
                        augments = {'Pet: Phys. dmg. taken -1%','"Dbl.Atk."+3','"Refresh"+2','Accuracy+11 Attack+11','Mag. Acc.+5 "Mag.Atk.Bns."+5',}},
        -- hands       = "Regal Cuffs",                 -- Aquaveil +2
        legs        = "Shedir Seraweels",               -- Aquaveil +1
        waist       = "Emphatikos Rope",                -- Aquaveil +1
    })

    sets.midcast['Erase'] = set_combine(sets.midcast['Enhancing Magic'], {
        main        = gear.ClubMythic,                  --  Grants area of effect
        sub         = subs.Culminus,
        neck        = gear.DynamisNeck,                 --  Erase +1
    })

    --  Base set for magic accuracy for Divine and Enfeebling
    sets.midcast.MagicAcc = {
        main        = mains.MpacasStaff,                -- +40 Magic Accuracy, +255 Magic Accuracy Skill
        sub         = subs.EnkiStrap,                   -- +10 Magic Accuracy
        ammo        = "Hydrocera",                      -- +06 Magic Accuracy
        head        = gear.EmpyreanHead,                -- +51 Magic Accuracy
        body        = gear.EmpyreanBody,                -- +54 Magic Accuracy
        hands       = gear.EmpyreanHands,               -- +52 Magic Accuracy
        legs        = gear.EmpyreanLegs,                -- +53 Magic Accuracy
        feet        = gear.EmpyreanFeet,                -- +50 Magic Accuracy
        neck        = "Erra Pendant",                   -- +17 Magic Accuracy
        waist       = "Luminary Sash",                  -- +10 Magic Accuracy
        left_ear    = "Gwati Earring",                  -- +8 Magic Accuracy
        right_ear   = gear.EmpyreanEarring,             -- +11 Magic Accuracy
        left_ring   = "Stikini Ring",                   -- +8 Magic Accuracy, +5 All magic
        right_ring  = "Stikini Ring +1",                -- +11 Magic Accuracy, +8 All magic
        back        = "Aurist's Cape +1",               -- +33 Magic Accuracy
    }

    sets.midcast['Enfeebling Magic'] = set_combine(sets.midcast.MagicAcc, {
        body        = gear.ArtefactBody,                -- +50 Magic Accuracy, +21 Enfeeling Magic
        right_ear   = "Vor Earring",                    -- +10 Enfeebling Magic
        feet        = gear.ArtefactFeet,                -- +56 Magic Accuracy, +22 Enfeebling Magic
        right_ring  = "Kishar Ring",                    -- Magic Accuracy +5, Enfeebling duration +10%
        legs        = { name     = "Chironic Hose",     -- +21 Magic Accuracy, +13 Enfeebling Magic, +1 Immunobreak
                        augments = {'Accuracy+7','CHR+5','"Refresh"+2','Mag. Acc.+1 "Mag.Atk.Bns."+1',}},
    })

    sets.midcast['Dia'] = set_combine(sets.midcast['Enfeebling Magic'], {
        main        = mains.Daybreak,
        sub         = subs.Culminus,
    })
    sets.midcast['Diaga'] = sets.midcast['Dia']

    sets.midcast['Divine Magic'] = set_combine(sets.midcast.MagicAcc, {
        hands       = gear.RelicHands,                  -- +38 Magic Accuracy, +26 Divine Magic
        legs        = gear.ArtefactLegs,                -- +49 Magic Accuracy, +21 Divine Magic
        neck        = "Jokushu Chain",                  -- +10 Magic Accuracy, +10 Divine Magic
        left_ear    = "Saxnot Earring",                 -- +10 Divine Magic
    })

    sets.midcast['Banish'] = set_combine(sets.midcast['Divine Magic'], {
        main        = mains.MesyoshiRod,                -- Potency of Banish vs. Undead +8
        sub         = subs.Culminus,
        head        = "Ipoca Beret",                    -- Potency of Banish vs. Undead +25
        hands       = gear.RelicHands,                  -- Potency of Banish vs. Undead +30
        neck        = "Sanctity Necklace",              -- +10 Magic Accuracy, +10 Magic Attack Bonus
        left_ear    = "Hecate's Earring",               -- +6 Magic Attack Bonus, +3% Magic Crit. Hit
        back        = "Disperser's Cape",               -- Potency of Banish vs. Undead +7
        waist       = "Aswang Sash",                    -- +3 Magic Attack Bonus
    })

    sets.midcast['Holy'] = sets.midcast['Banish']

    --  Melee sets
    sets.engaged = {
        ammo        = "Oshasha's Treatise",
        -- ammo        = "Crepuscular Pebble",   -- WHM-compatible
        head        = { name="Nyame Helm", augments={'Path: B',}},
        body        = "Sworn Platemail",
        -- body        = { name="Nyame Mail", augments={'Path: B',}},
        hands       = "Bunzi's Gloves",      -- Multi-Attack + DEX/STR
        legs        = { name="Nyame Flanchard", augments={'Path: B',}},
        feet        = { name="Nyame Sollerets", augments={'Path: B',}},
        neck        = "Asperity Necklace",
        -- waist       = "Grunfeld Rope",
        waist       = "Null Belt",
        left_ear    = "Dignitary's Earring",
        right_ear   = "Telos Earring",
        left_ring   = "Chirich Ring +1",
        right_ring  = "Chirich Ring +1",
        back        = gear.AmbuscadeCapeTP,
    }

    sets.precast.WS = {
        ammo        = "Oshasha's Treatise",
        head        = { name="Nyame Helm", augments={'Path: B',}},
        body        = { name="Nyame Mail", augments={'Path: B',}},
        hands       = { name="Nyame Gauntlets", augments={'Path: B',}},
        legs        = { name="Nyame Flanchard", augments={'Path: B',}},
        feet        = { name="Nyame Sollerets", augments={'Path: B',}},
        back        = gear.AmbuscadeCapeWS,
    }

    sets.precast.WS.StrMnd = {
        -- ammo="Oshasha's Treatise",
        ammo="Crepuscular Pebble",
        head="Nyame Helm",
        body="Nyame Mail",
        hands={ name="Gazu Bracelets +1", augments={'Path: A',}},
        legs="Nyame Flanchard",
        feet="Nyame Sollerets",
        neck="Rep. Plat. Medal",
        waist="Null Belt",
        left_ear="Moonshade Earring",
        right_ear="Regal Earring",
        left_ring="Epaminondas's Ring",
        right_ring="Chirich Ring +1",
        back=gear.AmbuscadeCapeWS,
    }

    -- Aeonic WS:    85% MND [Light / Fusion / Impaction]
    sets.precast.WS['Realmrazer']  = set_combine(sets.precast.WS, {
        neck = gear.DynamisNeck,
    })

    -- Empyrean WS: Max HP & MP
    sets.precast.WS['Dagan']       = set_combine(sets.precast.WS, {})

    -- WS Quest:    30% STR, 70% MND [Fragmentation / Compression]
    sets.precast.WS['Black Halo']  = sets.precast.WS.StrMnd
    -- Mythic WS:   30% STR, 70% MND
    sets.precast.WS['Mystic Boon'] = set_combine(sets.precast.WS, {
        neck = gear.DynamisNeck,
    })

    -- Best WS:     30% STR & MND [Fusion] (Critical WS)
    sets.precast.WS['Hexa Strike'] = set_combine(sets.precast.WS.StrMnd, {
        head = "Blistering Sallet +1",
    })
    -- Relic WS:    40% STR & MND [Light / Fragmentation]
    sets.precast.WS['Randgrith']   = sets.precast.WS.StrMnd
    --  50% STR & MND [Impaction]
    sets.precast.WS['Judgment']    = sets.precast.WS.StrMnd
    --  Prime WS:   ??% STR & MND [Transfixion, Scisson, Gravitation]
    sets.precast.WS['Dagda']       = sets.precast.WS.StrMnd

    --  Magical WS: 50% STR & MND, Light element [Induration / Reverberation]
    --  fTP is the same at all TP values. Thus, Moonshade Earring has no effect.
    --  Priority: Magic Attack Bonus > Weapon Skill Damage > MND/STR > Magic Accuracy
    sets.precast.WS['Flash Nova']  = {
        ammo        = "Ghastly Tathlum +1",             -- Magic Damage
        head        = { name="Nyame Helm", augments={'Path: B',}},          -- Magic Attack Bonus, WSD
        body        = { name="Nyame Mail", augments={'Path: B',}},          -- Magic Attack Bonus, WSD
        hands       = { name="Nyame Gauntlets", augments={'Path: B',}},     -- Magic Attack Bonus, WSD
        legs        = { name="Nyame Flanchard", augments={'Path: B',}},     -- Magic Attack Bonus, WSD
        feet        = { name="Nyame Sollerets", augments={'Path: B',}},     -- Magic Attack Bonus, WSD
        neck        = "Sanctity Necklace",              -- +10 Magic Accuracy, +10 Magic Attack Bonus
        waist       = "Aswang Sash",                    -- +3 Magic Attack Bonus
        left_ear    = "Malignance Earring",             -- Magic Attack Bonus, Magic Accuracy
        right_ear   = "Regal Earring",                  -- MND
        left_ring   = "Epaminondas's Ring",             -- Weapon Skill Damage
        right_ring  = "Freke Ring",                     -- Magic Attack Bonus
        back        = gear.AmbuscadeCapeWS,             -- STR, MND, Weapon Skill Damage +10%
    }

    --  Use on Lightsday or with Light weather (Flash Nova is a Light element WS)
    sets.precast.WS['Flash Nova'].WeatherBoost = {
        waist       = "Hachirin-no-Obi",
    }

    sets.town = set_combine(
        sets.midcast.Cursna['Potency'],
        sets.precast.JA,
        sets.movement
    )

    repopulate_gear_sets()
    reset_ui()
end

function repopulate_gear_sets()
    set_modes_idle(sets.idle)
    set_modes_cursna(sets.midcast.Cursna)

    set_state_default_value('IdleMode', 'MagicEvasion')
end