--[[
Varrout: Summoner
Nirvava:
- Item Level 119
- No afterglow

Merits:
- Group 1
    - Avatar Physical Accuracy  5/5
    - Avatar Magical Attack     5/5
- Group 2
    - Meteor Strike     5/5
    - Heavenly Strike   1/5
    - Wind Blade        1/5
    - Geocrush          1/5
    - Thunderstorm      1/5
    - Grand Fall        1/5

Job Points:     2100/2100
Master Level:   43
]]

include('Mote-Globals.lua')
include('Lib_SMN.lua')

characterPocketMode = false

--  ----------------------------------------------------------------------------------------------------
--  SELECT MACRO BOOK
--  ----------------------------------------------------------------------------------------------------
function select_default_macro_book()
    set_macro_page(3, 3)
end

--  ----------------------------------------------------------------------------------------------------
--  GEAR SETS
--  ----------------------------------------------------------------------------------------------------
function init_gear_sets()
    gear.ArtefactHead  = "Convoker's Horn +2"
    gear.ArtefactBody  = "Convoker's Doublet +2"
    gear.ArtefactHands = "Convoker's Bracers +2"
    gear.ArtefactLegs  = "Convoker's Spats +2"
    gear.ArtefactFeet  = "Convoker's Pigaches +2"

    gear.RelicHead  = "Glyphic Horn +3"
    gear.RelicBody  = "Glyphic Doublet +1"
    gear.RelicHands = "Glyphic Bracers +1"
    gear.RelicLegs  = "Glyphic Spats +3"
    gear.RelicFeet  = "Glyphic Pigaches +3"

    gear.EmpyreanHead  = "Beckoner's Horn +3"
    gear.EmpyreanBody  = "Beckoner's Doublet +3"
    gear.EmpyreanHands = "Beckoner's Bracers +3"
    gear.EmpyreanLegs  = "Beckoner's Spats +3"
    gear.EmpyreanFeet  = "Beckoner's Pigaches +3"

    gear.EmpyreanEarring = { name="Beck. Earring +2", augments={'System: 1 ID: 1676 Val: 0','Pet: Accuracy+18 Pet: Rng. Acc.+18','Pet: Mag. Acc.+18','Damage taken-7%','Pet: "Store TP"+8',}}
    gear.DynamisNeck     = ""

    gear.AmbuscadeCapePhys  = { name="Campestres's Cape", augments={'Pet: Acc.+20 Pet: R.Acc.+20 Pet: Atk.+20 Pet: R.Atk.+20','Pet: Attack+10 Pet: Rng.Atk.+10','Pet: "Regen"+10','Pet: Damage taken -5%',}}
    gear.AmbuscadeCapeMagic = { name="Campestres's Cape", augments={'Pet: M.Acc.+20 Pet: M.Dmg.+20','Pet: Magic Damage+10',}}

    gear.ApogeeHeadPhys = { name="Apogee Crown +1", augments={'MP+80','Pet: Attack+35','Blood Pact Dmg.+8',}}
    gear.ApogeeHeadHybrid = { name="Apogee Crown +1", augments={'Pet: Attack+25','Pet: "Mag.Atk.Bns."+25','Blood Pact Dmg.+8',}}

    gear.ApogeeLegsPhys = { name="Apogee Slacks +1", augments={'Pet: STR+20','Blood Pact Dmg.+14','Pet: "Dbl. Atk."+4',}}

    gear.ApogeeFeetPhys  = { name="Apogee Pumps", augments={'MP+60','Pet: Attack+30','Blood Pact Dmg.+7',}}
    gear.ApogeeFeetMagic = { name="Apogee Pumps", augments={'MP+60','Pet: "Mag.Atk.Bns."+30','Blood Pact Dmg.+7',}}

    gear.MerlinicHandsMagicAtt = { name="Merlinic Dastanas", augments={'Pet: Mag. Acc.+23','Blood Pact Dmg.+6','Pet: DEX+12','Pet: "Mag.Atk.Bns."+15',}}
    gear.MerlinicHandsPhysAtt  = { name="Merlinic Dastanas", augments={'Pet: Attack+18 Pet: Rng.Atk.+18','Blood Pact Dmg.+9','Pet: CHR+4','Pet: Mag. Acc.+2',}}

    --------------------------------------
    -- Idle/Resting/Defense/Etc Sets
    --------------------------------------
    --  Melee Lock On equips and locks these weapons
    sets.weapons = {}
    sets.weapons['On'] = {
        main        = "Nirvana",
        sub         = "Elan Strap +1",
    }

    -- Idle sets
    sets.idle.Refresh = {
        main="Mpaca's Staff",
        sub="Enki Strap",
        ammo="Staunch Tathlum +1",
        head="Beckoner's Horn +3",
        body="Beck. Doublet +3",
        hands="Convo. Bracers +2",
        legs="Beck. Spats +3",
        feet="Beck. Pigaches +3",
        neck="Warder's Charm +1",
        waist="Null Belt",
        left_ear="Alabaster Earring",
        right_ear={ name="Beck. Earring +2", augments={'System: 1 ID: 1676 Val: 0','Pet: Accuracy+18 Pet: Rng. Acc.+18','Pet: Mag. Acc.+18','Damage taken-7%','Pet: "Store TP"+8',}},
        left_ring="Gurebu's Ring",
        right_ring="Shadow Ring",
        back={ name="Campestres's Cape", augments={'VIT+20','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','Damage taken-5%',}},
    }

    --  Damage taken: -57% (the cap is -50%). The other slots are for Magic Evasion.
    sets.idle.DT = {
        main        = "Mpaca's Staff",
        sub         = "Enki Strap",             --            Magic Evasion +10
        ammo        = "Staunch Tathlum +1",     --  -03% DT,  Ailment Resist +11
        head        = gear.EmpyreanHead,        --  -10% DT,  Magic Evasion +130
        body        = gear.EmpyreanBody,        --  -13% DT,  Magic Evasion +130
        hands       = "Nyame Gauntlets",        --  -07% DT,  Magic Evasion +112
        legs        = gear.EmpyreanLegs,        --  -12% DT,  Magic Evasion +157
        feet        = gear.EmpyreanFeet,        --            Magic Evasion +168
        neck        = "Warder's Charm +1",      --            Elemental Resist +20
        waist       = "Null Belt",              --            Magic Evasion +30
        left_ear    = "Lugalbanda Earring",     --            Magic Evasion +10
        right_ear   = gear.EmpyreanEarring,     --  -07% DT,  Refresh +3
        left_ring   = "Gurebu's Ring",          --            Magic Evasion +20, Ailment Resist +20
        right_ring  = "Shadow Ring",            --            Occ. annuls magic damage
        back        = { name     = "Campestres's Cape",     --  -05% DT,  Magic Evasion +30
                        augments = {'VIT+20','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','Damage taken-5%',}},
    }

    sets.idle.LatentRefresh = {
        waist="Fucho-no-Obi",
    }

    -- perp costs:
    -- spirits: 7
    -- carby: 11 (5 with mitts)
    -- fenrir: 13
    -- others: 15
    -- avatar's favor: -4/tick

    -- Max useful -perp gear is 1 less than the perp cost (can't be reduced below 1)
    -- Aim for -14 perp, and refresh in other slots.

    -- -perp gear:
    -- Gridarvor: -5
    -- gear.RelicHead: -4
    -- gear.EmpyeanBody: -6
    -- Evoker's Ring: -1
    -- gear.ArtefactFeet: -5
    -- total: -18

    -- Can make due without either the head or the body, and use +refresh items in those slots.
    --  Idle.  Pet not engaged.  +10 Refresh.  Pet Regain, Regen, Damage taken -5%
    sets.idle.Avatar = {}

    sets.idle.Avatar.Refresh = {
        main="Nirvana",
        sub="Vox Grip",
        ammo="Epitaph",
        head="Beckoner's Horn +3",
        body="Shomonjijoe +1",
        hands="Lamassu Mitts +1",
        legs="Beck. Spats +3",
        feet="Beck. Pigaches +3",
        neck="Caller's Pendant",
        waist="Lucidity Sash",
        left_ear="C. Palug Earring",
        right_ear={ name="Beck. Earring +2", augments={'System: 1 ID: 1676 Val: 0','Pet: Accuracy+18 Pet: Rng. Acc.+18','Pet: Mag. Acc.+18','Damage taken-7%','Pet: "Store TP"+8',}},
        left_ring="Stikini Ring +1",
        right_ring="Evoker's Ring",
        back={ name="Campestres's Cape", augments={'Pet: Acc.+20 Pet: R.Acc.+20 Pet: Atk.+20 Pet: R.Atk.+20','Pet: Attack+10 Pet: Rng.Atk.+10','Pet: "Regen"+10','Pet: Damage taken -5%',}},
    }

    --  Nirvana, Beckoner's Doublet and Beckoner's Pigaches give -25 perpetuation cost
    sets.idle.Avatar.DT = set_combine(sets.idle.DT, {
        main        = "Nirvana",
    })

    sets.idle.Avatar.Favor = {
        head=gear.EmpyreanHead
    }

    sets.idle.Avatar.Melee = {
        main        = { name     = "Gridarvor",
                        augments = {'Pet: Accuracy+70','Pet: Attack+70','Pet: "Dbl. Atk."+15',}},
        sub         = "Vox Grip",
        ammo        = "Epitaph",
        head        = gear.EmpyreanHead,
        body        = "Shomonjijoe +1",
        hands       = gear.ArtefactHands,
        legs        = gear.ArtefactLegs,
        feet        = "Tali'ah Crackows +2",
        neck        = "Shulmanu Collar",
        waist       = "Incarnation Sash",
        left_ear    = "Lugalbanda Earring",
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Varar Ring +1",
        right_ring  = "Cath Palug Ring",
        back        = gear.AmbuscadeCapePhys,
    }

    sets.idle.Spirit = {}

    sets.idle.Spirit.DT = sets.idle.Avatar.DT

    sets.idle.Spirit.Refresh = set_combine(sets.idle.Avatar.Refresh, {
        legs        = gear.RelicLegs,
        neck        = "Incanter's Torque",
        waist       = "Lucidity Sash",
    })

    --------------------------------------
    -- Summonging Magic Related Sets
    --------------------------------------
    sets.SummoningMagic = {
        main        = { name     = "Espiritus",         --  +15
                        augments = {'Summoning magic skill +15','Pet: Mag. Acc.+30','Pet: Damage taken -4%',}},
        sub         = "Vox Grip",                       --  + 3
        -- ammo="Sancus Sachet",
        head        = gear.EmpyreanHead,                --  +23
        body        = "Baayami Robe",                   --  +32
        hands       = "Lamassu Mitts +1",               --  +22
        legs        = gear.EmpyreanLegs,                --  +30
        feet        = "Baayami Sabots",                 --  +24
        neck        = "Incanter's Torque",              --  +10
        waist       = "Kobo Obi",                       --  + 8
        left_ear    = "Lodurr Earring",                 --  +10
        right_ear   = "Andoaa Earring",                 --  + 5
        left_ring   = "Stikini Ring +1",                --  + 8
        right_ring  = "Evoker's Ring",                  --  +10
        back        = { name     = "Conveyance Cape",   --  +9
                        augments = {'Summoning magic skill +1','Pet: Enmity+5','Blood Pact Dmg.+3','Blood Pact ab. del. II -3',}},
    }

    sets.precast.JA["Elemental Siphon"] = set_combine(sets.SummoningMagic, {
        ammo        = "Esper Stone +1",                 --  +20
        head        = { name     = "Telchine Cap",      --  +35
                        augments = {'Mag. Evasion+25','"Elemental Siphon"+35','Enh. Mag. eff. dur. +10',}},
        hands       = { name     = "Telchine Gloves",   --  +35
                        augments = {'Mag. Evasion+23','"Elemental Siphon"+35','Enh. Mag. eff. dur. +10',}},
        legs        = { name     = "Telchine Braconi",  --  +35
                        augments = {'Mag. Evasion+22','"Elemental Siphon"+35','Enh. Mag. eff. dur. +10',}},
        feet        = gear.EmpyreanFeet,                --  +80
    })

    --------------------------------------
    -- Precast Sets
    --------------------------------------
    -- Precast sets to enhance JAs
    sets.precast.JA['Astral Flow'] = {
        head        = gear.RelicHead
    }

    sets.precast.JA['Mana Cede'] = {
        hands=gear.EmpyreanHands
    }

    -- Pact delay reduction gear
    sets.precast.BloodPact = {
        --  Totall BP: -16 (capped at -15)
        head        = gear.RelicHead,               --  BP: -10
        hands       = gear.RelicHands,              --  BP: -6
        --  Total BP2: -15
        main        = { name     = "Espiritus",     --  BP2: -2
                        augments = {'Summoning magic skill +15','Pet: Mag. Acc.+30','Pet: Damage taken -4%',}},
        ammo        = "Sancus Sachet",              --  BP2: -6
        body        = gear.RelicBody,               --  BP2: -2
        feet        = gear.RelicFeet,               --  BP2: -2
        back        = "Conveyance Cape",            --  BP2: -3
    }

    sets.precast.BloodPactWard = sets.precast.BloodPact
    sets.precast.BloodPactRage = sets.precast.BloodPact

    -- Fast cast sets for spells
    sets.precast.FC = {
        main        = "Oranyan",            -- FC +7%
        sub         = "Clerisy Strap",      -- FC +2%
        head        = "Revealer's Crown",   -- FC +5%
        body        = "Inyanga Jubbah +2",  -- FC +14%
        hands       = "Nyame Gauntlets",    -- 0%, Damage taken -7%
        legs        = "Orvail Pants +1",    -- FC +5%
        feet        = "Regal Pumps +1",     -- FC +4~7%
        neck        = "Baetyl Pendant",     -- FC +4%
        waist       = "Embla Sash",         -- FC +5%
        left_ear    = "Loquac. Earring",    -- FC +2%
        right_ear   = "Malignance Earring", -- FC +4%
        left_ring   = "Kishar Ring",        -- FC +4%
        right_ring  = "Lebeche Ring",       -- Quick Magic +2%
        back        = "Perimede Cape",      -- Quick Magic +4%
    }

    sets.precast.FC["Enhancing Magic"] = set_combine(sets.precast.FC, {
        waist       = "Siegel Sash"
    })

    sets.precast.FC["Stoneskin"] = set_combine(sets.precast.FC["Enhancing Magic"], {
        head        = "Umuthi Hat",
        hands       = "Carapacho Cuffs",
        legs        = "Doyen Pants",
    })

    sets.precast.FC["Healing Magic"] = set_combine(sets.precast.FC, {
        main        = "Vadose Rod",
        sub         = "Culminus"
    })

    sets.precast.FC["Cure"] = set_combine(sets.precast.FC["Healing Magic"], {
        main        = "Vadose Rod",
        sub         = "Sors Shield",
        head        = { name="Vanya Hood", augments={'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        body        = "Heka's Kalasiris",
        legs        = "Doyen Pants",
        feet        = { name="Vanya Clogs", augments={'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        right_ear   = "Mendi. Earring",
        back        = "Pahtli Cape",
    })
    sets.precast.FC["Curaga"] = sets.precast.FC["Cure"]

    sets.precast.FC["Summoning Magic"] = set_combine(sets.precast.FC, {
        body = "Baayami Robe",
    })

    --  No main or sub in these sets, because a weapon change resets TP
    sets.precast.WS = {}

    --  Magical, light element, 70% MND / 30% STR
    sets.precast.WS["Garland of Bliss"] = {
        ammo        = "Oshasha's Treatise",     --  WS damage +3%
        head        = "C. Palug Crown",         --  MND +34, Magic Atk. Bonus +45
        body        = "Nyame Mail",
        hands       = "Nyame Gauntlets",
        legs        = "Nyame Flanchard",
        feet        = "Nyame Sollerets",
        neck        = "Baetyl Pendant",         --  Magic Atk. Bonus +13
        waist       = "Fotia Belt",
        left_ear    = "Malignance Earring",     --  MND +8, Magic Atk. Bonus +8
        right_ear   = "Hecate's Earring",       --  Magic Atk. Bonus +6
        left_ring   = "Epaminondas's Ring",     --  WS damage +5%
        right_ring  = "Freke Ring",             --  Magic Atk. Bonus +8
        back        = "Aurist's Cape +1",       --  MND +8
    }

    --  Physical, 3 hits, 73% to 85% INT
    sets.precast.WS["Shattersoul"] = {
        ammo        = "Oshasha's Treatise",     --  WS damage +3%
        head        = "Nyame Helm",
        body        = "Nyame Mail",
        hands       = "Nyame Gauntlets",
        legs        = "Nyame Flanchard",
        feet        = "Nyame Sollerets",
        neck        = "Null Loop",              --  Acc +50
        waist       = "Grunfeld Rope",          --  Attack +20, DA +2%
        left_ear    = "Telos Earring",          --  Acc +10, Attack +10
        right_ear   = "Brutal Earring",         --  DA +5%
        left_ring   = "Epaminondas's Ring",     --  WS damage +5%
        right_ring  = "Freke Ring",             --  INT +10
        back        = "Null Shawl",             --  Acc +50, DA +7%
    }

    --------------------------------------
    -- Midcast sets
    --------------------------------------
    sets.midcast.Cure = {
        main        = "Raetic Rod +1",
        sub         = "Sors Shield",
        ammo        = "Quartz Tathlum +1",
        head        = { name     = "Vanya Hood",
                        augments = {'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        body        = "Heka's Kalasiris",
        hands       = "Inyan. Dastanas +2",
        legs        = "Assid. Pants +1",
        feet        = { name     = "Vanya Clogs",
                        augments = {'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        neck        = "Incanter's Torque",
        waist       = "Bishop's Sash",
        left_ear    = "Beatific Earring",
        right_ear   = "Meili Earring",
        left_ring   = "Jann. Ring +1",
        right_ring  = "Sirona's Ring",
        back        = "Altruistic Cape",
    }

    sets.midcast.Curaga = sets.midcast.Cure

    sets.midcast.CureWeather = set_combine(sets.midcast.Cure, {
        waist       = "Hachirin-no-Obi",
        back        = "Twilight Cape",
    })

    sets.midcast["Enhancing Magic"] = {
        main        = "Oranyan",
        sub         = "Khonsu",
        ammo        = "Sancus Sachet",
        head        = "Befouled Crown",
        body        = "Anhur Robe",
        hands       = "Inyan. Dastanas +2",
        legs        = "Shedir Seraweels",
        feet        = { name     = "Telchine Pigaches",
                        augments = {'Mag. Evasion+25','"Elemental Siphon"+35','Enh. Mag. eff. dur. +10',}},
        neck        = "Incanter's Torque",
        waist       = "Embla Sash",
        left_ear    = "Mimir Earring",
        right_ear   = "Andoaa Earring",
        left_ring   = "Stikini Ring +1",
        right_ring  = "Stikini Ring",
        back        = "Merciful Cape",
    }

    sets.midcast["Aquaveil"] = set_combine(sets.midcast["Enhancing Magic"], {
        main        = "Vadose Rod",
        legs        = "Shedir Seraweels",
        waist       = "Emphatikos Rope",
    })

    sets.midcast["Stoneskin"] = set_combine(sets.midcast["Enhancing Magic"], {
        neck        = "Nodens Gorget",
        legs        = "Shedir Seraweels",
        right_ear   = "Earthcry Earring",
        waist       = "Siegel Sash",
    })

    sets.midcast["Barspell"] = set_combine(sets.midcast["Enhancing Magic"], {
        legs        = "Shedir Seraweels",
    })

    -- Avatar pact sets.  All pacts are Ability type.

    sets.midcast.Pet.BloodPactWard = sets.SummoningMagic

    sets.midcast.Pet.DebuffBloodPactWard = {
        main        = { name     = "Espiritus",
                        augments = {'Summoning magic skill +15','Pet: Mag. Acc.+30','Pet: Damage taken -4%',}},
        sub         = "Vox Grip",
        ammo        = "Epitaph",
        head        = gear.ArtefactHead,
        body        = gear.ArtefactBody,
        hands       = gear.ArtefactHands,
        legs        = gear.ArtefactLegs,
        feet        = gear.ArtefactFeet,
        neck        = "Adad Amulet",
        waist       = "Incarnation Sash",
        left_ear    = "Lugalbanda Earring",
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "C. Palug Ring",
        right_ring  = "Evoker's Ring",
        back        = gear.AmbuscadeCapeMagic,
    }

    sets.midcast.Pet.DebuffBloodPactWard.Acc = sets.midcast.Pet.DebuffBloodPactWard

    sets.midcast.Pet.PhysicalBloodPactRage = {
        main        = { name     = "Gridarvor",
                        augments = {'Pet: Accuracy+70','Pet: Attack+70','Pet: "Dbl. Atk."+15',}},
        sub         = "Elan Strap +1",
        ammo        = "Epitaph",
        head        = gear.ApogeeHeadPhys,
        body        = gear.RelicBody,
        hands       = gear.MerlinicHandsPhysAtt,
        legs        = gear.ApogeeLegsPhys,
        feet        = gear.ApogeeFeetPhys,
        neck        = "Shulmanu Collar",
        waist       = "Regal Belt",
        left_ear    = "Lugalbanda Earring",
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Varar Ring +1",
        right_ring  = "Varar Ring +1",
        back        = gear.AmbuscadeCapePhys,
    }

    sets.midcast.Pet['Flaming Crush'] = {
        main="Nirvana",
        sub="Elan Strap +1",
        ammo={ name="Epitaph", augments={'Path: A',}},
        head="C. Palug Crown",
        body=gear.ArtefactBody,
        hands="Beckoner's bracers +3",
        legs={ name="Apogee Slacks +1", augments={'Pet: STR+20','Blood Pact Dmg.+14','Pet: "Dbl. Atk."+4',}},
        feet="Beck. Pigaches +3",
        neck="Shulmanu Collar",
        waist="Regal Belt",
        left_ear="Lugalbanda Earring",
        right_ear=gear.EmpyreanEarring,
        left_ring="Varar Ring +1",
        right_ring="Varar Ring +1",
        back=gear.AmbuscadeCapeMagic,
    }



    sets.midcast.Pet.PhysicalBloodPactRage.Acc = {
        main        = { name     = "Gridarvor",
                        augments = {'Pet: Accuracy+70','Pet: Attack+70','Pet: "Dbl. Atk."+15',}},
        sub         = "Elan Strap +1",
        ammo        = "Epitaph",
        head        = gear.ArtefactHead,
        body        = gear.ArtefactBody,
        hands       = gear.ArtefactHands,
        legs        = gear.ArtefactLegs,
        feet        = gear.ArtefactFeet,
        neck        = "Shulmanu Collar",
        waist       = "Klouskap Sash",
        left_ear    = "Lugalbanda Earring",
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Varar Ring +1",
        right_ring  = "Varar Ring +1",
        back        = gear.AmbuscadeCapePhys,
    }

    sets.midcast.Pet.MagicalBloodPactRage = {
        main        = { name     = "Espiritus",
                        augments = {'Summoning magic skill +15','Pet: Mag. Acc.+30','Pet: Damage taken -4%',}},
        sub         = "Elan Strap +1",
        ammo        = "Epitaph",
        head        = gear.RelicHead,
        body        = gear.ArtefactBody,
        hands       = gear.MerlinicHandsMagicAtt,
        legs        = gear.RelicLegs,
        feet        =  gear.ApogeeFeetMagic,
        neck        = "Adad Amulet",
        waist       = "Regal Belt",
        left_ear    = "Lugalbanda Earring",
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Varar Ring +1",
        right_ring  = "Varar Ring +1",
        back        = gear.AmbuscadeCapeMagic,
    }

    sets.midcast.Pet.MagicalBloodPactRage['Ifrit'] = set_combine(sets.midcast.Pet.MagicalBloodPactRage, {
        right_ring       = "Fervor Ring"
    })

    sets.midcast.Pet.MagicalBloodPactRage.Acc = sets.midcast.Pet.MagicalBloodPactRage

    sets.midcast.Pet.MeritBP = set_combine(sets.midcast.Pet.MagicalBloodPactRage, {
        body        = gear.RelicBody,
        hands       = gear.RelicHands,
        legs        = gear.RelicLegs,
        feet        = gear.RelicFeet,
    })

    sets.midcast.Trust = {
        main        = "Bolelabunga",
        sub         = "Ammurapi Shield",
        ammo        = "Sancus Sachet",
        head        = "Inyanga Tiara +2",
        body        = "Inyanga Jubbah +2",
        hands       = "Inyanga Dastanas +2",
        legs        = "Inyanga Shalwar +2",
        feet        = "Inyanga Crackows +2"
    }

    sets.Kiting = {feet="Herald's Gaiters"}

    --  Added when Sneak or Invisible is on
    sets.movement = sets.Kiting


    --------------------------------------
    -- Engaged sets
    --------------------------------------

    --  Both sets balance accuracy and multi-attack. Simulated with wsdist at master level 43.
    --  Main and sub are the same in both, so summoning or releasing a pet does not reset TP.

    --  No pet.  Acc +402, DA +26%, TA +6%, DT -27%
    sets.engaged = {
        main        = "Nirvana",                --  Acc +30
        sub         = "Elan Strap +1",
        ammo        = "Oshasha's Treatise",     --  Acc +5
        head        = "Nyame Helm",             --  Acc +45, DA +4%
        body        = "Tali'ah Manteel +2",     --  Acc +46, TA +6%
        hands       = "Tali'ah Gages +2",       --  Acc +43, Crit +8%
        legs        = "Nyame Flanchard",        --  Acc +40, DA +5%
        feet        = "Nyame Sollerets",        --  Acc +48, DA +4%
        neck        = "Null Loop",              --  Acc +50, DT -5%
        waist       = "Klouskap Sash",          --  Acc +15, Haste +8%
        left_ear    = "Telos Earring",          --  Acc +10, DA +1%, Store TP +5
        right_ear   = "Brutal Earring",         --  DA +5%, Store TP +1
        left_ring   = "Chirich Ring +1",        --  Acc +10, Store TP +6
        right_ring  = "Chirich Ring +1",        --  Acc +10, Store TP +6
        back        = "Null Shawl",             --  Acc +50, DA +7%, Store TP +7
    }

    --  Pet out.  Acc +379, DA +26%, TA +6%, DT -15%.  Pet: Acc +344, DA +5%
    --  For high evasion monsters, change neck to Null Loop.
    sets.engaged.Pet = {
        main        = "Nirvana",                --  Acc +30, Perpetuation -8
        sub         = "Elan Strap +1",
        ammo        = "Epitaph",                --  Pet: Acc +30
        head        = "Nyame Helm",             --  Acc +45, DA +4%.  Pet: Acc +50
        body        = "Tali'ah Manteel +2",     --  Acc +46, TA +6%.  Pet: Acc +46
        hands       = "Tali'ah Gages +2",       --  Acc +43, Crit +8%.  Pet: Acc +43
        legs        = "Nyame Flanchard",        --  Acc +40, DA +5%.  Pet: Acc +50
        feet        = gear.EmpyreanFeet,        --  Acc +60, Perpetuation -9.  Pet: Acc +60
        neck        = "Shulmanu Collar",        --  Acc +20, DA +3%.  Pet: Acc +20, DA +5%
        waist       = "Klouskap Sash",          --  Acc +15, Haste +8%.  Pet: Acc +15, Haste +8%
        left_ear    = "Sroda Earring",          --  DA +7%.  Pet: Damage +10
        right_ear   = "Crep. Earring",          --  Acc +10, Store TP +5.  Pet: Acc +10, Store TP +5
        left_ring   = "Varar Ring +1",          --  Acc +10, Store TP +6.  Pet: Acc +10
        right_ring  = "Varar Ring +1",          --  Acc +10, Store TP +6.  Pet: Acc +10
        back        = "Null Shawl",             --  Acc +50, DA +7%, Store TP +7
    }

end
