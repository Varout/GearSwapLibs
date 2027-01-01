--[[
Varrout: Scholar

Merits
- Group 1
    - Helix Magic Acc./Atk. 5/5
    - Max Sublimation       5/5
- Group 2
    - Focalisation          5/5
    - Enlightenment         5/5

Job Points:     2100/2100
Master Level:   50
]]
include('Mote-Globals.lua')
include('Lib_SCH.lua')

characterPocketMode = false

function init_gear_sets()
    --  ----------------------------------------------------------------------------------------------------
    --   Job Specific Armour
    --  ----------------------------------------------------------------------------------------------------
    gear.ArtefactHead  = "Academic's Mortarboard +3"
    gear.ArtefactBody  = "Academic's Gown +2"
    gear.ArtefactHands = "Academic's Bracers +2"
    gear.ArtefactLegs  = "Academic's Pants +3"
    gear.ArtefactFeet  = "Academic's Loafers +2"

    gear.RelicHead  = "Pedagogy Mortarboard +3"
    gear.RelicBody  = "Pedagogy Gown +3"
    gear.RelicHands = "Pedagogy Bracers +3"
    gear.RelicLegs  = "Pedagogy Pants +3"
    gear.RelicFeet  = "Pedagogy Loafers +3"

    gear.EmpyreanHead  = "Arbatel Bonnet +3"
    gear.EmpyreanBody  = "Arbatel Gown +3"
    gear.EmpyreanHands = "Arbatel Bracers +3"
    gear.EmpyreanLegs  = "Arbatel Pants +3"
    gear.EmpyreanFeet  = "Arbatel Loafers +3"

    gear.EmpyreanEarring = "Arbatel Earring +2"
    gear.DynamisNeck     = { name     = "Argute Stole",
                             augments = {'Path: A',}}

    --  REMA Weapons
    -- gear.WeaponMythic   = ""
    -- gear.WeaponEmpyrean = ""
    -- gear.WeaponAeonic   = ""
    gear.WeaponPrime    = "Opashoro"    --  Stage 2

    gear.MPacasStaff    = { name     = "Mpaca's Staff",
                            augments = {'Path: A',}}

    gear.Gada           = { name     = "Gada",
                            augments = {'Enh. Mag. eff. dur. +6','VIT+4','Mag. Acc.+17',}}

    --  Ambuscade Capes
    gear.AmbuscadeCapeIdle = { name     = "Lugh's Cape",
                               augments = {'HP+60','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','"Fast Cast"+10','Occ. inc. resist. to stat. ailments+10',}}
    gear.AmbuscadeCapeMAB  = { name     = "Lugh's Cape",
                               augments = {'INT+20','Mag. Acc+20 /Mag. Dmg.+20','"Mag.Atk.Bns."+10',}}

    gear.BookwormCape = "Bookworm's Cape"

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

    gear.ChironicHeadRefresh  = { name     = "Chironic Hat",
                                  augments = {'Pet: Phys. dmg. taken -1%','"Dbl.Atk."+3','"Refresh"+2','Accuracy+11 Attack+11','Mag. Acc.+5 "Mag.Atk.Bns."+5',}}
    gear.ChironicHandsRefresh = { name     = "Chironic Gloves",
                                  augments = {'Pet: MND+10','Attack+5','"Refresh"+2','Mag. Acc.+5 "Mag.Atk.Bns."+5',}}
    gear.ChironicLegsRefresh  = { name     = "Chironic Hose",
                                  augments = {'Accuracy+7','CHR+5','"Refresh"+2','Mag. Acc.+1 "Mag.Atk.Bns."+1',}}
    gear.ChironicFeetRefresh  = { name     = "Chironic Slippers",
                                  augments = {'Pet: DEX+15','VIT+8','"Refresh"+2','Accuracy+12 Attack+12',}}

    --  ----------------------------------------------------------------------------------------------------
    --   Idle Sets
    --  ----------------------------------------------------------------------------------------------------
    sets.idle = {}

    sets.idle['Refresh'] = {
        main        = gear.MPacasStaff,
        sub         = "Enki Strap",
        ammo        = "Homiliary",
        head        = gear.ChironicHeadRefresh,
        body        = gear.EmpyreanBody,
        hands       = gear.ChironicHandsRefresh,
        legs        = gear.ChironicLegsRefresh,
        feet        = gear.ChironicFeetRefresh,
        neck        = "Warder's Charm +1",
        waist       = "Null Belt",
        left_ear    = "Hearty Earring",
        right_ear   = "Etiolation Earring",
        left_ring   = "Gurebu's Ring",
        right_ring  = "Stikini Ring +1",
        back        = gear.AmbuscadeCapeIdle,
    }

    sets.idle['MagicEvasion'] = {
        main=gear.MPacasStaff,
        sub="Enki Strap",
        ammo="Staunch Tathlum +1",
        head=gear.EmpyreanHead,
        body=gear.EmpyreanBody,
        hands={ name="Nyame Gauntlets", augments={'Path: B',}},
        legs=gear.EmpyreanLegs,
        feet={ name="Nyame Sollerets", augments={'Path: B',}},
        neck="Warder's Charm +1",
        waist="Null Belt",
        left_ear="Hearty Earring",
        right_ear="Etiolation Earring",
        left_ring="Gurebu's Ring",
        right_ring="Shadow Ring",
        back=gear.AmbuscadeCapeIdle,
    }

    sets.latentRefresh50 = {
        waist       = "Fucho-no-Obi",           --  Latent: Refresh +1 when MP < 50%
    }

    sets.latentRefresh75 = {
        -- sub         = "Oneiros Grip",           --  Latent: Refresh +1 when MP <= 75%
    }

    sets.movement = {
        feet        = "Herald's Gaiters",       --  +12% Movement Speed
    }

    sets.sublimation = {
        head        = gear.ArtefactHead,      --  Sublimation +4
        body        = gear.RelicBody,
        waist       = "Embla Sash",
        right_ear   = "Savant's Earring",
        right_ring  = "Murky Ring",
    }

    --  Replaces sets.sublimation when the idle mode has the same name
    sets.sublimation['MagicEvasion'] = set_combine(sets.sublimation, {
        head        = gear.EmpyreanHead,      --  DT -10%
    })

    sets.ToAU = {
        right_ring  = "Balrahn's Ring"
    }

    sets.town = {
        main        = "Daybreak",
        sub         = "Culminus",
        head        = gear.ArtefactHead,
        body        = gear.ArtefactBody,
        hands       = gear.ArtefactHands,
        legs        = gear.ArtefactLegs,
        feet        = gear.ArtefactFeet,
        neck        = "Incanter's Torque",
        left_ear    = "Hearty Earring",
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Gurebu-Ogurebu's Ring",
        right_ring  = "Janniston Ring +1",
        back        = "Aurist's Cape +1",
        waist       = "Hachirin-no-Obi",
    }

    sets.slept = {
        main = gear.WeaponPrime,
        sub = "Enki Strap",
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Precast Sets
    --  ----------------------------------------------------------------------------------------------------
    sets.precast = {}
    sets.precast.JA = {}
    --  FC +41% (40% cap), Grimoire spellcast time -23%, Spell interruption -25%
    sets.precast.FC = {
        main        = gear.MPacasStaff,
        sub         = "Clerisy Strap",
        ammo        = "Incantor Stone",
        head        = gear.RelicHead,
        body        = "Zendik Robe",
        hands       = gear.ArtefactHands,
        legs        = { name = "Kaykaus Tights", augments = {'MP+60','Spell interruption rate down +10%','"Cure" spellcasting time -5%',}},
        feet        = gear.ArtefactFeet,
        neck        = "Baetyl Pendant",
        waist       = { name = "Shinjutsu-no-Obi +1", augments = {'Path: A',}},
        left_ear    = "Lugalbanda Earring",
        right_ear   = "Etiolation Earring",
        left_ring   = "Evanescence Ring",
        right_ring  = "Freke Ring",
        back        = "Fi Follet Cape +1",
    }

    --  Mote only reads spell precast sets from inside sets.precast.FC
    sets.precast.FC["Cure"] = set_combine(sets.precast.FC, {
        main        = "Vadose Rod",
        sub         = "Sors Shield",
        head        = { name     = "Vanya Hood",
                        augments = {'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        body        = "Heka's Kalasiris",
        legs        = "Doyen Pants",
        feet        = { name     = "Vanya Clogs",
                        augments = {'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        right_ear   = "Mendi. Earring",
        back        = "Pahtli Cape",
    })

    sets.precast.FC["Curaga"] = sets.precast.FC["Cure"]

    sets.precast.FC["Enhancing Magic"] = set_combine(sets.precast.FC, {
        waist       = "Siegel Sash",
    })

    sets.precast.FC["Stoneskin"] = set_combine(sets.precast.FC["Enhancing Magic"], {
        head        = "Umuthi Hat",
        hands       = "Carapacho Cuffs",
        legs        = "Doyen Pants",
    })

    sets.precast["Trust"] = {
        main        = gear.MPacasStaff,
        sub         = "Clerisy Strap",
        head        = gear.ArtefactHead,
        body        = gear.ArtefactBody,
        hands       = gear.ArtefactHands,
        legs        = gear.ArtefactLegs,
        feet        = gear.ArtefactFeet,
    }

    --  ----------------------------------------------------------------------------------------------------
    --   Midcast Sets
    --  ----------------------------------------------------------------------------------------------------
    sets.midcast = {}

    --  Day/weather match for nukes and Kaustra.  Lugh's Cape beats Twilight Cape here
    sets.midcast.Potency = {
        waist       = "Hachirin-no-Obi",
    }

    sets.midcast["Enhancing Magic"] = {
        main        = gear.Gada,
        sub         = "Ammurapi Shield",
        ammo        = "Savant's Treatise",
        head        = "Befouled Crown",
        body        = gear.RelicBody,
        hands       = gear.TelchineHands,
        legs        = gear.ArtefactLegs,
        feet        = { name     = "Kaykaus Boots",
                        augments = {'Mag. Acc.+15','"Cure" potency +5%','"Fast Cast"+3',}},
        neck        = "Incanter's Torque",
        waist       = "Embla Sash",
        left_ear    = "Mimir Earring",
        right_ear   = "Andoaa Earring",
        left_ring   = "Stikini Ring",
        right_ring  = "Stikini Ring +1",
        back        = "Fi Follet Cape +1",
    }

    sets.midcast["Duration"] = set_combine(sets.midcast["Enhancing Magic"], {
        main        = gear.Gada,            --  +6% Duration
        sub         = "Ammurapi Shield",    --  +10% Duration
        head        = gear.TelchineHead,    --  +10% Duration
        body        = gear.RelicBody,       --  +12% Duration
        hands       = gear.TelchineHands,   --  +10% Duration
        legs        = gear.TelchineLegs,    --  +10% Duration
        feet        = gear.TelchineFeet,    --  +10% Duration
    })


    --  Potency comes from Enhancing Magic Skill, so these do not use the Duration set
    sets.midcast["Phalanx"] = sets.midcast["Enhancing Magic"]
    sets.midcast["Enspell"] = sets.midcast["Enhancing Magic"]

    sets.midcast["BarElement"] = set_combine(sets.midcast["Enhancing Magic"], {
        head=gear.TelchineHead,
        body=gear.RelicBody,
        hands=gear.TelchineHands,
        legs="Shedir Seraweels",
        feet=gear.TelchineFeet,
        neck="Incanter's Torque",
        waist="Embla Sash",
        left_ear="Mimir Earring",
        right_ear="Etiolation Earring",
        left_ring   = "Gurebu-Ogurebu's Ring",
        right_ring="Stikini Ring +1",
        back="Fi Follet Cape +1",
    })

    sets.midcast['BarAilment'] = sets.midcast['BarElement']

    sets.midcast["Stoneskin"] = set_combine(sets.midcast["Enhancing Magic"], {
        legs        = "Haven Hose",
        neck        = "Nodens Gorget",
        waist       = "Siegel Sash",
        left_ear    = "Earthcry Earring",
    })

    sets.midcast["Regen"] = set_combine(sets.midcast["Duration"], {
        main        = { name     = "Coeus",
                        augments = {'Mag. Acc.+50','"Mag.Atk.Bns."+10','"Fast Cast"+5',}},
        sub         = "Enki Strap",
        head        = gear.EmpyreanHead,
        body        = gear.TelchineBody,    --  +10% Duration, Regen duration +12
        back        = gear.AmbuscadeCapeIdle

    })

    sets.midcast["Refresh"] = set_combine(sets.midcast["Duration"], {
        head        = { name     = "Amalric Coif +1",
                        augments = {'INT+12','Mag. Acc.+25','Enmity-6',}},
    })

    sets.RefreshSelfDuration = {}

    sets.midcast["Aquaveil"] = set_combine(sets.midcast["Duration"], {
        main        = "Vadose Rod",
        sub         = "Culminus",
        head        = { name     = "Amalric Coif +1",
                        augments = {'INT+12','Mag. Acc.+25','Enmity-6',}},
        legs        = "Shedir Seraweels",
        waist       = "Emphatikos Rope",
    })

    sets.midcast["Protect"] = set_combine(sets.midcast["Duration"], {
        right_ring   = "Sheltered Ring",                 -- Enhances Protect & Shell
    })
    sets.midcast["Protectra"] = sets.midcast["Protect"]
    sets.midcast["Shell"] = sets.midcast["Protect"]
    sets.midcast["Shellra"] = sets.midcast["Protect"]

    sets.midcast["Healing Magic"] = {
        main        = { name     = "Coeus",
                        augments = {'Mag. Acc.+50','"Mag.Atk.Bns."+10','"Fast Cast"+5',}},
        sub         = "Clerisy Strap",
        ammo        = "Incantor Stone",
        head        = { name     = "Vanya Hood",
                        augments = {'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        body        = gear.RelicBody,
        hands       = gear.RelicHands,
        legs        = gear.ArtefactLegs,
        feet        = { name     = "Vanya Clogs",
                        augments = {'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        neck        = "Incanter's Torque",
        waist       = "Bishop's Sash",
        left_ear    = "Beatific Earring",
        right_ear   = "Meili Earring",
        left_ring   = "Sirona's Ring",
        right_ring  = "Haoma's Ring",
        back        = "Altruistic Cape",
    }

    sets.midcast["StatusRemoval"] = sets.midcast["Healing Magic"]

    sets.midcast["Cursna"] = set_combine(sets.midcast["StatusRemoval"], {
        feet        = "Gende. Galosh. +1",
        neck        = "Debilis Medallion",
        left_ring   = "Haoma's Ring",
        right_ring  = "Menelaus's Ring",
        back        = "Oretan. Cape +1",
    })

    sets.midcast.Cure = {
        main        = "Raetic Rod +1",
        sub         = "Ammurapi Shield",
        ammo        = "Quartz Tathlum +1",
        head        = { name     = "Vanya Hood",
                        augments = {'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        body        = { name     = "Kaykaus Bliaut",
                        augments = {'MP+60','"Cure" potency +5%','"Conserve MP"+6',}},
        hands       = gear.RelicHands,
        legs        = gear.ArtefactLegs,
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

    --  Light day/weather match
    sets.midcast.CurePotency = set_combine(sets.midcast.Cure, {
        waist       = "Hachirin-no-Obi",
        back        = "Twilight Cape",
    })

    sets.midcast.Rapture = {
        main        = "Raetic Rod +1",
        sub         = "Ammurapi Shield",
        ammo        = "Quartz Tathlum +1",
        head        = gear.EmpyreanHead,
        body        = { name     = "Kaykaus Bliaut",
                        augments = {'MP+60','"Cure" potency +5%','"Conserve MP"+6',}},
        hands       = gear.RelicHands,
        legs        = gear.ArtefactLegs,
        feet        = { name     = "Vanya Clogs",
                        augments = {'Healing magic skill +20','"Cure" spellcasting time -7%','Magic dmg. taken -3',}},
        neck        = "Incanter's Torque",
        waist       = "Bishop's Sash",
        left_ear    = "Mendi. Earring",
        right_ear   = "Meili Earring",
        left_ring   = "Jann. Ring +1",
        right_ring  = "Sirona's Ring",
        back        = "Altruistic Cape",
    }

    sets.midcast["Enfeebling Magic"] = {
        main        = { name     = "Coeus",
                        augments = {'Mag. Acc.+50','"Mag.Atk.Bns."+10','"Fast Cast"+5',}},
        sub         = "Enki Strap",
        ammo        = "Quartz Tathlum +1",
        head        = "Jhakri Coronal +2",
        body        = "Jhakri Robe +2",
        hands       = "Jhakri Cuffs +2",
        legs        = gear.EmpyreanLegs,
        feet        = "Jhakri Pigaches +2",
        neck        = "Erra Pendant",
        waist       = "Obstinate Sash",
        left_ear    = "Vor Earring",
        right_ear   = "Malignance Earring",
        left_ring   = "Stikini Ring +1",
        right_ring  = "Kishar Ring",
        back        = "Aurist's Cape +1",
    }

    sets.midcast["Elemental Magic"] = {
        main        = "Bunzi's Rod",
        sub         = "Ammurapi Shield",
        ammo        = "Ghastly Tathlum +1",
        head        = gear.EmpyreanHead,
        body        = gear.EmpyreanBody,
        hands       = gear.EmpyreanHands,
        legs        = gear.EmpyreanLegs,
        feet        = gear.EmpyreanFeet,
        neck        = "Baetyl Pendant",
        waist       = "Sacro Cord",
        left_ear    = "Regal Earring",
        right_ear   = gear.EmpyreanEarring,
        left_ring   = "Freke Ring",
        right_ring  = "Metamor. Ring +1",
        back        = gear.AmbuscadeCapeMAB,
    }

    sets.midcast["Helix"] = set_combine(sets.midcast["Elemental Magic"], {
        sub         = "Culminus",
        neck        = gear.DynamisNeck,
        right_ring  = "Mallquis Ring",
        back        = gear.BookwormCape,
    })

    sets.MagicBurst = {
        head        = gear.RelicHead,
        body        = gear.EmpyreanBody,
        hands       = gear.EmpyreanHands,
        feet        = gear.EmpyreanFeet,
        neck        = "Mizu. Kubikazari",
    }

    sets.midcast["Dark Magic"] = set_combine(sets.midcast["Elemental Magic"], {
        neck        = "Erra Pendant",
        left_ring   = "Evanescence Ring",
    })

    --  INT and MAB raise the damage, Dark Magic Skill only raises the duration
    sets.midcast["Kaustra"] = {
        main        = "Bunzi's Rod",
        sub         = "Ammurapi Shield",
        ammo        = "Ghastly Tathlum +1",
        head        = gear.RelicHead,
        body        = gear.EmpyreanBody,
        hands       = gear.EmpyreanHands,
        legs        = gear.RelicLegs,
        feet        = gear.EmpyreanFeet,
        neck        = gear.DynamisNeck,
        waist       = "Acuity Belt +1",
        left_ear    = "Regal Earring",
        right_ear   = "Malignance Earring",
        left_ring   = "Freke Ring",
        right_ring  = "Metamor. Ring +1",
        back        = gear.AmbuscadeCapeMAB,
    }

    --  Drain/Aspir potency +71%.  Erra Pendant (+5%) and Evanescence Ring (+10%) come from Dark Magic
    --  Dark Magic Skill raises potency too, INT and MAB do not
    sets.midcast["Drain"] = set_combine(sets.midcast["Dark Magic"], {
        ammo        = "Pemphredo Tathlum",      --  M.Acc +8
        head        = "Appetence Crown",        --  Potency +10%, Skill +10
        legs        = gear.RelicLegs,           --  Potency +15%, Skill +19
        feet        = "Agwu's Pigaches",        --  Potency +20%
        waist       = "Fucho-no-Obi",           --  Potency +8%
        left_ear    = "Hirudinea Earring",      --  Potency +3%
        right_ring  = "Stikini Ring +1",        --  Skill +8, M.Acc +11
    })

    sets.midcast["Aspir"] = sets.midcast["Drain"]

    sets.midcast["Trust"] = sets.precast["Trust"]


    --  ----------------------------------------------------------------------------------------------------
    --   Misc Sets
    --  ----------------------------------------------------------------------------------------------------
    sets.RaptureEbullience        = { head  = gear.EmpyreanHead }
    sets.PerpetuanceImmanence     = { hands = gear.EmpyreanHands }
    sets.PenuryParsimony          = { legs  = gear.EmpyreanLegs }
    sets.Klimaform                = { feet  = gear.EmpyreanFeet }
    sets.AltruismFocalization     = { head  = gear.RelicHead }
    sets.precast.JA["Enlightenment"] = { body  = gear.RelicBody }
    sets.TranquilityEquanimity    = { hands = gear.RelicHands }
    sets.precast.JA["Tabula Rasa"]   = { legs  = gear.RelicLegs }
    sets.Stormsurge               = { feet  = gear.RelicFeet }
    sets.CelerityAlacrity         = { feet  = gear.RelicFeet }

    repopulate_gear_sets()
    reset_ui()
end

function repopulate_gear_sets()
    set_modes_idle(sets.idle)

    set_state_default_value('IdleMode', 'MagicEvasion')
end
