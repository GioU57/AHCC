-- Predetermined consumable lists extracted from https://github.com/wowsims/forever
local _, ns = ...

ns.ConsumablePresets = {
    DRUID = {
        {
            name = "Druid - Balance",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13933, qty = 1 }, -- Lobster Stew
                { itemID = 12662, qty = 1 }, -- Demonic Rune
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 250343, qty = 1 }, -- Elixir of Nature Power
                { itemID = 250337, qty = 1 }, -- Elixir of the Owl
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 250937, qty = 1 }, -- Major Spellblasting Potion
                { itemID = 8423, qty = 1 }, -- Cerebral Cortex Compound
            },
        },
        {
            name = "Druid - Feral Bear",
            items = {
                { itemID = 274275, qty = 1 }, -- Flask of Natural Precision
                { itemID = 250068, qty = 1 }, -- Savory Turtle Stew
                { itemID = 9421, qty = 1 }, -- Major Healthstone
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 8411, qty = 1 }, -- Lung Juice Cocktail
                { itemID = 12451, qty = 1 }, -- Juju Power
                { itemID = 21151, qty = 1 }, -- Rumsey Rum Black Label
                { itemID = 9088, qty = 1 }, -- Gift of Arthas
                { itemID = 250329, qty = 1 }, -- Elixir of the Phalanx
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 3826, qty = 1 }, -- Troll's Blood Elixir
                { itemID = 13455, qty = 1 }, -- Greater Stoneshield Potion
                { itemID = 13442, qty = 1 }, -- Mighty Rage Potion
            },
        },
        {
            name = "Druid - Feral Cat",
            items = {
                { itemID = 274274, qty = 1 }, -- Flask of Natural Aggression
                { itemID = 250072, qty = 1 }, -- Swiftstrike Steak
                { itemID = 12662, qty = 1 }, -- Demonic Rune
                { itemID = 260817, qty = 1 }, -- EZ-Thro Dark Bomb
                { itemID = 12643, qty = 1 }, -- Dense Weightstone
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 8412, qty = 1 }, -- Ground Scorpok Assay
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 12451, qty = 1 }, -- Juju Power
                { itemID = 21151, qty = 1 }, -- Rumsey Rum Black Label
                { itemID = 12217, qty = 1 }, -- Dragonbreath Chili
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 250329, qty = 1 }, -- Elixir of the Phalanx
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 9088, qty = 1 }, -- Gift of Arthas
                { itemID = 247755, qty = 1 }, -- Elixir of Minor Force
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 6373, qty = 1 }, -- Elixir of Fire Power
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13442, qty = 1 }, -- Mighty Rage Potion
            },
        },
        {
            name = "Druid - Restoration",
            items = {
                { itemID = 250066, qty = 1 }, -- Soaring Pamplona
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
            },
        },
    },
    HUNTER = {
        {
            name = "Hunter - DPS",
            items = {
                { itemID = 274274, qty = 1 }, -- Flask of Natural Aggression
                { itemID = 250072, qty = 1 }, -- Swiftstrike Steak
                { itemID = 12662, qty = 1 }, -- Demonic Rune
                { itemID = 18588, qty = 1 }, -- Ez-Thro Dynamite II
                { itemID = 12404, qty = 1 }, -- Dense Sharpening Stone
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 12217, qty = 1 }, -- Dragonbreath Chili
                { itemID = 8412, qty = 1 }, -- Ground Scorpok Assay
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 9206, qty = 1 }, -- Elixir of Greater Strength
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 250943, qty = 1 }, -- Major Frenzy Potion
                { itemID = 20747, qty = 1 }, -- Lesser Mana Oil
                { itemID = 274275, qty = 1 }, -- Flask of Natural Precision
            },
        },
    },
    MAGE = {
        {
            name = "Mage - DPS",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 250348, qty = 1 }, -- Elixir of the Whale
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 250329, qty = 1 }, -- Elixir of the Phalanx
                { itemID = 13933, qty = 1 }, -- Lobster Stew
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 277499, qty = 1 }, -- Scroll of Greater Cryoblast
                { itemID = 277502, qty = 1 }, -- Scroll of Imbue Precision
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 277493, qty = 1 }, -- Scroll of Cat Familiar
                { itemID = 277500, qty = 1 }, -- Scroll of Imbue Greater Flame
                { itemID = 277501, qty = 1 }, -- Scroll of Imbue Greater Frost
            },
        },
    },
    PALADIN = {
        {
            name = "Paladin - Holy",
            items = {
                { itemID = 250066, qty = 1 }, -- Soaring Pamplona
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
            },
        },
        {
            name = "Paladin - Protection",
            items = {
                { itemID = 13455, qty = 1 }, -- Greater Stoneshield Potion
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13935, qty = 1 }, -- Baked Salmon
                { itemID = 12662, qty = 1 }, -- Demonic Rune
                { itemID = 18588, qty = 1 }, -- Ez-Thro Dynamite II
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 21546, qty = 1 }, -- Elixir of Holy Power
            },
        },
        {
            name = "Paladin - Retribution",
            items = {
                { itemID = 250937, qty = 1 }, -- Major Spellblasting Potion
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13933, qty = 1 }, -- Lobster Stew
                { itemID = 12662, qty = 1 }, -- Demonic Rune
                { itemID = 18262, qty = 1 }, -- Elemental Sharpening Stone
                { itemID = 284868, qty = 1 }, -- Holy Hand Grenade of Alterac
                { itemID = 8410, qty = 1 }, -- R.O.I.D.S.
                { itemID = 21546, qty = 1 }, -- Elixir of Holy Power
            },
        },
    },
    PRIEST = {
        {
            name = "Priest - DPS (Shadow)",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13935, qty = 1 }, -- Baked Salmon
                { itemID = 12662, qty = 1 }, -- Demonic Rune
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 9264, qty = 1 }, -- Elixir of Shadow Power
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 250937, qty = 1 }, -- Major Spellblasting Potion
                { itemID = 8423, qty = 1 }, -- Cerebral Cortex Compound
            },
        },
        {
            name = "Priest - Healer",
            items = {
                { itemID = 249870, qty = 1 }, -- Sage's Tea
                { itemID = 20747, qty = 1 }, -- Lesser Mana Oil
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 12662, qty = 1 }, -- Demonic Rune
                { itemID = 250351, qty = 1 }, -- Elixir of the Grizzly
                { itemID = 250328, qty = 1 }, -- Elixir of Cunning
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 250333, qty = 1 }, -- Greater Cleric's Elixir
            },
        },
    },
    ROGUE = {
        {
            name = "Rogue - DPS",
            items = {
                { itemID = 274275, qty = 1 }, -- Flask of Natural Precision
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 250335, qty = 1 }, -- Elixir of Greater Fortitude
                { itemID = 247755, qty = 1 }, -- Elixir of Minor Force
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 12451, qty = 1 }, -- Juju Power
                { itemID = 8412, qty = 1 }, -- Ground Scorpok Assay
                { itemID = 12217, qty = 1 }, -- Dragonbreath Chili
                { itemID = 250072, qty = 1 }, -- Swiftstrike Steak
                { itemID = 250943, qty = 1 }, -- Major Frenzy Potion
                { itemID = 7676, qty = 1 }, -- Thistle Tea
                { itemID = 18262, qty = 1 }, -- Elemental Sharpening Stone
                { itemID = 8928, qty = 1 }, -- Instant Poison VI
                { itemID = 8985, qty = 1 }, -- Deadly Poison IV
            },
        },
    },
    SHAMAN = {
        {
            name = "Shaman - Elemental",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13935, qty = 1 }, -- Baked Salmon
                { itemID = 12662, qty = 1 }, -- Demonic Rune
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 8423, qty = 1 }, -- Cerebral Cortex Compound
                { itemID = 250343, qty = 1 }, -- Elixir of Nature Power
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 250937, qty = 1 }, -- Major Spellblasting Potion
            },
        },
        {
            name = "Shaman - Enhancement",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 250067, qty = 1 }, -- Bat Hachee
                { itemID = 12662, qty = 1 }, -- Demonic Rune
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 18262, qty = 1 }, -- Elemental Sharpening Stone
                { itemID = 1072, qty = 1 }, -- Full Moonshine
                { itemID = 11952, qty = 1 }, -- Night Dragon's Breath
                { itemID = 15723, qty = 1 }, -- Tea with Sugar
                { itemID = 17747, qty = 1 }, -- Razorlash Root
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
            },
        },
        {
            name = "Shaman - Restoration",
            items = {
                { itemID = 13511, qty = 1 }, -- Flask of Distilled Wisdom
                { itemID = 249870, qty = 1 }, -- Sage's Tea
                { itemID = 20747, qty = 1 }, -- Lesser Mana Oil
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 12662, qty = 1 }, -- Demonic Rune
                { itemID = 250333, qty = 1 }, -- Greater Cleric's Elixir
                { itemID = 250337, qty = 1 }, -- Elixir of the Owl
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 250329, qty = 1 }, -- Elixir of the Phalanx
            },
        },
    },
    WARLOCK = {
        {
            name = "Warlock - DPS",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 9264, qty = 1 }, -- Elixir of Shadow Power
                { itemID = 6373, qty = 1 }, -- Elixir of Fire Power
                { itemID = 13935, qty = 1 }, -- Baked Salmon
                { itemID = 12662, qty = 1 }, -- Demonic Rune
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 13701, qty = 1 }, -- Major Firestone
                { itemID = 250937, qty = 1 }, -- Major Spellblasting Potion
                { itemID = 18588, qty = 1 }, -- Ez-Thro Dynamite II
            },
        },
    },
    WARRIOR = {
        {
            name = "Warrior - DPS",
            items = {
                { itemID = 274274, qty = 1 }, -- Flask of Natural Aggression
                { itemID = 20452, qty = 1 }, -- Smoked Desert Dumplings
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 18262, qty = 1 }, -- Elemental Sharpening Stone
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 12451, qty = 1 }, -- Juju Power
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 5206, qty = 1 }, -- Bogling Root
                { itemID = 8410, qty = 1 }, -- R.O.I.D.S.
                { itemID = 12217, qty = 1 }, -- Dragonbreath Chili
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 13442, qty = 1 }, -- Mighty Rage Potion
            },
        },
        {
            name = "Warrior - Protection",
            items = {
                { itemID = 274275, qty = 1 }, -- Flask of Natural Precision
                { itemID = 20452, qty = 1 }, -- Smoked Desert Dumplings
                { itemID = 9421, qty = 1 }, -- Major Healthstone
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 12643, qty = 1 }, -- Dense Weightstone
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 17048, qty = 1 }, -- Rumsey Rum
                { itemID = 12451, qty = 1 }, -- Juju Power
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 5206, qty = 1 }, -- Bogling Root
                { itemID = 8410, qty = 1 }, -- R.O.I.D.S.
                { itemID = 12217, qty = 1 }, -- Dragonbreath Chili
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 9088, qty = 1 }, -- Gift of Arthas
                { itemID = 250335, qty = 1 }, -- Elixir of Greater Fortitude
                { itemID = 13445, qty = 1 }, -- Elixir of Greater Defense
                { itemID = 250943, qty = 1 }, -- Major Frenzy Potion
                { itemID = 13510, qty = 1 }, -- Flask of the Titans
                { itemID = 18262, qty = 1 }, -- Elemental Sharpening Stone
                { itemID = 21151, qty = 1 }, -- Rumsey Rum Black Label
                { itemID = 250329, qty = 1 }, -- Elixir of the Phalanx
                { itemID = 13442, qty = 1 }, -- Mighty Rage Potion
                { itemID = 13455, qty = 1 }, -- Greater Stoneshield Potion
            },
        },
    },
}

