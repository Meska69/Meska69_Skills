Config = Config or {}

Config.ResourceName = 'Meska69_Skills'
Config.MenuTitle = 'Igudziai'
Config.OpenCommand = 'igudziai'
Config.OpenKey = 'F7'
Config.ActivityCheckInterval = 1250
Config.SaveInterval = 120000
Config.NotifyPosition = 'top'

Config.DatabaseTable = 'meska69_skills'
Config.ActivityWindowMs = 5000
Config.ActivityWindowLimit = 20

Config.AdminGroups = {
    owner = true,
    admin = true,
    superadmin = true,
    taber = true
}

Config.Commands = {
    add = 'skillduoti',
    set = 'skillnustatyti',
    remove = 'skillatimti',
    reset = 'skillreset'
}

Config.SkillOrder = {
    'istverme',
    'plaukimas',
    'jega',
    'saudymas'
}

Config.SkillAliases = {
    istverme = 'istverme',
    istvermes = 'istverme',
    stamina = 'istverme',
    plaukimas = 'plaukimas',
    plauciai = 'plaukimas',
    swimming = 'plaukimas',
    jega = 'jega',
    strength = 'jega',
    saudymas = 'saudymas',
    shooting = 'saudymas'
}

Config.ActivityOrder = {
    'begimas_su_ginklu',
    'begimas',
    'plaukimas',
    'kumstynes',
    'saudymas'
}

Config.WeaponGroups = {
    heavy = {
        [joaat('GROUP_RIFLE')] = true,
        [joaat('GROUP_SMG')] = true,
        [joaat('GROUP_MG')] = true,
        [joaat('GROUP_SHOTGUN')] = true,
        [joaat('GROUP_SNIPER')] = true,
        [joaat('GROUP_HEAVY')] = true
    }
}

Config.Activities = {
    begimas = {
        skill = 'istverme',
        xp = 5,
        cooldown = 22000,
        cooldownKey = 'endurance',
        type = 'run'
    },
    begimas_su_ginklu = {
        skill = 'istverme',
        xp = 8,
        cooldown = 32000,
        cooldownKey = 'endurance',
        type = 'run',
        requiresHeavyWeapon = true
    },
    plaukimas = {
        skill = 'plaukimas',
        xp = 6,
        cooldown = 26000,
        type = 'swim'
    },
    kumstynes = {
        skill = 'jega',
        xp = 7,
        cooldown = 20000,
        type = 'melee'
    },
    saudymas = {
        skill = 'saudymas',
        xp = 3,
        cooldown = 2500,
        type = 'shoot'
    }
}

