-- Predetermined Auction House consumable lists based on https://github.com/wowsims/forever
local _, ns = ...

ns.ConsumablePresets = {
    DRUID = {
        {
            name = "Druid - Balance",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13933, qty = 1 }, -- Lobster Stew
                { itemID = 13935, qty = 1 }, -- Baked Salmon
                { itemID = 13931, qty = 1 }, -- Nightfin Soup
                { itemID = 6887, qty = 1 }, -- Spotted Yellowtail
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 9155, qty = 1 }, -- Arcane Elixir
                { itemID = 250343, qty = 1 }, -- Elixir of Nature Power
                { itemID = 250337, qty = 1 }, -- Elixir of the Owl
                { itemID = 9179, qty = 1 }, -- Elixir of Greater Intellect
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 250340, qty = 1 }, -- Lesser Mageblood Elixir
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13443, qty = 1 }, -- Superior Mana Potion
                { itemID = 250937, qty = 1 }, -- Major Spellblasting Potion
                { itemID = 250936, qty = 1 }, -- Superior Spellblasting Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 18588, qty = 1 }, -- Ez-Thro Dynamite II
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
            },
        },
        {
            name = "Druid - Feral Bear",
            items = {
                { itemID = 274275, qty = 1 }, -- Flask of Natural Precision
                { itemID = 13510, qty = 1 }, -- Flask of the Titans
                { itemID = 21023, qty = 1 }, -- Dirge's Kickin' Chimaerok Chops
                { itemID = 250068, qty = 1 }, -- Savory Turtle Stew
                { itemID = 250081, qty = 1 }, -- Clam Linguine
                { itemID = 250329, qty = 1 }, -- Elixir of the Phalanx
                { itemID = 13445, qty = 1 }, -- Elixir of Greater Defense
                { itemID = 250335, qty = 1 }, -- Elixir of Greater Fortitude
                { itemID = 250334, qty = 1 }, -- Elixir of Fortitude
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 9187, qty = 1 }, -- Elixir of Greater Agility
                { itemID = 9088, qty = 1 }, -- Gift of Arthas
                { itemID = 3826, qty = 1 }, -- Troll's Blood Elixir
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 12451, qty = 1 }, -- Juju Power
                { itemID = 12820, qty = 1 }, -- Winterfall Firewater
                { itemID = 246948, qty = 1 }, -- Distilled Firewater
                { itemID = 21151, qty = 1 }, -- Rumsey Rum Black Label
                { itemID = 13455, qty = 1 }, -- Greater Stoneshield Potion
                { itemID = 13442, qty = 1 }, -- Mighty Rage Potion
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
                { itemID = 8392, qty = 1 }, -- Blasted Boar Lung
                { itemID = 8393, qty = 1 }, -- Scorpok Pincer
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
            },
        },
        {
            name = "Druid - Feral Cat",
            items = {
                { itemID = 274274, qty = 1 }, -- Flask of Natural Aggression
                { itemID = 250072, qty = 1 }, -- Swiftstrike Steak
                { itemID = 250069, qty = 1 }, -- Flank au Poivre
                { itemID = 18045, qty = 1 }, -- Tender Wolf Steak
                { itemID = 20452, qty = 1 }, -- Smoked Desert Dumplings
                { itemID = 250070, qty = 1 }, -- Bear Bruscitti
                { itemID = 250071, qty = 1 }, -- Steaming Stag Steak
                { itemID = 13934, qty = 1 }, -- Mightfish Steak
                { itemID = 13932, qty = 1 }, -- Poached Sunscale Salmon
                { itemID = 13928, qty = 1 }, -- Grilled Squid
                { itemID = 13929, qty = 1 }, -- Hot Smoked Bass
                { itemID = 12217, qty = 1 }, -- Dragonbreath Chili
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 9187, qty = 1 }, -- Elixir of Greater Agility
                { itemID = 250350, qty = 1 }, -- Elixir of Ferocity
                { itemID = 247755, qty = 1 }, -- Elixir of Minor Force
                { itemID = 250329, qty = 1 }, -- Elixir of the Phalanx
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 9088, qty = 1 }, -- Gift of Arthas
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 6373, qty = 1 }, -- Elixir of Fire Power
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 12451, qty = 1 }, -- Juju Power
                { itemID = 12820, qty = 1 }, -- Winterfall Firewater
                { itemID = 246948, qty = 1 }, -- Distilled Firewater
                { itemID = 21151, qty = 1 }, -- Rumsey Rum Black Label
                { itemID = 12643, qty = 1 }, -- Dense Weightstone
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13442, qty = 1 }, -- Mighty Rage Potion
                { itemID = 250943, qty = 1 }, -- Major Frenzy Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 260817, qty = 1 }, -- EZ-Thro Dark Bomb
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
                { itemID = 8392, qty = 1 }, -- Blasted Boar Lung
                { itemID = 8393, qty = 1 }, -- Scorpok Pincer
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
            },
        },
        {
            name = "Druid - Restoration",
            items = {
                { itemID = 13511, qty = 1 }, -- Flask of Distilled Wisdom
                { itemID = 250066, qty = 1 }, -- Soaring Pamplona
                { itemID = 250067, qty = 1 }, -- Bat Hachee
                { itemID = 250075, qty = 1 }, -- Prehistoric Pulled Raptor
                { itemID = 18254, qty = 1 }, -- Runn Tum Tuber Surprise
                { itemID = 249870, qty = 1 }, -- Sage's Tea
                { itemID = 249869, qty = 1 }, -- Sunny Tea
                { itemID = 250333, qty = 1 }, -- Greater Cleric's Elixir
                { itemID = 250332, qty = 1 }, -- Cleric's Elixir
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 250340, qty = 1 }, -- Lesser Mageblood Elixir
                { itemID = 250337, qty = 1 }, -- Elixir of the Owl
                { itemID = 250348, qty = 1 }, -- Elixir of the Whale
                { itemID = 20747, qty = 1 }, -- Lesser Mana Oil
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13443, qty = 1 }, -- Superior Mana Potion
                { itemID = 250949, qty = 1 }, -- Major Mender's Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
            },
        },
    },
    HUNTER = {
        {
            name = "Hunter - DPS",
            items = {
                { itemID = 274274, qty = 1 }, -- Flask of Natural Aggression
                { itemID = 274275, qty = 1 }, -- Flask of Natural Precision
                { itemID = 250072, qty = 1 }, -- Swiftstrike Steak
                { itemID = 250069, qty = 1 }, -- Flank au Poivre
                { itemID = 18045, qty = 1 }, -- Tender Wolf Steak
                { itemID = 12212, qty = 1 }, -- Jungle Stew
                { itemID = 13934, qty = 1 }, -- Mightfish Steak
                { itemID = 13932, qty = 1 }, -- Poached Sunscale Salmon
                { itemID = 13928, qty = 1 }, -- Grilled Squid
                { itemID = 13929, qty = 1 }, -- Hot Smoked Bass
                { itemID = 12217, qty = 1 }, -- Dragonbreath Chili
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 9187, qty = 1 }, -- Elixir of Greater Agility
                { itemID = 9206, qty = 1 }, -- Elixir of Greater Strength
                { itemID = 250351, qty = 1 }, -- Elixir of the Grizzly
                { itemID = 250350, qty = 1 }, -- Elixir of Ferocity
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 12820, qty = 1 }, -- Winterfall Firewater
                { itemID = 246948, qty = 1 }, -- Distilled Firewater
                { itemID = 12404, qty = 1 }, -- Dense Sharpening Stone
                { itemID = 18262, qty = 1 }, -- Elemental Sharpening Stone
                { itemID = 20747, qty = 1 }, -- Lesser Mana Oil
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13443, qty = 1 }, -- Superior Mana Potion
                { itemID = 250943, qty = 1 }, -- Major Frenzy Potion
                { itemID = 250942, qty = 1 }, -- Superior Frenzy Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 18588, qty = 1 }, -- Ez-Thro Dynamite II
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 8393, qty = 1 }, -- Scorpok Pincer
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
            },
        },
    },
    MAGE = {
        {
            name = "Mage - DPS",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13933, qty = 1 }, -- Lobster Stew
                { itemID = 13935, qty = 1 }, -- Baked Salmon
                { itemID = 13931, qty = 1 }, -- Nightfin Soup
                { itemID = 6887, qty = 1 }, -- Spotted Yellowtail
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 9155, qty = 1 }, -- Arcane Elixir
                { itemID = 250348, qty = 1 }, -- Elixir of the Whale
                { itemID = 250338, qty = 1 }, -- Elixir of Sages
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 250329, qty = 1 }, -- Elixir of the Phalanx
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 277502, qty = 1 }, -- Scroll of Imbue Precision
                { itemID = 277500, qty = 1 }, -- Scroll of Imbue Greater Flame
                { itemID = 277501, qty = 1 }, -- Scroll of Imbue Greater Frost
                { itemID = 277499, qty = 1 }, -- Scroll of Greater Cryoblast
                { itemID = 277493, qty = 1 }, -- Scroll of Cat Familiar
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13443, qty = 1 }, -- Superior Mana Potion
                { itemID = 250937, qty = 1 }, -- Major Spellblasting Potion
                { itemID = 250936, qty = 1 }, -- Superior Spellblasting Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
            },
        },
    },
    PALADIN = {
        {
            name = "Paladin - Holy",
            items = {
                { itemID = 13511, qty = 1 }, -- Flask of Distilled Wisdom
                { itemID = 250066, qty = 1 }, -- Soaring Pamplona
                { itemID = 250067, qty = 1 }, -- Bat Hachee
                { itemID = 250075, qty = 1 }, -- Prehistoric Pulled Raptor
                { itemID = 18254, qty = 1 }, -- Runn Tum Tuber Surprise
                { itemID = 249870, qty = 1 }, -- Sage's Tea
                { itemID = 249869, qty = 1 }, -- Sunny Tea
                { itemID = 250333, qty = 1 }, -- Greater Cleric's Elixir
                { itemID = 250332, qty = 1 }, -- Cleric's Elixir
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 250340, qty = 1 }, -- Lesser Mageblood Elixir
                { itemID = 250337, qty = 1 }, -- Elixir of the Owl
                { itemID = 9179, qty = 1 }, -- Elixir of Greater Intellect
                { itemID = 20747, qty = 1 }, -- Lesser Mana Oil
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13443, qty = 1 }, -- Superior Mana Potion
                { itemID = 250949, qty = 1 }, -- Major Mender's Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
            },
        },
        {
            name = "Paladin - Protection",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13510, qty = 1 }, -- Flask of the Titans
                { itemID = 13935, qty = 1 }, -- Baked Salmon
                { itemID = 13933, qty = 1 }, -- Lobster Stew
                { itemID = 21023, qty = 1 }, -- Dirge's Kickin' Chimaerok Chops
                { itemID = 250068, qty = 1 }, -- Savory Turtle Stew
                { itemID = 21546, qty = 1 }, -- Elixir of Holy Power
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 250329, qty = 1 }, -- Elixir of the Phalanx
                { itemID = 13445, qty = 1 }, -- Elixir of Greater Defense
                { itemID = 250335, qty = 1 }, -- Elixir of Greater Fortitude
                { itemID = 9088, qty = 1 }, -- Gift of Arthas
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 12820, qty = 1 }, -- Winterfall Firewater
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 13455, qty = 1 }, -- Greater Stoneshield Potion
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 18588, qty = 1 }, -- Ez-Thro Dynamite II
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 8392, qty = 1 }, -- Blasted Boar Lung
                { itemID = 8393, qty = 1 }, -- Scorpok Pincer
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
            },
        },
        {
            name = "Paladin - Retribution",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 274274, qty = 1 }, -- Flask of Natural Aggression
                { itemID = 13933, qty = 1 }, -- Lobster Stew
                { itemID = 13935, qty = 1 }, -- Baked Salmon
                { itemID = 20452, qty = 1 }, -- Smoked Desert Dumplings
                { itemID = 250070, qty = 1 }, -- Bear Bruscitti
                { itemID = 250071, qty = 1 }, -- Steaming Stag Steak
                { itemID = 21546, qty = 1 }, -- Elixir of Holy Power
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 9206, qty = 1 }, -- Elixir of Greater Strength
                { itemID = 250351, qty = 1 }, -- Elixir of the Grizzly
                { itemID = 18262, qty = 1 }, -- Elemental Sharpening Stone
                { itemID = 12404, qty = 1 }, -- Dense Sharpening Stone
                { itemID = 12643, qty = 1 }, -- Dense Weightstone
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 250937, qty = 1 }, -- Major Spellblasting Potion
                { itemID = 250936, qty = 1 }, -- Superior Spellblasting Potion
                { itemID = 250943, qty = 1 }, -- Major Frenzy Potion
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 18588, qty = 1 }, -- Ez-Thro Dynamite II
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
                { itemID = 8392, qty = 1 }, -- Blasted Boar Lung
                { itemID = 8393, qty = 1 }, -- Scorpok Pincer
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
            },
        },
    },
    PRIEST = {
        {
            name = "Priest - DPS (Shadow)",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13935, qty = 1 }, -- Baked Salmon
                { itemID = 13933, qty = 1 }, -- Lobster Stew
                { itemID = 13931, qty = 1 }, -- Nightfin Soup
                { itemID = 6887, qty = 1 }, -- Spotted Yellowtail
                { itemID = 9264, qty = 1 }, -- Elixir of Shadow Power
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 9155, qty = 1 }, -- Arcane Elixir
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 250337, qty = 1 }, -- Elixir of the Owl
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13443, qty = 1 }, -- Superior Mana Potion
                { itemID = 250937, qty = 1 }, -- Major Spellblasting Potion
                { itemID = 250936, qty = 1 }, -- Superior Spellblasting Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
            },
        },
        {
            name = "Priest - Healer",
            items = {
                { itemID = 13511, qty = 1 }, -- Flask of Distilled Wisdom
                { itemID = 249870, qty = 1 }, -- Sage's Tea
                { itemID = 249869, qty = 1 }, -- Sunny Tea
                { itemID = 249876, qty = 1 }, -- Wicked Smoothie
                { itemID = 250066, qty = 1 }, -- Soaring Pamplona
                { itemID = 250333, qty = 1 }, -- Greater Cleric's Elixir
                { itemID = 250332, qty = 1 }, -- Cleric's Elixir
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 250340, qty = 1 }, -- Lesser Mageblood Elixir
                { itemID = 250328, qty = 1 }, -- Elixir of Cunning
                { itemID = 250351, qty = 1 }, -- Elixir of the Grizzly
                { itemID = 250338, qty = 1 }, -- Elixir of Sages
                { itemID = 250348, qty = 1 }, -- Elixir of the Whale
                { itemID = 20747, qty = 1 }, -- Lesser Mana Oil
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13443, qty = 1 }, -- Superior Mana Potion
                { itemID = 250949, qty = 1 }, -- Major Mender's Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
            },
        },
    },
    ROGUE = {
        {
            name = "Rogue - DPS",
            items = {
                { itemID = 274275, qty = 1 }, -- Flask of Natural Precision
                { itemID = 250072, qty = 1 }, -- Swiftstrike Steak
                { itemID = 250069, qty = 1 }, -- Flank au Poivre
                { itemID = 18045, qty = 1 }, -- Tender Wolf Steak
                { itemID = 12212, qty = 1 }, -- Jungle Stew
                { itemID = 13934, qty = 1 }, -- Mightfish Steak
                { itemID = 13932, qty = 1 }, -- Poached Sunscale Salmon
                { itemID = 13928, qty = 1 }, -- Grilled Squid
                { itemID = 13929, qty = 1 }, -- Hot Smoked Bass
                { itemID = 12217, qty = 1 }, -- Dragonbreath Chili
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 9187, qty = 1 }, -- Elixir of Greater Agility
                { itemID = 250350, qty = 1 }, -- Elixir of Ferocity
                { itemID = 247755, qty = 1 }, -- Elixir of Minor Force
                { itemID = 250335, qty = 1 }, -- Elixir of Greater Fortitude
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 12451, qty = 1 }, -- Juju Power
                { itemID = 12820, qty = 1 }, -- Winterfall Firewater
                { itemID = 246948, qty = 1 }, -- Distilled Firewater
                { itemID = 18262, qty = 1 }, -- Elemental Sharpening Stone
                { itemID = 12404, qty = 1 }, -- Dense Sharpening Stone
                { itemID = 12643, qty = 1 }, -- Dense Weightstone
                { itemID = 250943, qty = 1 }, -- Major Frenzy Potion
                { itemID = 250942, qty = 1 }, -- Superior Frenzy Potion
                { itemID = 8393, qty = 1 }, -- Scorpok Pincer
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
            },
        },
    },
    SHAMAN = {
        {
            name = "Shaman - Elemental",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13935, qty = 1 }, -- Baked Salmon
                { itemID = 13933, qty = 1 }, -- Lobster Stew
                { itemID = 13931, qty = 1 }, -- Nightfin Soup
                { itemID = 6887, qty = 1 }, -- Spotted Yellowtail
                { itemID = 250343, qty = 1 }, -- Elixir of Nature Power
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 9155, qty = 1 }, -- Arcane Elixir
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 250337, qty = 1 }, -- Elixir of the Owl
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13443, qty = 1 }, -- Superior Mana Potion
                { itemID = 250937, qty = 1 }, -- Major Spellblasting Potion
                { itemID = 250936, qty = 1 }, -- Superior Spellblasting Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
            },
        },
        {
            name = "Shaman - Enhancement",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 274274, qty = 1 }, -- Flask of Natural Aggression
                { itemID = 250067, qty = 1 }, -- Bat Hachee
                { itemID = 250066, qty = 1 }, -- Soaring Pamplona
                { itemID = 20452, qty = 1 }, -- Smoked Desert Dumplings
                { itemID = 250070, qty = 1 }, -- Bear Bruscitti
                { itemID = 250071, qty = 1 }, -- Steaming Stag Steak
                { itemID = 13934, qty = 1 }, -- Mightfish Steak
                { itemID = 13932, qty = 1 }, -- Poached Sunscale Salmon
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 9206, qty = 1 }, -- Elixir of Greater Strength
                { itemID = 250350, qty = 1 }, -- Elixir of Ferocity
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 18262, qty = 1 }, -- Elemental Sharpening Stone
                { itemID = 12404, qty = 1 }, -- Dense Sharpening Stone
                { itemID = 12643, qty = 1 }, -- Dense Weightstone
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 1072, qty = 1 }, -- Full Moonshine
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 250943, qty = 1 }, -- Major Frenzy Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
                { itemID = 8392, qty = 1 }, -- Blasted Boar Lung
                { itemID = 8393, qty = 1 }, -- Scorpok Pincer
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
            },
        },
        {
            name = "Shaman - Restoration",
            items = {
                { itemID = 13511, qty = 1 }, -- Flask of Distilled Wisdom
                { itemID = 249870, qty = 1 }, -- Sage's Tea
                { itemID = 249869, qty = 1 }, -- Sunny Tea
                { itemID = 250066, qty = 1 }, -- Soaring Pamplona
                { itemID = 250067, qty = 1 }, -- Bat Hachee
                { itemID = 250333, qty = 1 }, -- Greater Cleric's Elixir
                { itemID = 250332, qty = 1 }, -- Cleric's Elixir
                { itemID = 250337, qty = 1 }, -- Elixir of the Owl
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 250340, qty = 1 }, -- Lesser Mageblood Elixir
                { itemID = 250329, qty = 1 }, -- Elixir of the Phalanx
                { itemID = 20747, qty = 1 }, -- Lesser Mana Oil
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 13443, qty = 1 }, -- Superior Mana Potion
                { itemID = 250949, qty = 1 }, -- Major Mender's Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
            },
        },
    },
    WARLOCK = {
        {
            name = "Warlock - DPS",
            items = {
                { itemID = 13512, qty = 1 }, -- Flask of Supreme Power
                { itemID = 13935, qty = 1 }, -- Baked Salmon
                { itemID = 13933, qty = 1 }, -- Lobster Stew
                { itemID = 13931, qty = 1 }, -- Nightfin Soup
                { itemID = 6887, qty = 1 }, -- Spotted Yellowtail
                { itemID = 9264, qty = 1 }, -- Elixir of Shadow Power
                { itemID = 6373, qty = 1 }, -- Elixir of Fire Power
                { itemID = 13454, qty = 1 }, -- Greater Arcane Elixir
                { itemID = 9155, qty = 1 }, -- Arcane Elixir
                { itemID = 250341, qty = 1 }, -- Greater Mageblood Elixir
                { itemID = 20750, qty = 1 }, -- Wizard Oil
                { itemID = 250937, qty = 1 }, -- Major Spellblasting Potion
                { itemID = 250936, qty = 1 }, -- Superior Spellblasting Potion
                { itemID = 13444, qty = 1 }, -- Major Mana Potion
                { itemID = 20520, qty = 1 }, -- Dark Rune
                { itemID = 18588, qty = 1 }, -- Ez-Thro Dynamite II
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 8394, qty = 1 }, -- Basilisk Brain
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
            },
        },
    },
    WARRIOR = {
        {
            name = "Warrior - DPS",
            items = {
                { itemID = 274274, qty = 1 }, -- Flask of Natural Aggression
                { itemID = 20452, qty = 1 }, -- Smoked Desert Dumplings
                { itemID = 250070, qty = 1 }, -- Bear Bruscitti
                { itemID = 250071, qty = 1 }, -- Steaming Stag Steak
                { itemID = 250065, qty = 1 }, -- Savory Stag Sliders
                { itemID = 13934, qty = 1 }, -- Mightfish Steak
                { itemID = 13932, qty = 1 }, -- Poached Sunscale Salmon
                { itemID = 13928, qty = 1 }, -- Grilled Squid
                { itemID = 13929, qty = 1 }, -- Hot Smoked Bass
                { itemID = 12217, qty = 1 }, -- Dragonbreath Chili
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 9187, qty = 1 }, -- Elixir of Greater Agility
                { itemID = 9206, qty = 1 }, -- Elixir of Greater Strength
                { itemID = 250351, qty = 1 }, -- Elixir of the Grizzly
                { itemID = 250350, qty = 1 }, -- Elixir of Ferocity
                { itemID = 13453, qty = 1 }, -- Elixir of Brute Force
                { itemID = 12451, qty = 1 }, -- Juju Power
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 12820, qty = 1 }, -- Winterfall Firewater
                { itemID = 246948, qty = 1 }, -- Distilled Firewater
                { itemID = 18262, qty = 1 }, -- Elemental Sharpening Stone
                { itemID = 12404, qty = 1 }, -- Dense Sharpening Stone
                { itemID = 12643, qty = 1 }, -- Dense Weightstone
                { itemID = 13442, qty = 1 }, -- Mighty Rage Potion
                { itemID = 250943, qty = 1 }, -- Major Frenzy Potion
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 18588, qty = 1 }, -- Ez-Thro Dynamite II
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
                { itemID = 8392, qty = 1 }, -- Blasted Boar Lung
                { itemID = 8393, qty = 1 }, -- Scorpok Pincer
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
            },
        },
        {
            name = "Warrior - Protection",
            items = {
                { itemID = 274275, qty = 1 }, -- Flask of Natural Precision
                { itemID = 13510, qty = 1 }, -- Flask of the Titans
                { itemID = 21023, qty = 1 }, -- Dirge's Kickin' Chimaerok Chops
                { itemID = 250068, qty = 1 }, -- Savory Turtle Stew
                { itemID = 250081, qty = 1 }, -- Clam Linguine
                { itemID = 20452, qty = 1 }, -- Smoked Desert Dumplings
                { itemID = 250070, qty = 1 }, -- Bear Bruscitti
                { itemID = 250071, qty = 1 }, -- Steaming Stag Steak
                { itemID = 13934, qty = 1 }, -- Mightfish Steak
                { itemID = 13932, qty = 1 }, -- Poached Sunscale Salmon
                { itemID = 12217, qty = 1 }, -- Dragonbreath Chili
                { itemID = 250329, qty = 1 }, -- Elixir of the Phalanx
                { itemID = 13445, qty = 1 }, -- Elixir of Greater Defense
                { itemID = 250335, qty = 1 }, -- Elixir of Greater Fortitude
                { itemID = 250334, qty = 1 }, -- Elixir of Fortitude
                { itemID = 13452, qty = 1 }, -- Elixir of the Mongoose
                { itemID = 9088, qty = 1 }, -- Gift of Arthas
                { itemID = 9206, qty = 1 }, -- Elixir of Greater Strength
                { itemID = 12451, qty = 1 }, -- Juju Power
                { itemID = 12460, qty = 1 }, -- Juju Might
                { itemID = 12820, qty = 1 }, -- Winterfall Firewater
                { itemID = 246948, qty = 1 }, -- Distilled Firewater
                { itemID = 21151, qty = 1 }, -- Rumsey Rum Black Label
                { itemID = 17048, qty = 1 }, -- Rumsey Rum
                { itemID = 18262, qty = 1 }, -- Elemental Sharpening Stone
                { itemID = 12404, qty = 1 }, -- Dense Sharpening Stone
                { itemID = 12643, qty = 1 }, -- Dense Weightstone
                { itemID = 13455, qty = 1 }, -- Greater Stoneshield Potion
                { itemID = 13442, qty = 1 }, -- Mighty Rage Potion
                { itemID = 250943, qty = 1 }, -- Major Frenzy Potion
                { itemID = 260814, qty = 1 }, -- SAF-T Clever Dynamite
                { itemID = 18588, qty = 1 }, -- Ez-Thro Dynamite II
                { itemID = 10646, qty = 1 }, -- Goblin Sapper Charge
                { itemID = 8391, qty = 1 }, -- Snickerfang Jowl
                { itemID = 8392, qty = 1 }, -- Blasted Boar Lung
                { itemID = 8393, qty = 1 }, -- Scorpok Pincer
                { itemID = 8396, qty = 1 }, -- Vulture Gizzard
            },
        },
    },
}