ns.ConsumablePresetNames = {
    [1072] = "Full Moonshine",
    [3826] = "Troll's Blood Elixir",
    [5206] = "Bogling Root",
    [6373] = "Elixir of Fire Power",
    [7676] = "Thistle Tea",
    [8410] = "R.O.I.D.S.",
    [8411] = "Lung Juice Cocktail",
    [8412] = "Ground Scorpok Assay",
    [8423] = "Cerebral Cortex Compound",
    [8928] = "Instant Poison VI",
    [8985] = "Deadly Poison IV",
    [9088] = "Gift of Arthas",
    [9206] = "Elixir of Greater Strength",
    [9264] = "Elixir of Shadow Power",
    [9421] = "Major Healthstone",
    [10646] = "Goblin Sapper Charge",
    [11952] = "Night Dragon's Breath",
    [12217] = "Dragonbreath Chili",
    [12404] = "Dense Sharpening Stone",
    [12451] = "Juju Power",
    [12460] = "Juju Might",
    [12643] = "Dense Weightstone",
    [12662] = "Demonic Rune",
    [13442] = "Mighty Rage Potion",
    [13444] = "Major Mana Potion",
    [13445] = "Elixir of Greater Defense",
    [13452] = "Elixir of the Mongoose",
    [13454] = "Greater Arcane Elixir",
    [13455] = "Greater Stoneshield Potion",
    [13510] = "Flask of the Titans",
    [13511] = "Flask of Distilled Wisdom",
    [13512] = "Flask of Supreme Power",
    [13701] = "Major Firestone",
    [13933] = "Lobster Stew",
    [13935] = "Baked Salmon",
    [15723] = "Tea with Sugar",
    [17048] = "Rumsey Rum",
    [17747] = "Razorlash Root",
    [18262] = "Elemental Sharpening Stone",
    [18588] = "Ez-Thro Dynamite II",
    [20452] = "Smoked Desert Dumplings",
    [20520] = "Dark Rune",
    [20747] = "Lesser Mana Oil",
    [20750] = "Wizard Oil",
    [21151] = "Rumsey Rum Black Label",
    [21546] = "Elixir of Holy Power",
    [247755] = "Elixir of Minor Force",
    [249870] = "Sage's Tea",
    [250066] = "Soaring Pamplona",
    [250067] = "Bat Hachee",
    [250068] = "Savory Turtle Stew",
    [250072] = "Swiftstrike Steak",
    [250328] = "Elixir of Cunning",
    [250329] = "Elixir of the Phalanx",
    [250333] = "Greater Cleric's Elixir",
    [250335] = "Elixir of Greater Fortitude",
    [250337] = "Elixir of the Owl",
    [250341] = "Greater Mageblood Elixir",
    [250343] = "Elixir of Nature Power",
    [250348] = "Elixir of the Whale",
    [250351] = "Elixir of the Grizzly",
    [250937] = "Major Spellblasting Potion",
    [250943] = "Major Frenzy Potion",
    [260814] = "SAF-T Clever Dynamite",
    [260817] = "EZ-Thro Dark Bomb",
    [274274] = "Flask of Natural Aggression",
    [274275] = "Flask of Natural Precision",
    [277493] = "Scroll of Cat Familiar",
    [277499] = "Scroll of Greater Cryoblast",
    [277500] = "Scroll of Imbue Greater Flame",
    [277501] = "Scroll of Imbue Greater Frost",
    [277502] = "Scroll of Imbue Precision",
    [284868] = "Holy Hand Grenade of Alterac",
}