Config.Skills = {
    istverme = {
        label = 'Istverme',
        icon = 'person-running',
        stat = 'MP0_STAMINA',
        levels = {
            { level = 0, xpToNext = 250, name = 'Pradzia', bonus = 'Be papildomo bonuso', nativeValue = 0, runMultiplier = 1.00, staminaRestore = 0.00, sprintAssistSeconds = 0 },
            { level = 1, xpToNext = 400, name = 'Pramanksta', bonus = '+1% begimo greitis ir greitesnis stamina atsistatymas', nativeValue = 12, runMultiplier = 1.01, staminaRestore = 0.05, sprintAssistSeconds = 15 },
            { level = 2, xpToNext = 650, name = 'Begikas', bonus = '+1.5% begimo greitis ir trumpesnis nuovargis', nativeValue = 24, runMultiplier = 1.015, staminaRestore = 0.07, sprintAssistSeconds = 30 },
            { level = 3, xpToNext = 950, name = 'Atletiskas', bonus = '+2% begimo greitis ir ilgesnis sprintas', nativeValue = 38, runMultiplier = 1.02, staminaRestore = 0.09, sprintAssistSeconds = 60 },
            { level = 4, xpToNext = 1300, name = 'Maratonininkas', bonus = '+2.5% begimo greitis ir labai geras atsistatymas', nativeValue = 54, runMultiplier = 1.025, staminaRestore = 0.12, sprintAssistSeconds = 90 },
            { level = 5, xpToNext = 1800, name = 'Gelezines kojos', bonus = '+3% begimo greitis ir ilgas sprinto rezervas', nativeValue = 72, runMultiplier = 1.03, staminaRestore = 0.15, sprintAssistSeconds = 135 },
            { level = 6, xpToNext = 0, name = 'Nesustabdomas', bonus = '+4% begimo greitis, greitas atsistatymas ir iki 3 min sprintas', nativeValue = 100, runMultiplier = 1.04, staminaRestore = 0.18, sprintAssistSeconds = 180 }
        }
    },
    plaukimas = {
        label = 'Plaukimas',
        icon = 'person-swimming',
        stat = 'MP0_LUNG_CAPACITY',
        levels = {
            { level = 0, xpToNext = 220, name = 'Pradzia', bonus = 'Be papildomo bonuso', nativeValue = 0, swimMultiplier = 1.00 },
            { level = 1, xpToNext = 350, name = 'Bridikas', bonus = '+3% plaukimo greitis', nativeValue = 14, swimMultiplier = 1.03 },
            { level = 2, xpToNext = 550, name = 'Plaukikas', bonus = '+6% plaukimo greitis ir daugiau oro', nativeValue = 28, swimMultiplier = 1.06 },
            { level = 3, xpToNext = 800, name = 'Nardytojas', bonus = '+10% plaukimo greitis ir geresni plauciai', nativeValue = 44, swimMultiplier = 1.10 },
            { level = 4, xpToNext = 1100, name = 'Vandens zmogus', bonus = '+14% plaukimo greitis', nativeValue = 62, swimMultiplier = 1.14 },
            { level = 5, xpToNext = 1500, name = 'Gelmiu vilkas', bonus = '+18% plaukimo greitis', nativeValue = 80, swimMultiplier = 1.18 },
            { level = 6, xpToNext = 0, name = 'Poseidonas', bonus = '+22% plaukimo greitis ir maksimalus lung stat', nativeValue = 100, swimMultiplier = 1.22 }
        }
    },
    jega = {
        label = 'Jega',
        icon = 'dumbbell',
        stat = 'MP0_STRENGTH',
        levels = {
            { level = 0, xpToNext = 200, name = 'Pradzia', bonus = 'Be papildomo bonuso', nativeValue = 0, meleeDamageMultiplier = 1.00 },
            { level = 1, xpToNext = 320, name = 'Apsiles', bonus = '+4% melee zala', nativeValue = 12, meleeDamageMultiplier = 1.04 },
            { level = 2, xpToNext = 500, name = 'Tvirtas', bonus = '+8% melee zala', nativeValue = 24, meleeDamageMultiplier = 1.08 },
            { level = 3, xpToNext = 760, name = 'Museika', bonus = '+12% melee zala', nativeValue = 38, meleeDamageMultiplier = 1.12 },
            { level = 4, xpToNext = 1050, name = 'Galingas', bonus = '+16% melee zala', nativeValue = 54, meleeDamageMultiplier = 1.16 },
            { level = 5, xpToNext = 1450, name = 'Plieniniai kumsciai', bonus = '+20% melee zala', nativeValue = 76, meleeDamageMultiplier = 1.20 },
            { level = 6, xpToNext = 0, name = 'Herkulis', bonus = '+24% melee zala ir maksimalus strength stat', nativeValue = 100, meleeDamageMultiplier = 1.24 }
        }
    },
    saudymas = {
        label = 'Saudymas',
        icon = 'crosshair',
        stat = 'MP0_SHOOTING_ABILITY',
        levels = {
            { level = 0, xpToNext = 240, name = 'Pradzia', bonus = 'Be papildomo bonuso', nativeValue = 0, weaponDamageMultiplier = 1.00 },
            { level = 1, xpToNext = 380, name = 'Naujokas', bonus = '+1% ginklo zala ir geresnis shooting stat', nativeValue = 16, weaponDamageMultiplier = 1.01 },
            { level = 2, xpToNext = 600, name = 'Saulys', bonus = '+2% ginklo zala', nativeValue = 30, weaponDamageMultiplier = 1.02 },
            { level = 3, xpToNext = 860, name = 'Taiklus', bonus = '+3% ginklo zala', nativeValue = 46, weaponDamageMultiplier = 1.03 },
            { level = 4, xpToNext = 1150, name = 'Snaiperio akis', bonus = '+5% ginklo zala', nativeValue = 62, weaponDamageMultiplier = 1.05 },
            { level = 5, xpToNext = 1500, name = 'Veteranas', bonus = '+7% ginklo zala', nativeValue = 82, weaponDamageMultiplier = 1.07 },
            { level = 6, xpToNext = 0, name = 'Tikslumo meistras', bonus = '+9% ginklo zala ir maksimalus shooting stat', nativeValue = 100, weaponDamageMultiplier = 1.09 }
        }
    }
}
