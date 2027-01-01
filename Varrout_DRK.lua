--  https://www.bg-wiki.com/ffxi/Community_Dark_Knight_Guide
--  Gear built from exports/Varrout_wearable_2026-12-31.lua
--  Item names use the exported (short) names so they match GearSwap exactly.

include('Mote-Globals.lua')
include('Lib_DRK.lua')

local DEFAULT_MACRO_BOOK = 8
local DEFAULT_MACRO_PAGE = 1
local DEFAULT_LOCKSTYLE_SET = '013'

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
    gear.ArtefactHead      = "Ig. Burgeonet +2"         --  Ignominy Burgeonet +2
    gear.ArtefactBody      = "Ignominy Cuirass +2"
    gear.ArtefactHands     = "Ig. Gauntlets +2"         --  Ignominy Gauntlets +2
    gear.ArtefactLegs      = "Ig. Flanchard +3"           --  Ignominy Flanchard +3
    gear.ArtefactFeet      = "Ig. Sollerets +2"         --  Ignominy Sollerets +2

    gear.RelicHead         = { name = "Fall. Burgeonet +3",     augments = {'Enhances "Dark Seal" effect',}}
    gear.RelicBody         = { name = "Fall. Cuirass +2",       augments = {'Enhances "Blood Weapon" effect',}}
    gear.RelicHands        = { name = "Fall. Fin. Gaunt. +2",   augments = {'Enhances "Diabolic Eye" effect',}}
    gear.RelicLegs         = { name = "Fall. Flanchard +3",     augments = {'Enhances "Muted Soul" effect',}}
    gear.RelicFeet         = { name = "Fall. Sollerets +2",     augments = {'Enhances "Desperate Blows" effect',}}

    gear.EmpyreanHead      = "Heath. Bur. +3"           --  Heathen's Burgeonet +3
    gear.EmpyreanBody      = "Heath. Cuirass +3"        --  Heathen's Cuirass +3
    gear.EmpyreanHands     = "Heath. Gauntlets +3"      --  Heathen's Gauntlets +3
    gear.EmpyreanLegs      = "Heath. Flanchard +3"      --  Heathen's Flanchard +3
    gear.EmpyreanFeet      = "Heath. Sollerets +3"      --  Heathen's Sollerets +3

    gear.RelicNeck         = { name = "Abyssal Beads +1", augments = {'Path: A',}}
    gear.EmpyreanEarring   = { name = "Heath. Earring +1", augments = {'System: 1 ID: 1676 Val: 0','Accuracy+14','Mag. Acc.+14','Weapon skill damage +3%',}}

    --  REMA Weapons (owned: Caladbolg, Anguta)
    --  Great Sword
    gear.WeaponRelicGS      = "Ragnarok"
    gear.WeaponEmpyreanGS   = "Caladbolg"
    gear.WeaponPrimeGS      = "Helheim"

    --  Scythe
    gear.WeaponRelicScythe      = "Apocalypse"
    gear.WeaponMythicScythe     = "Liberator"
    gear.WeaponEmpyreanScythe   = "Redemption"
    gear.WeaponAeonicScythe     = "Anguta"
    gear.WeaponPrimeScythe      = "Foenaria"

    --  Ambuscade Capes
    gear.AmbuCape = {}
    gear.AmbuCape['TP'] = { name = "Ankou's Mantle", augments = {'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dbl.Atk."+10','Occ. inc. resist. to stat. ailments+10',}}
    gear.AmbuCape['WS'] = { name = "Ankou's Mantle", augments = {'STR+20','Accuracy+20 Attack+20','Attack+10','Weapon skill damage +10%',}}
    --  Guide version of the WS cape: Attack+10 -> STR+10 (Sap), empty 5th slot -> PDT-10% or Status Resist+10 (Resin)

    --  TODO: capes to make (augments per the BG-Wiki Community DRK Guide).  Uncomment each once made, then
    --  uncomment its 'back' line in the matching set.  Check the augment text against //gs export output
    --  and fix it here if the order or wording differs.
    -- gear.AmbuCape['WS_VIT']    = { name = "Ankou's Mantle", augments = {'VIT+20','Accuracy+20 Attack+20','VIT+10','Weapon skill damage +10%','Phys. dmg. taken-10%',}}         --  Torcleaver, Scourge, Herculean Slash
    -- gear.AmbuCape['WS_STR_DA'] = { name = "Ankou's Mantle", augments = {'STR+20','Accuracy+20 Attack+20','STR+10','"Dbl.Atk."+10','Phys. dmg. taken-10%',}}                --  Resolution, Guillotine (MultiHit)
    -- gear.AmbuCape['WS_INT_DA'] = { name = "Ankou's Mantle", augments = {'INT+20','Accuracy+20 Attack+20','INT+10','"Dbl.Atk."+10','Phys. dmg. taken-10%',}}                --  Entropy
    -- gear.AmbuCape['WS_Magic']  = { name = "Ankou's Mantle", augments = {'INT+20','Mag. Acc+20 /Mag. Dmg.+20','INT+10','Weapon skill damage +10%','Phys. dmg. taken-10%',}}  --  Infernal Scythe, Shadow of Death
    -- gear.AmbuCape['FC']        = { name = "Ankou's Mantle", augments = {'INT+20','Mag. Acc+20 /Mag. Dmg.+20','Mag. Acc.+10','"Fast Cast"+10','Phys. dmg. taken-10%',}}       --  Fast Cast, Dark Magic, Absorb, Stun

    --  Nyame
    gear.NyameHead  = { name = "Nyame Helm",      augments = {'Path: B',}}
    gear.NyameBody  = { name = "Nyame Mail",      augments = {'Path: B',}}
    gear.NyameHands = { name = "Nyame Gauntlets", augments = {'Path: B',}}
    gear.NyameLegs  = { name = "Nyame Flanchard", augments = {'Path: B',}}
    gear.NyameFeet  = { name = "Nyame Sollerets", augments = {'Path: B',}}

    --  Sakpata's
    gear.Sakpata = {}
    gear.Sakpata['Head']  = { name = "Sakpata's Helm",      augments = {'Path: A',}}
    gear.Sakpata['Body']  = { name = "Sakpata's Plate",     augments = {'Path: A',}}
    gear.Sakpata['Hands'] = { name = "Sakpata's Gauntlets", augments = {'Path: A',}}
    gear.Sakpata['Legs']  = { name = "Sakpata's Cuisses",   augments = {'Path: A',}}
    gear.Sakpata['Feet']  = { name = "Sakpata's Leggings",  augments = {'Path: A',}}

    gear.Moonshade  = { name = "Moonshade Earring", augments = {'Accuracy+4','TP Bonus +250',}}
    gear.Leyline    = { name = "Leyline Gloves",    augments = {'Accuracy+15','Mag. Acc.+15','"Mag.Atk.Bns."+15','"Fast Cast"+3',}}
    gear.Carmine    = { name = "Carmine Cuisses +1", augments = {'Accuracy+20','Attack+12','"Dual Wield"+6',}}
    gear.CoisteBodhar = { name = "Coiste Bodhar", augments = {'Path: A',}}     --  R30

    --  Sworn (Limbus).  Platemail R23: Triple Attack +5%.  Brais: no augments
    gear.SwornBody  = { name = "Sworn Platemail", augments = {'Path: A',}}
    gear.SwornLegs  = "Sworn Brais"

    --  Schere Earring (R23/25) costs MP per melee hit.  Ctrl + ` toggles it off; the lib then swaps
    --  gear.SchereAlt into whichever ear Schere was in (engaged and weapon skill sets).
    gear.Schere     = { name = "Schere Earring", augments = {'Path: A',}}
    gear.SchereAlt  = "Brutal Earring"

    --  Vim Torque +1 drains HP.  Alt + ` toggles it off; the lib then swaps gear.VimTorqueAlt into the
    --  neck slot of any engaged or weapon skill set that uses gear.VimTorque.
    gear.VimTorque    = { name = "Vim Torque +1", augments = {'Path: A',}}
    gear.VimTorqueAlt = gear.RelicNeck                  --  Abyssal Beads +1

    --  ----------------------------------------------------------------------------------------------------
    --   Utility Sets (referenced by Lib_DRK.lua)
    --  ----------------------------------------------------------------------------------------------------
    sets.Movement = {
        legs        = gear.Carmine,                     --  Movement Speed +18%
    }

    sets.Obi = {
        waist       = "Hachirin-no-Obi",                --  Only equipped when day/weather bonus is positive
    }

    sets.buff = {}
    sets.buff.Doom = {
        waist       = "Gishdubar Sash",                 --  Cursna received
    }

    --  Scarlet Delirium: worn (on top of idle/engaged) only while it waits for the next hit (buff id 479).
    --  Bonus = half of the HP% lost to that hit, so: low max HP, no DT- gear.  Community DRK Guide Tier 1.
    --  WARNING: no DT- in any mode, Turtle too, until the hit lands.
    sets.buff['Scarlet Delirium'] = {
        ammo        = gear.CoisteBodhar,
        head        = gear.ArtefactHead,
        body        = gear.ArtefactBody,
        hands       = gear.ArtefactHands,
        legs        = gear.ArtefactLegs,
        feet        = gear.ArtefactFeet,
        neck        = gear.RelicNeck,                   --  Abyssal Beads +1
        waist       = "Ioskeha Belt +1",
        left_ear    = "Telos Earring",
        right_ear   = "Brutal Earring",
        left_ring   = "Niqmaddu Ring",
        right_ring  = "Metamor. Ring +1",
        back        = "Null Shawl",
    }

    sets.RollersRing = {
        right_ring  = "Roller's Ring",
    }

    --  Enmity +16: all the Enmity+ gear that is owned and that DRK can wear.  Empty slots keep the gear you have on.
    --  To get: Loess Barbuta (+9, more with rank), Emet Harness +1 (+10), Macabre Gaunt. +1 (+7), Brontes Cuisses (+7),
    --          Eschite Greaves (+8), Trux Earring (+5), Cryptic Earring (+4), Supershear Ring / Eihwaz Ring (+5),
    --          Goading Belt (+3), Reiki Cloak (+6)
    sets.Enmity = {
        ammo        = "Sapience Orb",                   --  Enmity +2
        neck        = "Unmoving Collar +1",             --  Enmity +10
        left_ring   = "Petrov Ring",                    --  Enmity +4
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Job Abilities
    --  ----------------------------------------------------------------------------------------------------
    sets.precast.JA['Weapon Bash']      = { hands = gear.ArtefactHands }
    sets.precast.JA['Souleater']        = { head  = gear.ArtefactHead }
    sets.precast.JA['Arcane Circle']    = { feet  = gear.ArtefactFeet }
    sets.precast.JA['Dark Seal']        = { head  = gear.RelicHead }
    sets.precast.JA['Blood Weapon']     = { body  = gear.RelicBody }
    sets.precast.JA['Diabolic Eye']     = { hands = gear.RelicHands }
    sets.precast.JA['Last Resort']      = { feet  = gear.RelicFeet, back = gear.AmbuCape['TP'] }    --  Desperate Blows
    sets.precast.JA['Nether Void']      = { legs  = gear.EmpyreanLegs }
    sets.precast.JA['Provoke']          = sets.Enmity       --  /WAR

    --  ----------------------------------------------------------------------------------------------------
    --   Weapon Skills
    --  ----------------------------------------------------------------------------------------------------
    --  Each category has a Normal and a HighBuff set.  WeaponskillMode 'Auto' picks HighBuff when 2+ of
    --  Chaos Roll / Attack Boost / Minuet / Berserk / Last Resort are up (see Lib_DRK.lua).
    --
    --  Normal   = attack not capped: Attack and WSD both pay off, so Nyame (WSD) on body/hands.
    --  HighBuff = attack capped: Attack on gear is wasted and PDL starts to matter.
    --             Only the right ear changes: Heath. Earring +1 (PDL +8%) for Thrud Earring.
    --             wsdist 2027-01-01, Nyame R25: Sakpata's body/hands lose to Nyame unless attack is fully capped.
    --             Sroda Ring (PDL) gains at most 3% over Regal Ring, and loses a lot if you miss.
    --  Feet     = Heath. Sollerets +3 (WSD +12%) in every WS set.  wsdist 2026-12-31: +1% to +12% against the
    --             old feet (Nyame, Flamma), with Nyame at R15 and at R25.
    --             Knobkierrie stays: its WSD beats Crepuscular Pebble's PDL.
    sets.precast.WS = {}

    --  Default: single hit, STR, WSD.  Any WS not listed below uses this.
    sets.precast.WS['Normal'] = {
        ammo        = "Knobkierrie",
        head        = gear.EmpyreanHead,
        body        = gear.NyameBody,
        hands       = gear.NyameHands,
        legs        = gear.NyameLegs,                   --  Was Fall. Flanchard +3.  Better only at Nyame R25
        feet        = gear.EmpyreanFeet,                --  Was Nyame Sollerets
        neck        = gear.RelicNeck,
        waist       = { name = "Sailfi Belt +1", augments = {'Path: A',}},
        left_ear    = gear.Moonshade,
        right_ear   = "Thrud Earring",
        left_ring   = "Epaminondas's Ring",
        right_ring  = "Regal Ring",
        back        = gear.AmbuCape['WS'],
    }
    sets.precast.WS['HighBuff'] = set_combine(sets.precast.WS['Normal'], {
        right_ear   = gear.EmpyreanEarring,             --  PDL +8%.  Right ear only
    })

    --  Single hit, VIT (Torcleaver, Scourge)
    sets.precast.WS['VIT'] = {}
    sets.precast.WS['VIT']['Normal'] = set_combine(sets.precast.WS['Normal'], {
        head        = gear.NyameHead,
        -- back     = gear.AmbuCape['WS_VIT'],      --  TODO: make cape
    })
    sets.precast.WS['VIT']['HighBuff'] = set_combine(sets.precast.WS['HighBuff'], {
        head        = gear.NyameHead,
        -- back     = gear.AmbuCape['WS_VIT'],      --  TODO: make cape
    })

    --  Multi-hit: WSD only applies to the first hit, so Sakpata's DA + PDL win in both modes
    sets.precast.WS['MultiHit'] = {}
    sets.precast.WS['MultiHit']['Normal'] = set_combine(sets.precast.WS['Normal'], {
        ammo        = gear.CoisteBodhar,
        head        = gear.Sakpata['Head'],
        body        = gear.Sakpata['Body'],
        hands       = gear.Sakpata['Hands'],
        legs        = gear.ArtefactLegs,                --  Double Attack.  Was Sakpata's Cuisses (-9% DT)
        feet        = gear.EmpyreanFeet,                --  Was Flam. Gambieras +2
        waist       = "Fotia Belt",
        right_ear   = gear.Schere,              --  Swapped for gear.SchereAlt when the Schere toggle is off
        left_ring   = "Niqmaddu Ring",
        back        = gear.AmbuCape['TP'],
        -- back     = gear.AmbuCape['WS_STR_DA'],   --  TODO: make cape, then replace the line above
    })
    --  Sroda Ring here: +3% at most, and a large loss if you miss (wsdist).  Same set for both modes
    sets.precast.WS['MultiHit']['HighBuff'] = sets.precast.WS['MultiHit']['Normal']

    --  Scythe multi-hit: Nyame and the WSD cape beat Sakpata's here (not on Resolution).  Same set for both modes.
    --  wsdist 2027-01-01, Nyame R25, against MultiHit: Insurgency +11% to +24%, Entropy +1% to +13%, Guillotine -2% to +9%
    sets.precast.WS['ScytheMultiHit'] = {}
    sets.precast.WS['ScytheMultiHit']['Normal'] = set_combine(sets.precast.WS['MultiHit']['Normal'], {
        head        = gear.EmpyreanHead,
        body        = gear.NyameBody,
        hands       = gear.NyameHands,
        legs        = gear.NyameLegs,
        back        = gear.AmbuCape['WS'],
    })
    sets.precast.WS['ScytheMultiHit']['HighBuff'] = sets.precast.WS['ScytheMultiHit']['Normal']

    --  Entropy: INT 85%.  Own set so it can take the INT DA cape.
    sets.precast.WS['Entropy'] = {}
    sets.precast.WS['Entropy']['Normal'] = set_combine(sets.precast.WS['ScytheMultiHit']['Normal'], {
        -- back     = gear.AmbuCape['WS_INT_DA'],   --  TODO: make cape
    })
    sets.precast.WS['Entropy']['HighBuff'] = set_combine(sets.precast.WS['ScytheMultiHit']['HighBuff'], {
        -- back     = gear.AmbuCape['WS_INT_DA'],   --  TODO: make cape
    })

    --  Magical: WSD / MAB / INT-MND.  Obi swapped in by the lib when day/weather is favourable.
    --  Attack doesn't apply to magic damage, so HighBuff is the same set.
    sets.precast.WS['Magic'] = {}
    sets.precast.WS['Magic']['Normal'] = set_combine(sets.precast.WS['Normal'], {
        head        = gear.NyameHead,
        hands       = gear.RelicHands,                  --  Magic Attack Bonus +55.  Was Founder's Gauntlets (+35)
        legs        = gear.NyameLegs,
        neck        = "Baetyl Pendant",
        right_ear   = "Malignance Earring",
        waist       = "Eschan Stone",                   --  Magic Attack Bonus +7, Magic Accuracy +7.  Was Sailfi Belt +1
        right_ring  = "Metamor. Ring +1",
        -- back     = gear.AmbuCape['WS_Magic'],    --  TODO: make cape
    })
    sets.precast.WS['Magic']['HighBuff'] = sets.precast.WS['Magic']['Normal']

    --  Great Sword
    sets.precast.WS['Torcleaver']       = sets.precast.WS['VIT']        --  VIT 80%
    sets.precast.WS['Scourge']          = sets.precast.WS['VIT']        --  STR/VIT 40%
    sets.precast.WS['Resolution']       = sets.precast.WS['MultiHit']   --  STR 85%, 5 hits
    sets.precast.WS['Ground Strike']    = sets.precast.WS
    sets.precast.WS['Herculean Slash']  = sets.precast.WS['Magic']      --  Guide uses the VIT WSD cape here

    --  Scythe
    sets.precast.WS['Cross Reaper']     = sets.precast.WS               --  STR/MND 60%
    sets.precast.WS['Quietus']          = sets.precast.WS               --  STR/MND 60%
    sets.precast.WS['Catastrophe']      = sets.precast.WS               --  STR/INT 40%
    sets.precast.WS['Insurgency']       = sets.precast.WS['ScytheMultiHit']   --  STR/INT 20%, 4 hits
    sets.precast.WS['Guillotine']       = sets.precast.WS['ScytheMultiHit']
    sets.precast.WS['Infernal Scythe']  = sets.precast.WS['Magic']
    sets.precast.WS['Shadow of Death']  = sets.precast.WS['Magic']
    sets.precast.WS['Dark Harvest']     = sets.precast.WS['Magic']

    --  Axe / Great Axe
    sets.precast.WS['Decimation']       = sets.precast.WS['MultiHit']
    sets.precast.WS['Upheaval']         = sets.precast.WS['MultiHit']
    sets.precast.WS['Steel Cyclone']    = sets.precast.WS

    --  Sword
    sets.precast.WS['Savage Blade']     = sets.precast.WS               --  STR/MND 50%
    sets.precast.WS['Requiescat']       = sets.precast.WS['MultiHit']
    sets.precast.WS['Sanguine Blade']   = sets.precast.WS['Magic']

    --  Club
    sets.precast.WS['Judgment']         = sets.precast.WS

    --  ----------------------------------------------------------------------------------------------------
    --   Magic
    --  ----------------------------------------------------------------------------------------------------
    sets.precast.FC = {
        ammo        = "Sapience Orb",
        head        = gear.Sakpata['Head'],             --  Fast Cast +8%.  Slot was empty
        body        = "Sacro Breastplate",              --  Fast Cast +10%.  Was Sworn Platemail (+9%)
        hands       = gear.Leyline,
        legs        = gear.SwornLegs,                   --  Fast Cast +8%
        feet        = "Odyssean Greaves",               --  Fast Cast +5%.  Slot was empty
        neck        = "Baetyl Pendant",
        left_ear    = "Malignance Earring",
        right_ear   = "Loquac. Earring",
        left_ring   = "Kishar Ring",
        right_ring  = "Lebeche Ring",                   --  Quick Magic +2%
        -- back     = gear.AmbuCape['FC'],          --  TODO: make cape
    }
    --  Must be inside sets.precast.FC: Mote does not read sets.precast['Dark Magic']
    sets.precast.FC['Dark Magic'] = set_combine(sets.precast.FC, {
        head        = gear.RelicHead,                   --  Dark magic casting time -12%
    })

    sets.midcast['Dark Magic'] = {
        ammo        = "Pemphredo Tathlum",
        head        = gear.ArtefactHead,
        body        = gear.EmpyreanBody,
        hands       = gear.RelicHands,
        legs        = gear.EmpyreanLegs,
        feet        = gear.EmpyreanFeet,
        neck        = "Erra Pendant",
        waist       = "Null Belt",
        left_ear    = "Malignance Earring",
        right_ear   = "Digni. Earring",
        left_ring   = "Evanescence Ring",
        right_ring  = "Stikini Ring +1",
        back        = "Null Shawl",
        -- back     = gear.AmbuCape['FC'],          --  TODO: make cape, then replace the line above
    }

    sets.midcast.Drain = set_combine(sets.midcast['Dark Magic'], {
        head        = gear.RelicHead,
        right_ear   = "Hirudinea Earring",
    })
    sets.midcast.Aspir = set_combine(sets.midcast.Drain, {})

    sets.midcast.Absorb = set_combine(sets.midcast['Dark Magic'], {})
    sets.midcast['Absorb-TP'] = set_combine(sets.midcast.Absorb, {
        hands       = gear.EmpyreanHands,
    })

    sets.midcast.Stun = set_combine(sets.midcast['Dark Magic'], {})

    --  Dread Spikes scales with max HP
    sets.midcast['Dread Spikes'] = {
        head        = "Hjarrandi Helm",                 --  HP+114.  Was Sakpata's Helm (HP+91)
        body        = gear.EmpyreanBody,
        hands       = "Ratri Gadlings",                 --  HP+399.  Was Sakpata's Gauntlets
        legs        = gear.SwornLegs,                   --  HP+164.  Was Sakpata's Cuisses: compare max HP in-game
        feet        = gear.Sakpata['Feet'],
        neck        = "Null Loop",                      --  HP+50.  Was Unmoving Collar +1 (no HP)
        waist       = "Plat. Mog. Belt",
        left_ear    = { name = "Odnowa Earring +1", augments = {'Path: A',}},
        right_ear   = { name = "Alabaster Earring", augments = {'Path: A',}},      --  HP+100.  Was Etiolation Earring (HP+50)
        left_ring   = "Regal Ring",                     --  HP+50.  Was Gelatinous Ring (not in export)
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Idle
    --  ----------------------------------------------------------------------------------------------------
    sets.idle = {}

    --  Sakpata's (-40% DT) + Murky Ring (-10% DT) + other DT pieces.  No Defending Ring
    sets.idle['DmgTaken'] = {
        ammo        = "Staunch Tathlum +1",
        head        = gear.Sakpata['Head'],
        body        = gear.Sakpata['Body'],
        hands       = gear.Sakpata['Hands'],
        legs        = gear.Sakpata['Legs'],
        feet        = gear.Sakpata['Feet'],
        neck        = { name = "Loricate Torque +1", augments = {'Path: A',}},
        waist       = "Plat. Mog. Belt",
        left_ear    = { name = "Odnowa Earring +1", augments = {'Path: A',}},
        right_ear   = { name = "Alabaster Earring", augments = {'Path: A',}},
        left_ring   = "Shadow Ring",                    --  Was Defending Ring.  DT is capped without it
        right_ring  = { name = "Murky Ring", augments = {'Path: A',}},
        back        = "Null Shawl",
    }

    --  Nyame (-38% DT) + Murky Ring + Alabaster Earring, with resist/MEva pieces
    sets.idle['MagicEvasion'] = {
        ammo        = "Staunch Tathlum +1",
        head        = gear.NyameHead,
        body        = gear.NyameBody,
        hands       = gear.NyameHands,
        legs        = gear.NyameLegs,
        feet        = gear.NyameFeet,
        neck        = { name = "Warder's Charm +1", augments = {'Path: A',}},
        waist       = "Null Belt",
        left_ear    = "Hearty Earring",
        right_ear   = { name = "Alabaster Earring", augments = {'Path: A',}},
        left_ring   = { name = "Murky Ring", augments = {'Path: A',}},     --  Was Defending Ring
        right_ring  = "Shadow Ring",
        back        = "Null Shawl",
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Engaged
    --  ----------------------------------------------------------------------------------------------------
    sets.engaged = {}

    sets.engaged['GlassCannon'] = {
        ammo        = gear.CoisteBodhar,
        head        = "Flam. Zucchetto +2",             --  Triple Attack +5%, Store TP +6.  Was Heath. Bur. +3
        body        = gear.Sakpata['Body'],
        hands       = gear.Sakpata['Hands'],
        legs        = gear.ArtefactLegs,                --  Double Attack.  Was Sakpata's Cuisses (-9% DT)
        feet        = "Flam. Gambieras +2",             --  Double Attack +6%, Store TP +6.  Was Heath. Sollerets +3
        neck        = gear.VimTorque,                   --  Swapped for gear.VimTorqueAlt when the Vim Torque toggle is off
        waist       = "Ioskeha Belt +1",                --  Double Attack, for two-handed weapons
        left_ear    = gear.Schere,
        right_ear   = "Telos Earring",
        left_ring   = "Niqmaddu Ring",
        right_ring  = "Chirich Ring +1",
        back        = "Null Shawl",                     --  Double Attack +7%, Store TP +7.  Was gear.AmbuCape['TP']
    }

    --  Full Sakpata's (-40% DT) + Murky Ring (-10% DT) = -50% DT (cap)
    --  All other slots: damage
    sets.engaged['Turtle'] = set_combine(sets.engaged['GlassCannon'], {
        head        = gear.Sakpata['Head'],
        legs        = gear.Sakpata['Legs'],             --  Keep: GlassCannon now uses the Ignominy legs
        feet        = gear.Sakpata['Feet'],
        neck        = gear.RelicNeck,                   --  Abyssal Beads +1.  Anu Torque is not a DRK item
        left_ear    = gear.Schere,                      --  Swapped for gear.SchereAlt when the Schere toggle is off
        right_ear   = "Telos Earring",                  --  Store TP
        left_ring   = "Niqmaddu Ring",                  --  With Schere: +5% DPS over Dedition and Chirich Ring +1 (wsdist).  Toggle off: +2.5%
        right_ring  = { name = "Murky Ring", augments = {'Path: A',}},     --  DT -10%.  Was Defending Ring
    })

    --  One-handed weapon + /WAR (auto-selected from GlassCannon by the lib)
    sets.engaged['Fencer'] = set_combine(sets.engaged['GlassCannon'], {
        waist       = { name = "Sailfi Belt +1", augments = {'Path: A',}},     --  Ioskeha's Double Attack is two-handed only
    })

    sets.engaged['SubtleBlow'] = set_combine(sets.engaged['GlassCannon'], {
        neck        = "Bathy Choker +1",                --  Subtle Blow +11.  Vim Torque +1 gives -Regen
        right_ear   = "Digni. Earring",                 --  Was Telos Earring
        left_ring   = "Chirich Ring +1",
        right_ring  = "Chirich Ring +1",
    })
end