ns.SpecTabToPresets = {
    DRUID = {
        [1] = { "Druid - Balance" },
        [2] = { "Druid - Feral Bear", "Druid - Feral Cat" },
        [3] = { "Druid - Restoration" },
    },
    HUNTER = {
        [1] = { "Hunter - DPS" },
        [2] = { "Hunter - DPS" },
        [3] = { "Hunter - DPS" },
    },
    MAGE = {
        [1] = { "Mage - DPS" },
        [2] = { "Mage - DPS" },
        [3] = { "Mage - DPS" },
    },
    PALADIN = {
        [1] = { "Paladin - Holy" },
        [2] = { "Paladin - Protection" },
        [3] = { "Paladin - Retribution" },
    },
    PRIEST = {
        [1] = { "Priest - Healer" },
        [2] = { "Priest - Healer" },
        [3] = { "Priest - DPS (Shadow)" },
    },
    ROGUE = {
        [1] = { "Rogue - DPS" },
        [2] = { "Rogue - DPS" },
        [3] = { "Rogue - DPS" },
    },
    SHAMAN = {
        [1] = { "Shaman - Elemental" },
        [2] = { "Shaman - Enhancement" },
        [3] = { "Shaman - Restoration" },
    },
    WARLOCK = {
        [1] = { "Warlock - DPS" },
        [2] = { "Warlock - DPS" },
        [3] = { "Warlock - DPS" },
    },
    WARRIOR = {
        [1] = { "Warrior - DPS" },
        [2] = { "Warrior - DPS" },
        [3] = { "Warrior - Protection" },
    },
}