ns.ConsumablePresetNames = {
    [1072] = "Full Moonshine",
    [3826] = "Troll's Blood Elixir",
    [6373] = "Elixir of Fire Power",
    [6887] = "Spotted Yellowtail",
    [8391] = "Snickerfang Jowl",
    [8392] = "Blasted Boar Lung",
    [8393] = "Scorpok Pincer",
    [8394] = "Basilisk Brain",
    [8396] = "Vulture Gizzard",
    [9088] = "Gift of Arthas",
    [9155] = "Arcane Elixir",
    [9179] = "Elixir of Greater Intellect",
    [9187] = "Elixir of Greater Agility",
    [9206] = "Elixir of Greater Strength",
    [9264] = "Elixir of Shadow Power",
    [10646] = "Goblin Sapper Charge",
    [12212] = "Jungle Stew",
    [12217] = "Dragonbreath Chili",
    [12404] = "Dense Sharpening Stone",
    [12451] = "Juju Power",
    [12460] = "Juju Might",
    [12643] = "Dense Weightstone",
    [12820] = "Winterfall Firewater",
    [13442] = "Mighty Rage Potion",
    [13443] = "Superior Mana Potion",
    [13444] = "Major Mana Potion",
    [13445] = "Elixir of Greater Defense",
    [13452] = "Elixir of the Mongoose",
    [13453] = "Elixir of Brute Force",
    [13454] = "Greater Arcane Elixir",
    [13455] = "Greater Stoneshield Potion",
    [13510] = "Flask of the Titans",
    [13511] = "Flask of Distilled Wisdom",
    [13512] = "Flask of Supreme Power",
    [13928] = "Grilled Squid",
    [13929] = "Hot Smoked Bass",
    [13931] = "Nightfin Soup",
    [13932] = "Poached Sunscale Salmon",
    [13933] = "Lobster Stew",
    [13934] = "Mightfish Steak",
    [13935] = "Baked Salmon",
    [17048] = "Rumsey Rum",
    [18045] = "Tender Wolf Steak",
    [18254] = "Runn Tum Tuber Surprise",
    [18262] = "Elemental Sharpening Stone",
    [18588] = "Ez-Thro Dynamite II",
    [20452] = "Smoked Desert Dumplings",
    [20520] = "Dark Rune",
    [20747] = "Lesser Mana Oil",
    [20750] = "Wizard Oil",
    [21023] = "Dirge's Kickin' Chimaerok Chops",
    [21151] = "Rumsey Rum Black Label",
    [21546] = "Elixir of Holy Power",
    [246948] = "Distilled Firewater",
    [247755] = "Elixir of Minor Force",
    [249869] = "Sunny Tea",
    [249870] = "Sage's Tea",
    [249876] = "Wicked Smoothie",
    [250065] = "Savory Stag Sliders",
    [250066] = "Soaring Pamplona",
    [250067] = "Bat Hachee",
    [250068] = "Savory Turtle Stew",
    [250069] = "Flank au Poivre",
    [250070] = "Bear Bruscitti",
    [250071] = "Steaming Stag Steak",
    [250072] = "Swiftstrike Steak",
    [250075] = "Prehistoric Pulled Raptor",
    [250081] = "Clam Linguine",
    [250328] = "Elixir of Cunning",
    [250329] = "Elixir of the Phalanx",
    [250332] = "Cleric's Elixir",
    [250333] = "Greater Cleric's Elixir",
    [250334] = "Elixir of Fortitude",
    [250335] = "Elixir of Greater Fortitude",
    [250337] = "Elixir of the Owl",
    [250338] = "Elixir of Sages",
    [250340] = "Lesser Mageblood Elixir",
    [250341] = "Greater Mageblood Elixir",
    [250343] = "Elixir of Nature Power",
    [250348] = "Elixir of the Whale",
    [250350] = "Elixir of Ferocity",
    [250351] = "Elixir of the Grizzly",
    [250936] = "Superior Spellblasting Potion",
    [250937] = "Major Spellblasting Potion",
    [250942] = "Superior Frenzy Potion",
    [250943] = "Major Frenzy Potion",
    [250949] = "Major Mender's Potion",
    [260814] = "SAF-T Clever Dynamite",
    [260817] = "EZ-Thro Dark Bomb",
    [274274] = "Flask of Natural Aggression",
    [274275] = "Flask of Natural Precision",
    [277493] = "Scroll of Cat Familiar",
    [277499] = "Scroll of Greater Cryoblast",
    [277500] = "Scroll of Imbue Greater Flame",
    [277501] = "Scroll of Imbue Greater Frost",
    [277502] = "Scroll of Imbue Precision",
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
