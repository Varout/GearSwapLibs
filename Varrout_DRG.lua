include('Mote-Globals.lua')
include('Lib_DRG.lua')

local IDLE_TP = 'TP'
local IDLE_DT = 'DT'

local ENGAGED_GLASSCANNON = 'GlassCannon'
local ENGAGED_TURTLE = 'Turtle'
local ENGAGED_FENCER = 'Fencer'
local ENGAGED_SUBTLEBLOW = 'SubtleBlow'
local ENGAGED_FULLDT = 'FullDT'

local WS_NORMAL = 'Normal'
local WS_HIGHBUFF = 'HighBuff'


--  ----------------------------------------------------------------------------------------------------
--   Job Specific Armour
--  ----------------------------------------------------------------------------------------------------
function init_gear_sets()
    gear.ArtefactHead      = "Vishap Armet +4"
    gear.ArtefactBody      = "Vishap Mail +4"
    gear.ArtefactHands     = "Vish. Fin. +4"
    gear.ArtefactLegs      = "Vishap Brais +4"
    gear.ArtefactFeet      = "Vishap Greaves +4"

    gear.RelicHead         = "Ptero. Armet +4"
    gear.RelicBody         = "Ptero. Mail +3"
    gear.RelicHands        = "Ptero. Fin. G. +4"
    gear.RelicLegs         = "Ptero. Brais +3"
    gear.RelicFeet         = "Ptero. Greaves +4"

    gear.EmpyreanHead      = "Peltast's Mezail +3"
    gear.EmpyreanBody      = "Peltast's Plackart +3"
    gear.EmpyreanHands     = "Peltast's Vambraces +3"
    gear.EmpyreanLegs      = "Peltast's Cuissots +3"
    gear.EmpyreanFeet      = "Peltast's Schynbalds +3"

    gear.RelicNeck         = { name="Dgn. Collar +2", augments={'Path: A',}}
    gear.EmpyreanEarring   = "Peltast's Earring +2"

    --  REMA Weapons
    gear.WeaponRelic       = "Gungnir"
    gear.WeaponMythic      = "Ryunohige"
    gear.WeaponEmpyrean    = ""
    gear.WeaponAeonic      = "Trishula"
    gear.WeaponPrime       = "Gae Buide"

    --  Ambuscade Capes
    gear.AmbuscadeCapeTP       = { name = "Brigantia's Mantle", augments = {'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dbl.Atk."+10','Damage taken-5%',}}
    gear.AmbuscadeCapeTPDnc    = { name = "Brigantia's Mantle", augments = {'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Store TP"+10','Damage taken-5%',}}
    gear.AmbuscadeCapeJump     = gear.AmbuscadeCapeTP

    gear.AmbuscadeCapeWSGeir   = { name = "Brigantia's Mantle", augments = {'DEX+20','Accuracy+20 Attack+20','DEX+10','Weapon skill damage +10%','Damage taken-5%',}}
    gear.AmbuscadeCapeWSSTR    = { name = "Brigantia's Mantle", augments = {'STR+20','Accuracy+20 Attack+20','Attack+10','Weapon skill damage +10%',}}
    gear.AmbuscadeCapeWSCrit   = { name = "Brigantia's Mantle", augments = {'STR+20','Accuracy+20 Attack+20','STR+10','Crit.hit rate+10','Damage taken-5%',}}
    gear.AmbuscadeCapeWSStar   = { name = "Brigantia's Mantle", augments = {'STR+20','Accuracy+20 Attack+20','STR+10','"Dbl.Atk."+10','Damage taken-5%',}}

    gear.AmbuscadeCapeFC       = { name = "Brigantia's Mantle", augments = {'Eva.+20 /Mag. Eva.+20','"Fast Cast"+10',}}
    gear.AmbuscadeCapeDT       = { name = "Brigantia's Mantle", augments = {'VIT+20','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','Pet: "Regen"+10','Damage taken-5%',}}

    --  Nyame (R25)
    gear.NyameHead  = { name = "Nyame Helm", augments = {'Path: B',}}
    gear.NyameBody  = { name = "Nyame Mail", augments = {'Path: B',}}
    gear.NyameHands = { name = "Nyame Gauntlets", augments = {'Path: B',}}
    gear.NyameLegs  = { name = "Nyame Flanchard", augments = {'Path: B',}}
    gear.NyameFeet  = { name = "Nyame Sollerets", augments = {'Path: B',}}

    --  Gleti's (R20)
    gear.GletiHead  = "Gleti's Mask"
    gear.GletiBody  = { name="Gleti's Cuirass", augments={'Path: A',}}
    gear.GletiHands = "Gleti's Gauntlets"
    gear.GletiLegs  = "Gleti's Breeches"
    gear.GletiFeet  = "Gleti's Boots"

    gear.Moonshade  = "Moonshade Earring"

    --  ----------------------------------------------------------------------------------------------------
    --   Town Sets
    --  ----------------------------------------------------------------------------------------------------
    sets.lockstyle = {
        head        = gear.ArtefactHead,
        body        = gear.ArtefactBody,
        hands       = gear.ArtefactHands,
        legs        = gear.ArtefactLegs,
        feet        = gear.ArtefactFeet,
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Idle Sets
    --  ----------------------------------------------------------------------------------------------------
    sets.Movement = {
        legs        = "Carmine Cuisses +1"
    }

    sets.Refresh = {
        head        = { name     = "Valorous Mask",
                        augments = {'VIT+4','DEX+2','"Refresh"+2','Mag. Acc.+11 "Mag.Atk.Bns."+11',}},
        left_ring   = "Gurebu's Ring",
    }

    sets.RefreshToAU = {
        right_ring  = "Balrahn's Ring",
    }

    sets.RollersRing = {
        left_Ring = "Roller's Ring",
    }

    sets.idle = {}
    sets.idle[IDLE_TP] = {
        order       = 1,
        ammo        = { name="Coiste Bodhar", augments={'Path: A',}},
        head        = gear.GletiHead,
        body        = gear.GletiBody,
        hands       = gear.GletiHands,
        legs        = gear.GletiLegs,
        feet        = gear.GletiFeet,
        neck        = "Bathy Choker +1",
        waist       = "Null Belt",
        left_ear    = { name="Odnowa Earring +1", augments={'Path: A',}},
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Gurebu's Ring",
        right_ring  = "Murky Ring",
        back        = gear.AmbuscadeCapeDT,
    }

    sets.idle[IDLE_DT] = {
        order       = 2,
        ammo        = "Staunch Tathlum +1",
        head        = "Hjarrandi Helm",
        body        = "Hjarrandi Breast.",
        hands       = gear.NyameHands,
        legs        = gear.GletiLegs,
        feet        = gear.GletiFeet,
        neck        = gear.RelicNeck,
        waist       = "Null Belt",
        left_ear    = { name="Odnowa Earring +1", augments={'Path: A',}},
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Gurebu's Ring",
        right_ring  = "Murky Ring",
        back        = gear.AmbuscadeCapeDT,
    }

    sets.PetRegen = {
        head = 'Acro Helm',
        body = gear.ArtefactBody,
        hands = 'Acro Gauntlets',
        legs = 'Acro Breeches',
        feet = gear.RelicFeet,
        back = gear.AmbuscadeCapeDT,
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Engaged Sets
    --  ----------------------------------------------------------------------------------------------------
    sets.engaged = {}

    -- sets.engaged["Normal"] = {
    --     ammo        = { name="Coiste Bodhar", augments={'Path: A',}},
    --     head        = "Hjarrandi Helm",
    --     body        = gear.GletiBody,
    --     hands       = gear.EmpyreanHands,
    --     legs        = gear.GletiLegs,
    --     feet        = "Flam. Gambieras +2",
    --     neck        = "Vim Torque +1",
    --     waist       = { name="Sailfi Belt +1", augments={'Path: A',}},
    --     left_ear    = "Sherida Earring",
    --     right_ear   = "Sroda Earring",
    --     left_ring   = "Niqmaddu Ring",
    --     right_ring  = "Dreki Ring",
    --     back        = gear.AmbuscadeCapeTP,
    -- }

    --  A grip change resets TP.  Lib_DRG also applies these grips to the idle sets
    --  HighBuff weapon skill mode uses this grip in every TP mode, except with Naegling
    sets.HighBuffGrip = {
        sub         = "Telopanos Grip",         --  PDL +9%, better when attack is capped
    }

    sets.engaged[ENGAGED_GLASSCANNON] = {
        order       = 1,
        sub         = "Utu Grip",               --  Attack +30, WS DEX +10%
        ammo        = { name="Coiste Bodhar", augments={'Path: A',}},
        head        = "Flam. Zucchetto +2",
        body        = gear.EmpyreanBody,
        hands       = gear.GletiHands,
        legs        = gear.RelicLegs,
        feet        = "Flam. Gambieras +2",
        neck        = { name="Vim Torque +1", augments={'Path: A',}},
        waist       = { name="Sailfi Belt +1", augments={'Path: A',}},
        left_ear    = "Sherida Earring",
        right_ear   = "Sroda Earring",
        left_ring   = "Niqmaddu Ring",
        right_ring  = "Dreki Ring",
        back        = gear.AmbuscadeCapeTP,
    }

    sets.engaged[ENGAGED_TURTLE] = {
        order       = 2,
        sub         = "Telopanos Grip",         --  DT -4%
        ammo        = { name="Coiste Bodhar", augments={'Path: A',}},
        head        = gear.NyameHead,
        body        = gear.NyameBody,
        hands       = gear.EmpyreanHands,
        legs        = gear.NyameLegs,
        feet        = gear.NyameFeet,
        neck        = gear.RelicNeck,
        waist       = { name="Sailfi Belt +1", augments={'Path: A',}},
        left_ear    = "Sherida Earring",
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Niqmaddu Ring",
        right_ring  = "Dreki Ring",
        back        = gear.AmbuscadeCapeTP,
    }

    sets.engaged[ENGAGED_FENCER] = {
        order       = 3,
        ammo        = { name="Coiste Bodhar", augments={'Path: A',}},
        head        = "Flam. Zucchetto +2",
        body        = gear.GletiBody,
        hands       = gear.EmpyreanHands,
        legs        = gear.GletiLegs,
        feet        = "Flam. Gambieras +2",
        neck        = { name="Vim Torque +1", augments={'Path: A',}},
        waist       = { name="Sailfi Belt +1", augments={'Path: A',}},
        left_ear    = "Sherida Earring",
        right_ear   = "Sroda Earring",
        left_ring   = "Niqmaddu Ring",
        right_ring  = "Dreki Ring",
        back        = gear.AmbuscadeCapeTP,
    }

    --  Reduce TP fed to the mob.  Caps: Subtle Blow 50, Subtle Blow II 50, combined 75.
    --  SB: Bathy +11, Digni. +5, Chirich +1 x2 +20 = 36.  SB II: none (Niqmaddu removed).
    --  Right ear stays Sroda Earring (Telos Earring when the wyvern is not out).  Schere: DRG cannot use.
    -- sets.engaged[ENGAGED_SUBTLEBLOW] = set_combine(sets.engaged[ENGAGED_GLASSCANNON], {
    --     order       = 4,
    --     neck        = "Bathy Choker +1",                --  Was Vim Torque +1
    --     left_ear    = "Digni. Earring",                 --  Was Sherida Earring
    --     left_ring   = "Chirich Ring +1",                --  Was Niqmaddu Ring
    --     right_ring  = "Chirich Ring +1",                --  Was Dreki Ring
    -- })

    --  DT -51% (cap -50), gear haste 25%, Store TP +46.  Does not need Shell to reach the cap.
    --  Alabaster stays in the left ear: Lib_DRG puts Telos Earring in the right ear when the wyvern is not out.
    -- sets.engaged[ENGAGED_FULLDT] = {
    --     order       = 5,
    --     ammo        = { name="Coiste Bodhar", augments={'Path: A',}},
    --     head        = "Hjarrandi Helm",                                     --  DT -10
    --     body        = "Hjarrandi Breast.",                                  --  DT -12
    --     hands       = gear.EmpyreanHands,                                   --  DT -11
    --     legs        = gear.NyameLegs,                                       --  DT -8
    --     feet        = "Flam. Gambieras +2",
    --     neck        = { name="Vim Torque +1", augments={'Path: A',}},
    --     waist       = { name="Sailfi Belt +1", augments={'Path: A',}},
    --     left_ear    = { name="Alabaster Earring", augments={'Path: A',}},   --  DT -5
    --     right_ear   = "Sherida Earring",
    --     left_ring   = "Niqmaddu Ring",
    --     right_ring  = "Dreki Ring",
    --     back        = gear.AmbuscadeCapeTP,                                 --  DT -5
    -- }

    --  Resist Focus modes (Ctrl + F8).  Lib_DRG puts the set for the current mode on top of the engaged set.
    --  General (default) has no set, so the engaged set does not change.
    sets.ResistFocus = {}

    --  Stun resist: Arete +20.  Ailment resist: Staunch +11, Gurebu +20, Alabaster.
    --  Magic Evasion: DT cape +30.
    sets.ResistFocus['Stun'] = {
        ammo        = "Staunch Tathlum +1",             --  Was Coiste Bodhar
        left_ear    = "Arete del Luna +1",              --  Was Sherida Earring
        right_ear   = "Alabaster Earring",              --  DT -5%, status ailment resist.  Was Sroda / Peltast's Earring
        left_ring   = "Gurebu's Ring",                  --  Was Niqmaddu Ring
        right_ring  = "Niqmaddu Ring",                  --  Was Dreki Ring
        back        = gear.AmbuscadeCapeDT,             --  Was TP cape
    }

    --  Resist Charm +24.  Ailment resist: Staunch +11.
    sets.ResistFocus['Charm'] = {
        ammo        = "Staunch Tathlum +1",             --  Ailment resist +11, DT -3%
        neck        = "Unmoving Collar +1",             --  Resist Charm +9, Enmity +10
        back        = "Solemnity Cape",                 --  Resist Charm +15, DT -4%
    }

    sets.TelosEarring = {
        right_ear   = 'Telos Earring',
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Precast Sets
    --  ----------------------------------------------------------------------------------------------------
    sets.precast = {}

    --  ----------------------------------------------------------------------------------------------------
    --   Precast Sets: Weapon Skill (WS)
    --  ----------------------------------------------------------------------------------------------------
    sets.precast.WS = {}
    sets.precast.WS[WS_NORMAL] = {
        ammo        = "Knobkierrie",
        head        = gear.EmpyreanHead,
        body        = gear.NyameBody,
        hands       = gear.RelicHands,
        legs        = gear.NyameLegs,
        feet        = gear.NyameFeet,
        neck        = gear.RelicNeck,
        waist       = { name="Sailfi Belt +1", augments={'Path: A',}},
        left_ear    = gear.Moonshade,
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Regal Ring",
        right_ring  = "Niqmaddu Ring",
        back        = gear.AmbuscadeCapeWSSTR,
    }
    sets.precast.WS[WS_HIGHBUFF] = set_combine(sets.precast.WS[WS_NORMAL], {
        head        = gear.EmpyreanHead,
        body        = gear.EmpyreanBody,
        hands       = gear.GletiHands,
        legs        = gear.GletiLegs,
        feet        = gear.GletiFeet,
        left_Ring   = "Sroda Ring",
    })

    sets.precast.WS['Crit'] = {}
    sets.precast.WS['Crit'][WS_NORMAL] = {
        ammo        = { name="Coiste Bodhar", augments={'Path: A',}},
        head        = "Blistering Sallet +1",
        body        = "Hjarrandi Breast.",
        hands       = "Gleti's Gauntlets",
        legs        = gear.RelicLegs,
        feet        = gear.GletiFeet,
        neck        = gear.RelicNeck,
        waist       = { name="Sailfi Belt +1", augments={'Path: A',}},
        left_ear    = gear.Moonshade,
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Regal Ring",
        right_ring  = "Niqmaddu Ring",
        back        = gear.AmbuscadeCapeWSCrit,
    }
    sets.precast.WS['Crit'][WS_HIGHBUFF] = set_combine(sets.precast.WS['Crit'][WS_NORMAL], {
        ammo        = "Crepuscular Pebble",
        head        = gear.GletiHead,
        body        = gear.GletiBody,
        hands       = gear.GletiHands,
        legs        = gear.GletiLegs,
        feet        = gear.GletiFeet,
        left_ear    = "Thrud Earring",
        left_Ring   = "Sroda Ring",
    })

    sets.precast.WS['Vorpal Thrust'] = {}
    sets.precast.WS['Vorpal Thrust'][WS_NORMAL] = sets.precast.WS['Crit'][WS_NORMAL]
    sets.precast.WS['Vorpal Thrust'][WS_HIGHBUFF] = sets.precast.WS['Crit'][WS_HIGHBUFF]

    sets.precast.WS['Skewer'] = {}
    sets.precast.WS['Skewer'][WS_NORMAL] = sets.precast.WS['Crit'][WS_NORMAL]
    sets.precast.WS['Skewer'][WS_HIGHBUFF] = sets.precast.WS['Crit'][WS_HIGHBUFF]

    sets.precast.WS['Drakesbane'] = {}
    sets.precast.WS['Drakesbane'][WS_NORMAL] = sets.precast.WS['Crit'][WS_NORMAL]
    sets.precast.WS['Drakesbane'][WS_HIGHBUFF] = sets.precast.WS['Crit'][WS_HIGHBUFF]

    sets.precast.WS['Camlann\'s Torment'] = {}
    sets.precast.WS['Camlann\'s Torment'][WS_NORMAL] = {
        ammo        = "Knobkierrie",
        head        = gear.EmpyreanHead,
        body        = gear.NyameBody,
        hands       = gear.NyameHands,
        legs        = gear.NyameLegs,
        feet        = gear.NyameFeet,
        neck        = gear.RelicNeck,
        waist       = "Fotia Belt",
        left_ear    = gear.Moonshade,
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Regal Ring",
        right_ring  = "Niqmaddu Ring",
        back        = gear.AmbuscadeCapeWSSTR,
    }
    sets.precast.WS['Camlann\'s Torment'][WS_HIGHBUFF] = set_combine(sets.precast.WS['Camlann\'s Torment'][WS_NORMAL], {
        body        = gear.GletiBody,
        legs        = gear.GletiLegs,
        left_ear    = "Thrud Earring",
        left_Ring   = "Sroda Ring",
    })

    sets.precast.WS['Stardiver'] = {}
    sets.precast.WS['Stardiver'][WS_NORMAL] = {
        ammo        = { name="Coiste Bodhar", augments={'Path: A',}},
        head        = gear.EmpyreanHead,
        body        = gear.NyameBody,
        hands       = gear.EmpyreanHands,
        legs        = gear.NyameLegs,
        feet        = gear.NyameFeet,
        neck        = "Shadow Gorget",
        -- neck        = "Fotia Gorget",
        waist       = "Fotia Belt",
        left_ear    = gear.Moonshade,
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Regal Ring",
        right_ring  = "Niqmaddu Ring",
        back        = gear.AmbuscadeCapeWSStar,
    }
    sets.precast.WS['Stardiver'][WS_HIGHBUFF] = set_combine(sets.precast.WS['Stardiver'][WS_NORMAL], {
        body        = gear.GletiBody,
        hands       = gear.GletiHands,
        legs        = gear.GletiLegs,
        feet        = gear.GletiFeet,
        left_ring   = "Sroda Ring",
    })

    sets.precast.WS['Geirskogul'] = {}
    sets.precast.WS['Geirskogul'][WS_NORMAL] = {
        ammo        = "Knobkierrie",
        head        = gear.EmpyreanHead,
        body        = gear.NyameBody,
        hands       = gear.NyameHands,
        legs        = gear.NyameLegs,
        feet        = gear.NyameFeet,
        neck        = "Light Gorget",    --  Fotia Gorget
        waist       = { name="Sailfi Belt +1", augments={'Path: A',}},
        left_ear    = "Thrud Earring",
        right_ear   = "Sherida Earring",
        left_ring   = "Regal Ring",
        right_ring  = "Niqmaddu Ring",
        back        = gear.AmbuscadeCapeWSGeir,
    }
    sets.precast.WS['Geirskogul'][WS_HIGHBUFF] = set_combine(sets.precast.WS['Geirskogul'][WS_NORMAL], {
        body        = gear.GletiBody,
        neck        = gear.RelicNeck,
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Epaminondas's Ring",
    })

    sets.precast.WS['Diarmuid'] = {}
    sets.precast.WS['Diarmuid'][WS_NORMAL] = {
        ammo        = "Knobkierrie",
        head        = gear.EmpyreanHead,
        body        = gear.NyameBody,
        hands       = gear.NyameHands,
        legs        = gear.NyameLegs,
        feet        = gear.NyameFeet,
        neck        = gear.RelicNeck,
        waist       = { name="Sailfi Belt +1", augments={'Path: A',}},
        left_ear    = gear.Moonshade,
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Regal Ring",
        right_ring  = "Epaminondas's Ring",
        back        = gear.AmbuscadeCapeWSSTR,
    }
    sets.precast.WS['Diarmuid'][WS_HIGHBUFF] = set_combine(sets.precast.WS['Diarmuid'][WS_NORMAL], {
        left_Ring   = "Sroda Ring",
    })

    sets.precast.WS['Leg Sweep'] = {
        ammo        = "Pemphredo Tathlum",
        head        = gear.EmpyreanHead,
        body        = gear.EmpyreanBody,
        hands       = gear.EmpyreanHands,
        legs        = gear.EmpyreanLegs,
        feet        = gear.EmpyreanFeet,
        neck        = "Null Loop",
        waist       = "Null Belt",
        left_ear    = gear.Moonshade,
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Stikini Ring +1",
        right_ring  = "Flamma Ring",
        back        = "Null Shawl",
    }
    sets.precast.WS['Leg Sweep'][WS_NORMAL] = sets.precast.WS['Leg Sweep']
    sets.precast.WS['Leg Sweep'][WS_HIGHBUFF] = sets.precast.WS['Leg Sweep']

    sets.precast.WS['Savage Blade'] = {}
    sets.precast.WS['Savage Blade'][WS_NORMAL] = {
        ammo        = "Knobkierrie",
        head        = gear.EmpyreanHead,
        body        = gear.EmpyreanBody,
        hands       = gear.NyameHands,
        legs        = gear.NyameLegs,
        feet        = gear.NyameFeet,
        neck        = gear.RelicNeck,
        waist       = { name="Sailfi Belt +1", augments={'Path: A',}},
        left_ear    = gear.Moonshade,
        right_ear   = "Thrud Earring",
        left_ring   = "Regal Ring",
        right_ring  = "Epaminondas's Ring",
        back        = gear.AmbuscadeCapeWSSTR,
    }
    sets.precast.WS['Savage Blade'][WS_HIGHBUFF] = set_combine(sets.precast.WS['Savage Blade'][WS_NORMAL], {
        body        = gear.EmpyreanBody,
        left_Ring   = "Sroda Ring",
    })

    sets.WyvernBreathEfficiency = {
        head = gear.ArtefactHead,
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Precast Sets: Job Ability (JA)
    --  ----------------------------------------------------------------------------------------------------
    sets.precast.JA = {}

    sets.precast.JA['Ancient Circle'] = { legs = gear.ArtefactLegs, }
    sets.precast.JA['Call Wyvern']    = { body = gear.RelicBody, }
    sets.precast.JA['Deep Breathing'] = { head = gear.RelicHead, }
    sets.precast.JA['Spirit Surge']   = { body = gear.RelicBody, }
    sets.precast.JA['Spirit Link'] = {
        head        = gear.ArtefactHead,
        hands       = gear.EmpyreanHands,
        -- right_ear   = "Pratick Earring",
    }
    sets.precast.JA['Angon'] = {
        ammo        = "Angon",
        hands       = gear.RelicHands,
        left_ear    = "Dragoon's Earring",
    }

    sets.precast.JA['Jump'] = {
        ammo={ name="Coiste Bodhar", augments={'Path: A',}},
        head        = "Sulevia's Mask +2",
        body        = gear.RelicBody,
        hands       = gear.ArtefactHands,
        legs        = gear.RelicLegs,
        feet        = gear.ArtefactFeet,
        neck        = "Shulmanu Collar",
        waist       = "Ioskeha Belt +1",
        left_ear    = "Sherida Earring",
        right_ear   = "Digni. Earring",
        left_ring   = "Flamma Ring",
        right_ring  = "Regal Ring",
        back        = gear.AmbuscadeCapeJump,
    }
    sets.precast.JA['High Jump'] = set_combine(sets.precast.JA['Jump'], {
        legs        = gear.RelicLegs,
    })
    sets.precast.JA['Spirit Jump'] = set_combine(sets.precast.JA['Jump'], {
        legs        = gear.EmpyreanLegs,
        feet        = gear.EmpyreanFeet,
    })
    sets.precast.JA['Soul Jump'] = set_combine(sets.precast.JA['Jump'], {
        legs        = gear.EmpyreanLegs,
    })

    sets.precast.FC = {
        ammo={ name="Coiste Bodhar", augments={'Path: A',}},
        head        = "Hjarrandi Helm",
        body        = "Sulevia's Plate. +2",
        hands       = { name     = "Leyline Gloves",
                        augments = {'Accuracy+15','Mag. Acc.+15','"Mag.Atk.Bns."+15','"Fast Cast"+3',}},
        legs        = "Sulev. Cuisses +2",
        feet        = "Sulev. Leggings +2",
        neck        = "Baetyl Pendant",
        waist       = "Plat. Mog. Belt",
        left_ear    = "Loquac. Earring",
        right_ear   = "Etiolation Earring",
        left_ring   = "Evanescence Ring",
        right_ring  = "Murky Ring",
        back        = gear.AmbuscadeCapeFC,
    }

    sets.precast.FC['Trust'] = {
        head        = gear.ArtefactHead,
        body        = gear.ArtefactBody,
        hands       = gear.ArtefactHands,
        legs        = gear.ArtefactLegs,
        feet        = gear.ArtefactFeet,
    }

    sets.precast.Waltz = {}


    --  ----------------------------------------------------------------------------------------------------
    --   Midcast Sets
    --  ----------------------------------------------------------------------------------------------------
    sets.midcast = {}


    --  ----------------------------------------------------------------------------------------------------
    --   Misc Sets
    --  ----------------------------------------------------------------------------------------------------

    sets.Pet = {}
    sets.Pet.WyvernHP = {
        ammo        = "Voluspa Tathlum",
        head        = gear.RelicHead,
        body        = "Wyvern Mail",
        hands       = "Despair Fin. Gaunt.",
        legs        = gear.ArtefactLegs,
        feet        = gear.RelicFeet,
        neck        = gear.RelicNeck,
        waist       = "Glassblower's Belt",
        left_ear    = "Dragoon's Earring",
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Murky Ring",
        right_ring  = "Dreki Ring",
        back        = { name     = "Updraft Mantle",
                        augments = {'STR+4','Pet: Breath+10','Pet: Damage taken -2%','Weapon skill damage +2%',}},
    }

    sets.Pet.HealingBreathTrigger = { head=gear.ArtefactHead, }

    sets.Pet["Restoring Breath"] = set_combine(sets.Pet.WyvernHP, {})
    sets.Pet["Steady Wing"] = set_combine(sets.Pet.WyvernHP, {})

    sets.midcast.ElementalBreath = {
        ammo        = "Voluspa Tathlum",
        head        = gear.ArtefactHead,
        body        = gear.GletiBody,
        hands       = gear.ArtefactHands,
        legs        = gear.GletiLegs,
        feet        = gear.GletiFeet,
        neck        = "Lancer's Torque",
        waist       = "Glassblower's Belt",
        left_ear    = "Infused Earring",
        right_ear   = "Dragoon's Earring",
        left_ring   = "Murky Ring",
        right_ring  = "Dreki Ring",
        back        = gear.AmbuscadeCapeDT,
    }

    repopulate_gear_sets()
    reset_ui()
end

function repopulate_gear_sets()
    set_modes_idle(sets.idle)
    set_modes_engaged(sets.engaged)

    set_state_default_value('IdleMode', IDLE_TP)
    set_state_default_value('OffenseMode', ENGAGED_GLASSCANNON)
end
