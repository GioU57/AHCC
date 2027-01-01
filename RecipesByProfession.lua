-- Combined Recipe Database for CraftBasket
-- Generated from WoW Recipes and Patterns List (Columns A-I)
-- Skill-cap books removed; all 9 professions contain craftable recipes only.

local _, ns = ...
local recipesByProfession = {}
ns.recipesByProfession = recipesByProfession

-- ============================================================================
-- Column A: Alchemy Recipes
-- ============================================================================
recipesByProfession["Alchemy"] = {
    -- Standard Classic WoW Recipes
    { name = "Major Mana Potion", outputQty = 1, mats = {
        { name = "Dreamfoil", qty = 3 },
        { name = "Icecap", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Flask of Supreme Power", outputQty = 1, mats = {
        { name = "Dreamfoil", qty = 30 },
        { name = "Mountain Silversage", qty = 10 },
        { name = "Black Lotus", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Transmute: Arcanite", outputQty = 1, mats = {
        { name = "Arcane Crystal", qty = 1 },
        { name = "Thorium Bar", qty = 1 },
    }},
    { name = "Greater Arcane Elixir", outputQty = 1, mats = {
        { name = "Dreamfoil", qty = 3 },
        { name = "Mountain Silversage", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Flask of Distilled Wisdom", outputQty = 1, mats = {
        { name = "Dreamfoil", qty = 30 },
        { name = "Icecap", qty = 10 },
        { name = "Black Lotus", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Flask of the Titans", outputQty = 1, mats = {
        { name = "Gromsblood", qty = 30 },
        { name = "Stonescale Oil", qty = 10 },
        { name = "Black Lotus", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Nature Protection Potion", outputQty = 1, mats = {
        { name = "Liferoot", qty = 1 },
        { name = "Stranglekelp", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Philosopher's Stone", outputQty = 1, mats = {
        { name = "Iron Bar", qty = 4 },
        { name = "Black Vitriol", qty = 1 },
        { name = "Purple Lotus", qty = 4 },
        { name = "Firebloom", qty = 4 },
    }},
    { name = "Superior Mana Potion", outputQty = 1, mats = {
        { name = "Sungrass", qty = 2 },
        { name = "Blindweed", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Elixir of Superior Defense", outputQty = 1, mats = {
        { name = "Stonescale Oil", qty = 2 },
        { name = "Sungrass", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Elixir of the Mongoose", outputQty = 1, mats = {
        { name = "Mountain Silversage", qty = 2 },
        { name = "Plaguebloom", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Elixir of Frost Power", outputQty = 1, mats = {
        { name = "Wintersbite", qty = 2 },
        { name = "Khadgar's Whisker", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Shadow Oil", outputQty = 1, mats = {
        { name = "Fadeleaf", qty = 4 },
        { name = "Grave Moss", qty = 4 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Elixir of Giants", outputQty = 1, mats = {
        { name = "Sungrass", qty = 1 },
        { name = "Gromsblood", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Transmute: Undeath to Water", outputQty = 1, mats = {
        { name = "Essence of Undeath", qty = 1 },
    }},
    { name = "Elixir of Greater Fortitude", outputQty = 1, mats = {
        { name = "Wild Steelbloom", qty = 1 },
        { name = "Goldthorn", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Rage Potion", outputQty = 1, mats = {
        { name = "Sharp Claw", qty = 1 },
        { name = "Briarthorn", qty = 1 },
        { name = "Empty Vial", qty = 1 },
    }},
    { name = "Goblin Rocket Fuel", outputQty = 1, mats = {
        { name = "Firebloom", qty = 1 },
        { name = "Volatile Rum", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Greater Stoneshield Potion", outputQty = 1, mats = {
        { name = "Stonescale Oil", qty = 3 },
        { name = "Thorium Ore", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Greater Fire Protection Potion", outputQty = 1, mats = {
        { name = "Elemental Fire", qty = 1 },
        { name = "Dreamfoil", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Major Rejuvenation Potion", outputQty = 1, mats = {
        { name = "Heart of the Wild", qty = 1 },
        { name = "Golden Sansam", qty = 4 },
        { name = "Dreamfoil", qty = 4 },
        { name = "Imbued Vial", qty = 1 },
    }},
    { name = "Frost Oil", outputQty = 1, mats = {
        { name = "Khadgar's Whisker", qty = 4 },
        { name = "Wintersbite", qty = 2 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Elixir of Shadow Power", outputQty = 1, mats = {
        { name = "Ghost Mushroom", qty = 3 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Swiftness Potion", outputQty = 1, mats = {
        { name = "Swiftthistle", qty = 1 },
        { name = "Briarthorn", qty = 1 },
        { name = "Empty Vial", qty = 1 },
    }},
    { name = "Great Rage Potion", outputQty = 1, mats = {
        { name = "Large Fang", qty = 1 },
        { name = "Kingsblood", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Transmute: Earth to Life", outputQty = 1, mats = {
        { name = "Essence of Earth", qty = 1 },
    }},
    { name = "Elixir of Demonslaying", outputQty = 1, mats = {
        { name = "Gromsblood", qty = 1 },
        { name = "Ghost Mushroom", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Elixir of the Sages", outputQty = 1, mats = {
        { name = "Dreamfoil", qty = 1 },
        { name = "Plaguebloom", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Greater Nature Protection Potion", outputQty = 1, mats = {
        { name = "Elemental Earth", qty = 1 },
        { name = "Dreamfoil", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Elixir of Brute Force", outputQty = 1, mats = {
        { name = "Gromsblood", qty = 2 },
        { name = "Plaguebloom", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Free Action Potion", outputQty = 1, mats = {
        { name = "Blackmouth Oil", qty = 2 },
        { name = "Stranglekelp", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Greater Shadow Protection Potion", outputQty = 1, mats = {
        { name = "Shadow Oil", qty = 1 },
        { name = "Dreamfoil", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Mighty Rage Potion", outputQty = 1, mats = {
        { name = "Gromsblood", qty = 3 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Mageblood Potion", outputQty = 1, mats = {
        { name = "Dreamfoil", qty = 1 },
        { name = "Plaguebloom", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Elixir of Minor Agility", outputQty = 1, mats = {
        { name = "Swiftthistle", qty = 1 },
        { name = "Silverleaf", qty = 1 },
        { name = "Empty Vial", qty = 1 },
    }},
    { name = "Elixir of Ogre's Strength", outputQty = 1, mats = {
        { name = "Earthroot", qty = 1 },
        { name = "Kingsblood", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Fire Protection Potion", outputQty = 1, mats = {
        { name = "Small Flame Sac", qty = 1 },
        { name = "Fire Oil", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Flask of Petrification", outputQty = 1, mats = {
        { name = "Stonescale Oil", qty = 30 },
        { name = "Mountain Silversage", qty = 10 },
        { name = "Black Lotus", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},

    -- WoW Forever Recipes (Populated)
    { name = "Lesser Mageblood Elixir", outputQty = 1, mats = {
        { name = "Kingsblood", qty = 3 },
        { name = "Empty Vial", qty = 1 },
    }},
    { name = "Lesser Arcane Elixir", outputQty = 1, mats = {
        { name = "Kingsblood", qty = 4 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Blueprint: Fermenter", outputQty = 1, mats = {
        { name = "Kingsblood", qty = 1 },
        { name = "Swiftthistle", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Cleric's Elixir", outputQty = 1, mats = {
        { name = "Wintersbite", qty = 2 },
        { name = "Firebloom", qty = 2 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Elixir of Strength", outputQty = 1, mats = {
        { name = "Wild Steelbloom", qty = 3 },
        { name = "Goldthorn", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Greater Mageblood Elixir", outputQty = 1, mats = {
        { name = "Blindweed", qty = 2 },
        { name = "Arthas' Tears", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Draught of Water Walking", outputQty = 1, mats = {
        { name = "Blackmouth Oil", qty = 1 },
        { name = "Liferoot", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Troll's Blood Elixir", outputQty = 1, mats = {
        { name = "Liferoot", qty = 1 },
        { name = "Bruiseweed", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Greater Cleric's Elixir", outputQty = 1, mats = {
        { name = "Arthas' Tears", qty = 2 },
        { name = "Purple Lotus", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Distilled Firewater", outputQty = 1, mats = {
        { name = "Wintersbite", qty = 4 },
        { name = "Gromsblood", qty = 1 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Elixir of the Phalanx", outputQty = 1, mats = {
        { name = "Golden Sansam", qty = 2 },
        { name = "Sungrass", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Major Discolored Healing Potion", outputQty = 1, mats = {
        { name = "Plaguebloom", qty = 1 },
        { name = "Murloc Eye", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Alchemist's Stone", outputQty = 1, mats = {
        { name = "Essence of Fire", qty = 8 },
        { name = "Essence of Earth", qty = 8 },
        { name = "Essence of Air", qty = 8 },
        { name = "Essence of Water", qty = 8 },
        { name = "Living Essence", qty = 8 },
        { name = "Black Vitriol", qty = 2 },
        { name = "Black Lotus", qty = 4 },
    }},
    { name = "Elixir of the Whale", outputQty = 1, mats = {
        { name = "Dreamfoil", qty = 2 },
        { name = "Gromsblood", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Transmute: Legionite", outputQty = 1, mats = {
        { name = "Heavy Thorium Bar", qty = 1 },
        { name = "Fel Crystal", qty = 1 },
    }},
    { name = "Elixir of the Owl", outputQty = 1, mats = {
        { name = "Dreamfoil", qty = 3 },
        { name = "Mountain Silversage", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Elixir of Nature Power", outputQty = 1, mats = {
        { name = "Golden Sansam", qty = 3 },
        { name = "Sungrass", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Major Spellblasting Potion", outputQty = 1, mats = {
        { name = "Dreamfoil", qty = 2 },
        { name = "Mountain Silversage", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Major Frenzy Potion", outputQty = 1, mats = {
        { name = "Plaguebloom", qty = 2 },
        { name = "Blindweed", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Blessed Moonwell Water", outputQty = 1, mats = {
        { name = "Peculiar Fungus", qty = 1 },
        { name = "Black Lotus", qty = 12 },
        { name = "Dreamfoil", qty = 32 },
    }},
    { name = "Blueprint: Alchemy Laboratory", outputQty = 1, mats = {
        { name = "Lich's Index Finger", qty = 1 },
        { name = "Dreamfoil", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Elixir of the Grizzly", outputQty = 1, mats = {
        { name = "Gromsblood", qty = 2 },
        { name = "Blindweed", qty = 1 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Flask of Natural Accuracy", outputQty = 1, mats = {
        { name = "Death Lotus", qty = 1 },
        { name = "Demonsage", qty = 12 },
        { name = "Golden Sansam", qty = 9 },
        { name = "Imbued Vial", qty = 1 },
    }},
    { name = "Flask of Natural Aggression", outputQty = 1, mats = {
        { name = "Death Lotus", qty = 1 },
        { name = "Demonsage", qty = 18 },
        { name = "Mountain Silversage", qty = 6 },
        { name = "Imbued Vial", qty = 1 },
    }},
    { name = "Flask of Natural Precision", outputQty = 1, mats = {
        { name = "Death Lotus", qty = 1 },
        { name = "Marefoil", qty = 12 },
        { name = "Dreamfoil", qty = 9 },
        { name = "Imbued Vial", qty = 1 },
    }},
    { name = "Flask of Natural Swiftness", outputQty = 1, mats = {
        { name = "Death Lotus", qty = 1 },
        { name = "Marefoil", qty = 18 },
        { name = "Icecap", qty = 6 },
        { name = "Imbued Vial", qty = 1 },
    }},
}

-- ============================================================================
-- Column B: Blacksmithing Plans
-- ============================================================================
recipesByProfession["Blacksmithing"] = {
    -- Standard Classic WoW Recipes
    { name = "Elemental Sharpening Stone", outputQty = 1, mats = {
        { name = "Elemental Earth", qty = 2 },
        { name = "Dense Stone", qty = 3 },
    }},
    { name = "Lionheart Helm", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 80 },
        { name = "Arcanite Bar", qty = 12 },
        { name = "Wicked Claw", qty = 40 },
        { name = "Blue Sapphire", qty = 10 },
        { name = "Azerothian Diamond", qty = 4 },
    }},
    { name = "Thorium Shield Spike", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 4 },
        { name = "Dense Grinding Stone", qty = 4 },
        { name = "Essence of Earth", qty = 2 },
    }},
    { name = "Persuader", outputQty = 1, mats = {
        { name = "Arcanite Bar", qty = 15 },
        { name = "Dark Iron Bar", qty = 10 },
        { name = "Enchanted Leather", qty = 4 },
        { name = "Righteous Orb", qty = 2 },
        { name = "Essence of Undeath", qty = 6 },
    }},
    { name = "Mithril Spurs", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 4 },
        { name = "Solid Grinding Stone", qty = 3 },
    }},
    { name = "Ebon Shiv", outputQty = 1, mats = {
        { name = "Truesilver Bar", qty = 6 },
        { name = "Mithril Bar", qty = 12 },
        { name = "Star Ruby", qty = 2 },
        { name = "Flask of Big Mojo", qty = 4 },
        { name = "Thick Leather", qty = 2 },
    }},
    { name = "Steel Weapon Chain", outputQty = 1, mats = {
        { name = "Steel Bar", qty = 8 },
        { name = "Heavy Grinding Stone", qty = 2 },
        { name = "Heavy Leather", qty = 4 },
    }},
    { name = "Titanic Leggings", outputQty = 1, mats = {
        { name = "Arcanite Bar", qty = 12 },
        { name = "Enchanted Thorium Bar", qty = 20 },
        { name = "Flask of the Titans", qty = 2 },
        { name = "Essence of Earth", qty = 10 },
    }},
    { name = "Mithril Shield Spike", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 4 },
        { name = "Truesilver Bar", qty = 2 },
        { name = "Solid Grinding Stone", qty = 4 },
    }},
    { name = "Orcish War Leggings", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 12 },
        { name = "Elemental Earth", qty = 1 },
    }},
    { name = "Moonsteel Broadsword", outputQty = 1, mats = {
        { name = "Steel Bar", qty = 8 },
        { name = "Heavy Grinding Stone", qty = 2 },
        { name = "Lesser Moonstone", qty = 3 },
        { name = "Strong Flux", qty = 2 },
        { name = "Heavy Leather", qty = 3 },
    }},
    { name = "Demon Forged Breastplate", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 40 },
        { name = "Blue Sapphire", qty = 4 },
        { name = "Star Ruby", qty = 4 },
        { name = "Demonic Rune", qty = 10 },
    }},
    { name = "Iron Shield Spike", outputQty = 1, mats = {
        { name = "Iron Bar", qty = 6 },
        { name = "Coarse Grinding Stone", qty = 4 },
    }},
    { name = "Massive Iron Axe", outputQty = 1, mats = {
        { name = "Iron Bar", qty = 14 },
        { name = "Heavy Grinding Stone", qty = 2 },
        { name = "Strong Flux", qty = 2 },
        { name = "Gold Bar", qty = 4 },
        { name = "Heavy Leather", qty = 2 },
    }},
    { name = "Thorium Bracers", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 12 },
        { name = "Star Ruby", qty = 4 },
    }},
    { name = "Imperial Plate Bracers", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 20 },
        { name = "Star Ruby", qty = 1 },
    }},
    { name = "Solid Iron Maul", outputQty = 1, mats = {
        { name = "Iron Bar", qty = 8 },
        { name = "Heavy Grinding Stone", qty = 1 },
        { name = "Strong Flux", qty = 1 },
        { name = "Heavy Leather", qty = 2 },
    }},
    { name = "Thorium Leggings", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 26 },
        { name = "Star Ruby", qty = 4 },
    }},
    { name = "Dawnbringer Shoulders", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 20 },
        { name = "Arcanite Bar", qty = 4 },
        { name = "Essence of Water", qty = 2 },
        { name = "Essence of Air", qty = 2 },
        { name = "Righteous Orb", qty = 1 },
    }},
    { name = "Ornate Thorium Handaxe", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 20 },
        { name = "Huge Emerald", qty = 2 },
        { name = "Large Opal", qty = 2 },
        { name = "Dense Grinding Stone", qty = 2 },
        { name = "Rugged Leather", qty = 4 },
    }},
    { name = "Dazzling Mithril Rapier", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 14 },
        { name = "Aquamarine", qty = 1 },
        { name = "Lesser Moonstone", qty = 2 },
        { name = "Iridescent Pearl", qty = 2 },
        { name = "Mageweave Cloth", qty = 2 },
    }},
    { name = "Enchanted Thorium Helm", outputQty = 1, mats = {
        { name = "Enchanted Thorium Bar", qty = 24 },
        { name = "Arcanite Bar", qty = 6 },
        { name = "Essence of Earth", qty = 6 },
        { name = "Azerothian Diamond", qty = 2 },
        { name = "Large Opal", qty = 1 },
    }},
    { name = "Golden Scale Boots", outputQty = 1, mats = {
        { name = "Steel Bar", qty = 10 },
        { name = "Gold Bar", qty = 4 },
        { name = "Heavy Grinding Stone", qty = 4 },
        { name = "Citrine", qty = 1 },
        { name = "Heavy Leather", qty = 2 },
    }},
    { name = "Runed Mithril Hammer", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 18 },
        { name = "Core of Earth", qty = 4 },
        { name = "Solid Grinding Stone", qty = 2 },
        { name = "Thick Leather", qty = 4 },
    }},
    { name = "Inlaid Mithril Cylinder", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 5 },
        { name = "Gold Bar", qty = 1 },
        { name = "Truesilver Bar", qty = 1 },
    }},

    -- Confirmed WoW Forever Recipes
    { name = "Enriched Thorium Breastplate", outputQty = 1, mats = {
        { name = "Legionite Bar", qty = 8 },
        { name = "Heavy Thorium Bar", qty = 24 },
        { name = "Essence of Air", qty = 4 },
        { name = "Essence of Fire", qty = 4 },
        { name = "Azerothium Bar", qty = 4 },
    }},
    { name = "Mithril Plate Bracers", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 8 },
        { name = "Citrine", qty = 2 },
    }},
    { name = "Blueprint: Anvil", outputQty = 1, mats = {
        { name = "Bronze Bar", qty = 5 },
        { name = "Coarse Grinding Stone", qty = 2 },
        { name = "Medium Leather", qty = 2 },
    }},
    { name = "Edge of Winter", outputQty = 1, mats = {
        { name = "Steel Bar", qty = 10 },
        { name = "Frost Oil", qty = 1 },
        { name = "Elemental Water", qty = 2 },
    }},
    { name = "Evergreen Shield", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 2 },
    }},

    -- WoW Forever Blacksmithing Recipes (Populated)
    { name = "Crusader's Silvered Chain Helm", outputQty = 1, mats = {
        { name = "Bronze Bar", qty = 15 },
        { name = "Coarse Grinding Stone", qty = 6 },
        { name = "Silver Bar", qty = 4 },
        { name = "Pristine Leather", qty = 4 },
        { name = "Lesser Magic Essence", qty = 6 },
    } },
    { name = "Veteran's Silvered Chain Helm", outputQty = 1, mats = {
        { name = "Bronze Bar", qty = 15 },
        { name = "Coarse Grinding Stone", qty = 6 },
        { name = "Silver Bar", qty = 4 },
        { name = "Pristine Leather", qty = 4 },
        { name = "Small Lustrous Pearl", qty = 6 },
    } },
    { name = "Crusader's Chain Helm", outputQty = 1, mats = {
        { name = "Bronze Bar", qty = 8 },
        { name = "Coarse Grinding Stone", qty = 2 },
        { name = "Lesser Magic Essence", qty = 6 },
    } },
    { name = "Shining Mithril Breastplate", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 8 },
        { name = "Truesilver Bar", qty = 9 },
        { name = "Heavy Grinding Stone", qty = 2 },
        { name = "Black Pearl", qty = 2 },
    } },
    { name = "Justicar's Boots", outputQty = 1, mats = {
        { name = "Steel Bar", qty = 4 },
        { name = "Heavy Grinding Stone", qty = 4 },
        { name = "Globe of Water", qty = 4 },
    } },
    { name = "Justicar's Pauldrons", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 12 },
        { name = "Solid Grinding Stone", qty = 2 },
        { name = "Sandpaper", qty = 6 },
        { name = "Sulfuric Acid", qty = 4 },
        { name = "Globe of Water", qty = 4 },
        { name = "Large Glowing Shard", qty = 1 },
    } },
    { name = "Warder's Pauldrons", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 12 },
        { name = "Solid Grinding Stone", qty = 2 },
        { name = "Sandpaper", qty = 6 },
        { name = "Sulfuric Acid", qty = 4 },
        { name = "Black Pearl", qty = 4 },
        { name = "Large Glowing Shard", qty = 1 },
    } },
    { name = "Shining Mithril Helm", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 8 },
        { name = "Truesilver Bar", qty = 9 },
        { name = "Heavy Grinding Stone", qty = 2 },
        { name = "Core of Earth", qty = 1 },
    } },
    { name = "Warder's Wristguard", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 10 },
        { name = "Solid Grinding Stone", qty = 2 },
        { name = "Sandpaper", qty = 6 },
        { name = "Sulfuric Acid", qty = 4 },
        { name = "Black Pearl", qty = 3 },
    } },
    { name = "Blessed Plate Boots", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 24 },
        { name = "Blue Sapphire", qty = 1 },
        { name = "Rugged Leather", qty = 6 },
    } },
    { name = "Blessed Plate Pauldrons", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 20 },
        { name = "Blue Sapphire", qty = 1 },
        { name = "Rugged Leather", qty = 6 },
    } },
    { name = "Warder's Sabatons", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 12 },
        { name = "Solid Grinding Stone", qty = 3 },
        { name = "Sandpaper", qty = 4 },
        { name = "Sulfuric Acid", qty = 4 },
        { name = "Black Pearl", qty = 3 },
        { name = "Pristine Leather", qty = 4 },
    } },
    { name = "Blessed Plate Gauntlet", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 20 },
        { name = "Blue Sapphire", qty = 2 },
    } },
    { name = "Warder's Gloves", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 8 },
        { name = "Solid Grinding Stone", qty = 4 },
        { name = "Pristine Leather", qty = 4 },
    } },
    { name = "Warder's Waistguard", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 16 },
        { name = "Solid Grinding Stone", qty = 4 },
        { name = "Sandpaper", qty = 6 },
        { name = "Sulfuric Acid", qty = 6 },
        { name = "Black Pearl", qty = 5 },
    } },
    { name = "Blessed Plate Bracers", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 16 },
        { name = "Blue Sapphire", qty = 1 },
    } },
    { name = "Girdle of the Dawn", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 8 },
        { name = "Truesilver Bar", qty = 6 },
        { name = "Righteous Orb", qty = 1 },
    } },
    { name = "Blessed Plate Leggings", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 40 },
        { name = "Blue Sapphire", qty = 2 },
    } },
    { name = "Bold Dirk", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 30 },
        { name = "Essence of Air", qty = 4 },
        { name = "Azerothium Bar", qty = 10 },
        { name = "Rugged Leather", qty = 4 },
    } },
    { name = "Blessed Plate Helm", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 30 },
        { name = "Blue Sapphire", qty = 2 },
    } },
    { name = "Blessed Plate Chest", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 36 },
        { name = "Blue Sapphire", qty = 2 },
    } },
    { name = "Blueprint: Master Forge", outputQty = 1, mats = {
        { name = "Golem Heart", qty = 1 },
        { name = "Thorium Bar", qty = 5 },
        { name = "Rugged Leather", qty = 2 },
    } },
    { name = "Breastplate of Salvation", outputQty = 1, mats = {
        { name = "Legionite Bar", qty = 12 },
        { name = "Thorium Bar", qty = 80 },
        { name = "Blue Sapphire", qty = 10 },
        { name = "Azerothian Diamond", qty = 4 },
        { name = "Demonic Rune", qty = 20 },
    } },
    { name = "Champion's Legplates", outputQty = 1, mats = {
        { name = "Legionite Bar", qty = 12 },
        { name = "Heavy Thorium Bar", qty = 20 },
        { name = "Essence of Air", qty = 10 },
        { name = "Flask of Supreme Power", qty = 2 },
    } },
    { name = "Enriched Thorium Helm", outputQty = 1, mats = {
        { name = "Legionite Bar", qty = 6 },
        { name = "Heavy Thorium Bar", qty = 10 },
        { name = "Essence of Fire", qty = 6 },
        { name = "Azerothium Bar", qty = 3 },
    } },
    { name = "Forest Defender's Axe", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 4 },
        { name = "Legionite Bar", qty = 1 },
        { name = "Heavy Thorium Bar", qty = 20 },
    } },
    { name = "Greenhammer", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 2 },
        { name = "Legionite Bar", qty = 1 },
        { name = "Heavy Thorium Bar", qty = 16 },
    } },
    { name = "Ironwood Blade", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 2 },
        { name = "Legionite Bar", qty = 1 },
        { name = "Heavy Thorium Bar", qty = 14 },
    } },
    { name = "Legionite Glaive", outputQty = 1, mats = {
        { name = "Legionite Bar", qty = 15 },
        { name = "Heavy Thorium Bar", qty = 6 },
        { name = "Azerothium Bar", qty = 10 },
        { name = "Torbernite", qty = 4 },
        { name = "Death Lotus", qty = 1 },
    } },
    { name = "Legplates of Glory", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 5 },
        { name = "Arcanite Bar", qty = 4 },
        { name = "Heavy Thorium Bar", qty = 18 },
        { name = "Elemental Flux", qty = 1 },
    } },
    { name = "Martyr's Legplates", outputQty = 1, mats = {
        { name = "Legionite Bar", qty = 12 },
        { name = "Heavy Thorium Bar", qty = 20 },
        { name = "Essence of Fire", qty = 10 },
        { name = "Flask of Distilled Wisdom", qty = 2 },
    } },
    { name = "Sageblade", outputQty = 1, mats = {
        { name = "Arcanite Bar", qty = 12 },
        { name = "Nexus Crystal", qty = 2 },
        { name = "Flask of Supreme Power", qty = 2 },
        { name = "Enchanted Leather", qty = 4 },
    } },
    { name = "Stalwart Helm", outputQty = 1, mats = {
        { name = "Legionite Bar", qty = 12 },
        { name = "Thorium Bar", qty = 80 },
        { name = "Star Ruby", qty = 10 },
        { name = "Azerothian Diamond", qty = 4 },
        { name = "Black Pearl", qty = 20 },
    } },
    { name = "Stormcarver", outputQty = 1, mats = {
        { name = "Legionite Bar", qty = 20 },
        { name = "Azerothium Bar", qty = 10 },
        { name = "Dense Grinding Stone", qty = 2 },
    } },
}

-- ============================================================================
-- Column C: Cooking Recipes
-- ============================================================================
recipesByProfession["Cooking"] = {
    -- Standard Classic WoW Recipes
    { name = "Gingerbread Cookie", outputQty = 1, mats = {
        { name = "Small Egg", qty = 1 },
        { name = "Holiday Spices", qty = 1 },
    }},
    { name = "Dragonbreath Chili", outputQty = 1, mats = {
        { name = "Mystery Meat", qty = 1 },
        { name = "Small Flame Sac", qty = 1 },
        { name = "Hot Spices", qty = 1 },
    }},
    { name = "Longjaw Mud Snapper", outputQty = 1, mats = {
        { name = "Raw Longjaw Mud Snapper", qty = 1 },
    }},
    { name = "Spotted Yellowtail", outputQty = 1, mats = {
        { name = "Raw Spotted Yellowtail", qty = 1 },
    }},
    { name = "Bristle Whisker Catfish", outputQty = 1, mats = {
        { name = "Raw Bristle Whisker Catfish", qty = 1 },
    }},
    { name = "Mithril Head Trout", outputQty = 1, mats = {
        { name = "Raw Mithril Head Trout", qty = 1 },
    }},
    { name = "Baked Salmon", outputQty = 1, mats = {
        { name = "Raw Whitescale Salmon", qty = 1 },
        { name = "Soothing Spices", qty = 1 },
    }},
    { name = "Filet of Redgill", outputQty = 1, mats = {
        { name = "Raw Redgill", qty = 1 },
    }},
    { name = "Brilliant Smallfish", outputQty = 1, mats = {
        { name = "Raw Brilliant Smallfish", qty = 1 },
    }},
    { name = "Poached Sunscale Salmon", outputQty = 1, mats = {
        { name = "Raw Sunscale Salmon", qty = 1 },
    }},
    { name = "Rockscale Cod", outputQty = 1, mats = {
        { name = "Raw Rockscale Cod", qty = 1 },
    }},
    { name = "Nightfin Soup", outputQty = 1, mats = {
        { name = "Raw Nightfin Snapper", qty = 1 },
        { name = "Refreshing Spring Water", qty = 1 },
    }},
    { name = "Hot Wolf Ribs", outputQty = 1, mats = {
        { name = "Red Wolf Meat", qty = 1 },
        { name = "Hot Spices", qty = 1 },
    }},
    { name = "Slitherskin Mackerel", outputQty = 1, mats = {
        { name = "Raw Slitherskin Mackerel", qty = 1 },
    }},
    { name = "Mightfish Steak", outputQty = 1, mats = {
        { name = "Raw Mightfish", qty = 1 },
        { name = "Hot Spices", qty = 1 },
        { name = "Soothing Spices", qty = 1 },
    }},
    { name = "Undermine Clam Chowder", outputQty = 2, mats = {
        { name = "Zesty Clam Meat", qty = 2 },
        { name = "Hot Spices", qty = 1 },
        { name = "Ice Cold Milk", qty = 1 },
    }},
    { name = "Grilled Squid", outputQty = 1, mats = {
        { name = "Winter Squid", qty = 1 },
        { name = "Soothing Spices", qty = 1 },
    }},
    { name = "Thistle Tea", outputQty = 1, mats = {
        { name = "Swiftthistle", qty = 1 },
        { name = "Refreshing Spring Water", qty = 1 },
    }},
    { name = "Tender Wolf Steak", outputQty = 1, mats = {
        { name = "Tender Wolf Meat", qty = 1 },
        { name = "Soothing Spices", qty = 1 },
    }},
    { name = "Cooked Glossy Mightfish", outputQty = 1, mats = {
        { name = "Raw Glossy Mightfish", qty = 1 },
        { name = "Soothing Spices", qty = 1 },
    }},
    { name = "Savory Deviate Delight", outputQty = 1, mats = {
        { name = "Deviate Fish", qty = 1 },
        { name = "Mild Spices", qty = 1 },
    }},
    { name = "Egg Nog", outputQty = 1, mats = {
        { name = "Small Egg", qty = 1 },
        { name = "Ice Cold Milk", qty = 1 },
        { name = "Holiday Spirits", qty = 1 },
        { name = "Holiday Spices", qty = 1 },
    }},
    { name = "Jungle Stew", outputQty = 2, mats = {
        { name = "Tiger Meat", qty = 1 },
        { name = "Refreshing Spring Water", qty = 1 },
        { name = "Shiny Red Apple", qty = 2 },
    }},
    { name = "Curiously Tasty Omelet", outputQty = 1, mats = {
        { name = "Raptor Egg", qty = 1 },
        { name = "Hot Spices", qty = 1 },
    }},
    { name = "Sagefish Delight", outputQty = 1, mats = {
        { name = "Raw Greater Sagefish", qty = 1 },
        { name = "Hot Spices", qty = 1 },
    }},
    { name = "Roast Raptor", outputQty = 1, mats = {
        { name = "Raptor Flesh", qty = 1 },
        { name = "Hot Spices", qty = 1 },
    }},
    { name = "Rainbow Fin Albacore", outputQty = 1, mats = {
        { name = "Raw Rainbow Fin Albacore", qty = 1 },
    }},
    { name = "Kaldorei Spider Kabob", outputQty = 1, mats = {
        { name = "Small Spider Leg", qty = 1 },
    }},
    { name = "Smoked Sagefish", outputQty = 1, mats = {
        { name = "Raw Sagefish", qty = 1 },
        { name = "Mild Spices", qty = 1 },
    }},
    { name = "Carrion Surprise", outputQty = 1, mats = {
        { name = "Mystery Meat", qty = 1 },
        { name = "Hot Spices", qty = 1 },
    }},
    { name = "Smoked Bear Meat", outputQty = 1, mats = {
        { name = "Bear Meat", qty = 1 },
    }},
    { name = "Dirge's Kickin' Chimaerok Chops", outputQty = 5, mats = {
        { name = "Hot Spices", qty = 1 },
        { name = "Goblin Rocket Fuel", qty = 1 },
        { name = "Deeprock Salt", qty = 1 },
        { name = "Chimaerok Tenderloin", qty = 1 },
    }},
    { name = "Monster Omelet", outputQty = 1, mats = {
        { name = "Giant Egg", qty = 1 },
        { name = "Soothing Spices", qty = 2 },
    }},
    { name = "Heavy Crocolisk Stew", outputQty = 1, mats = {
        { name = "Tender Crocolisk Meat", qty = 2 },
        { name = "Soothing Spices", qty = 1 },
    }},
    { name = "Mystery Stew", outputQty = 1, mats = {
        { name = "Mystery Meat", qty = 1 },
        { name = "Skin of Dwarven Stout", qty = 1 },
    }},
    { name = "Strider Stew", outputQty = 2, mats = {
        { name = "Strider Meat", qty = 1 },
        { name = "Shiny Red Apple", qty = 1 },
    }},
    { name = "Lean Wolf Steak", outputQty = 1, mats = {
        { name = "Lean Wolf Flank", qty = 1 },
        { name = "Mild Spices", qty = 1 },
    }},
    { name = "Big Bear Steak", outputQty = 1, mats = {
        { name = "Big Bear Meat", qty = 1 },
        { name = "Hot Spices", qty = 1 },
    }},
    { name = "Barbecued Buzzard Wing", outputQty = 1, mats = {
        { name = "Buzzard Wing", qty = 1 },
        { name = "Hot Spices", qty = 1 },
    }},
    { name = "Clam Chowder", outputQty = 1, mats = {
        { name = "Clam Meat", qty = 1 },
        { name = "Ice Cold Milk", qty = 1 },
        { name = "Mild Spices", qty = 1 },
    }},

    -- WoW Forever Cooking Recipes (Populated)
    { name = "Recipe: Sage's Tea", outputQty = 1, mats = {
        { name = "Morning Glory Dew", qty = 1 },
        { name = "Mountain Silversage", qty = 2 },
    } },
    { name = "Blueprint: Iron Oven", outputQty = 1, mats = {
        { name = "Simple Flour", qty = 10 },
        { name = "Refreshing Spring Water", qty = 5 },
        { name = "Soothing Spices", qty = 4 },
    } },
    { name = "Recipe: Flank au Poivre", outputQty = 1, mats = {
        { name = "Red Wolf Meat", qty = 3 },
        { name = "Soothing Spices", qty = 3 },
    } },
    { name = "Recipe: Swiftstrike Steak", outputQty = 1, mats = {
        { name = "Tiger Meat", qty = 3 },
        { name = "Soothing Spices", qty = 2 },
    } },
    { name = "Recipe: Clam Linguine", outputQty = 1, mats = {
        { name = "Zesty Clam Meat", qty = 3 },
        { name = "Soothing Spices", qty = 4 },
    } },
    { name = "Blueprint: Journeyman Campfire", outputQty = 1, mats = {
        { name = "Star Wood", qty = 1 },
    } },
    { name = "Recipe: Briny Seafood Stew", outputQty = 1, mats = {
        { name = "Murloc Eye", qty = 2 },
        { name = "Tender Crab Meat", qty = 1 },
        { name = "Hot Spices", qty = 1 },
    } },
    { name = "Recipe: Savory Turtle Stew", outputQty = 1, mats = {
        { name = "Turtle Meat", qty = 3 },
        { name = "Soothing Spices", qty = 3 },
    } },
    { name = "Blueprint: Expert Campfire", outputQty = 1, mats = {
        { name = "Thick Logs", qty = 1 },
    } },
    { name = "Recipe: Bear Bruscitti", outputQty = 1, mats = {
        { name = "Big Bear Meat", qty = 3 },
        { name = "Soothing Spices", qty = 3 },
    } },
    { name = "Recipe: Lobster Stew", outputQty = 1, mats = {
        { name = "Darkclaw Lobster", qty = 1 },
        { name = "Refreshing Spring Water", qty = 1 },
    } },
    { name = "Recipe: Savory Stag Sliders", outputQty = 1, mats = {
        { name = "Stag Meat", qty = 2 },
        { name = "Hot Spices", qty = 3 },
    } },
    { name = "Recipe: Wicked Smoothie", outputQty = 1, mats = {
        { name = "Morning Glory Dew", qty = 1 },
        { name = "Soothing Spices", qty = 4 },
        { name = "Wicked Claw", qty = 1 },
    } },
    { name = "Recipe: Bat Hachee", outputQty = 1, mats = {
        { name = "Meaty Bat Wing", qty = 3 },
        { name = "Soothing Spices", qty = 2 },
    } },
    { name = "Recipe: Savory Whimsyfin Delight", outputQty = 1, mats = {
        { name = "Whimsyfin", qty = 1 },
        { name = "Mild Spices", qty = 1 },
    } },
    { name = "Recipe: Steaming Stag Steak", outputQty = 1, mats = {
        { name = "Stag Meat", qty = 3 },
        { name = "Soothing Spices", qty = 4 },
    } },
    { name = "Recipe: Sunny Tea", outputQty = 1, mats = {
        { name = "Moonberry Juice", qty = 1 },
        { name = "Sungrass", qty = 2 },
    } },
    { name = "Recipe: Prehistoric Pulled Raptor", outputQty = 1, mats = {
        { name = "Raptor Flesh", qty = 3 },
        { name = "Soothing Spices", qty = 4 },
    } },
    { name = "Recipe: Plated Armorfish", outputQty = 1, mats = {
        { name = "Raw Plated Armorfish", qty = 1 },
        { name = "Soothing Spices", qty = 1 },
    } },
    { name = "Recipe: Soaring Pamplona", outputQty = 1, mats = {
        { name = "Buzzard Wing", qty = 3 },
        { name = "Soothing Spices", qty = 3 },
    } },
    { name = "Blueprint: Cookie's Feast", outputQty = 1, mats = {
        { name = "Mystery Meat", qty = 2 },
        { name = "Heavy Kodo Meat", qty = 1 },
        { name = "Soothing Spices", qty = 1 },
    } },
    { name = "Recipe: Triage Tea", outputQty = 1, mats = {
        { name = "Sweet Nectar", qty = 1 },
        { name = "Fadeleaf", qty = 2 },
    } },
    { name = "Recipe: Plain Ol' Paletusk", outputQty = 1, mats = {
        { name = "Chunk of Boar Meat", qty = 2 },
        { name = "Mild Spices", qty = 1 },
    } },
}

-- ============================================================================
-- Column D: Enchanting Formulae
-- ============================================================================
recipesByProfession["Enchanting"] = {
    -- Standard Classic WoW Formulae
    { name = "Enchant Weapon - Crusader", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 4 },
        { name = "Righteous Orb", qty = 2 },
    }},
    { name = "Enchant Boots - Minor Speed", outputQty = 1, mats = {
        { name = "Small Radiant Shard", qty = 1 },
        { name = "Aquamarine", qty = 1 },
        { name = "Lesser Nether Essence", qty = 1 },
    }},
    { name = "Enchant Weapon - Spell Power", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 4 },
        { name = "Greater Eternal Essence", qty = 12 },
        { name = "Essence of Fire", qty = 4 },
        { name = "Essence of Water", qty = 4 },
        { name = "Essence of Air", qty = 4 },
        { name = "Golden Pearl", qty = 2 },
    }},
    { name = "Enchant Chest - Greater Stats", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 4 },
        { name = "Illusion Dust", qty = 15 },
        { name = "Greater Eternal Essence", qty = 10 },
    }},
    { name = "Enchant Weapon - Fiery Weapon", outputQty = 1, mats = {
        { name = "Small Radiant Shard", qty = 4 },
        { name = "Essence of Fire", qty = 1 },
    }},
    { name = "Runed Arcanite Rod", outputQty = 1, mats = {
        { name = "Arcanite Rod", qty = 1 },
        { name = "Golden Pearl", qty = 1 },
        { name = "Illusion Dust", qty = 10 },
        { name = "Greater Eternal Essence", qty = 4 },
        { name = "Small Brilliant Shard", qty = 4 },
        { name = "Large Brilliant Shard", qty = 2 },
    }},
    { name = "Enchant Weapon - Winter's Might", outputQty = 1, mats = {
        { name = "Greater Mystic Essence", qty = 3 },
        { name = "Vision Dust", qty = 3 },
        { name = "Large Glowing Shard", qty = 1 },
        { name = "Wintersbite", qty = 2 },
    }},
    { name = "Enchant Cloak - Superior Defense", outputQty = 1, mats = {
        { name = "Illusion Dust", qty = 8 },
    }},
    { name = "Enchant Shield - Greater Stamina", outputQty = 1, mats = {
        { name = "Dream Dust", qty = 10 },
    }},
    { name = "Enchant Cloak - Agility", outputQty = 1, mats = {
        { name = "Lesser Eternal Essence", qty = 3 },
    }},
    { name = "Enchant Bracer - Superior Strength", outputQty = 1, mats = {
        { name = "Illusion Dust", qty = 6 },
        { name = "Greater Eternal Essence", qty = 6 },
    }},
    { name = "Lesser Mana Oil", outputQty = 1, mats = {
        { name = "Dream Dust", qty = 3 },
        { name = "Purple Lotus", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Enchant Bracer - Superior Agility", outputQty = 1, mats = {
        { name = "Illusion Dust", qty = 6 },
        { name = "Greater Eternal Essence", qty = 6 },
    }},
    { name = "Wizard Oil", outputQty = 1, mats = {
        { name = "Illusion Dust", qty = 3 },
        { name = "Firebloom", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
    }},
    { name = "Enchant Bracer - Healing Power", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 2 },
        { name = "Greater Eternal Essence", qty = 4 },
        { name = "Illusion Dust", qty = 20 },
        { name = "Living Essence", qty = 6 },
    }},
    { name = "Enchant Gloves - Greater Agility", outputQty = 1, mats = {
        { name = "Lesser Eternal Essence", qty = 3 },
        { name = "Illusion Dust", qty = 3 },
    }},
    { name = "Enchant 2H Weapon - Agility", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 10 },
        { name = "Greater Eternal Essence", qty = 6 },
        { name = "Illusion Dust", qty = 14 },
        { name = "Essence of Air", qty = 4 },
    }},
    { name = "Enchant Boots - Greater Agility", outputQty = 1, mats = {
        { name = "Greater Eternal Essence", qty = 8 },
    }},
    { name = "Enchant Gloves - Greater Strength", outputQty = 1, mats = {
        { name = "Lesser Eternal Essence", qty = 4 },
        { name = "Illusion Dust", qty = 4 },
    }},
    { name = "Enchant Weapon - Healing Power", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 4 },
        { name = "Greater Eternal Essence", qty = 8 },
        { name = "Living Essence", qty = 6 },
        { name = "Essence of Water", qty = 6 },
        { name = "Righteous Orb", qty = 1 },
    }},
    { name = "Enchant Bracer - Greater Agility", outputQty = 1, mats = {
        { name = "Dream Dust", qty = 2 },
        { name = "Greater Nether Essence", qty = 1 },
    }},
    { name = "Enchant Cloak - Greater Resistance", outputQty = 1, mats = {
        { name = "Lesser Eternal Essence", qty = 2 },
        { name = "Heart of Fire", qty = 1 },
        { name = "Core of Earth", qty = 1 },
        { name = "Globe of Water", qty = 1 },
        { name = "Breath of Wind", qty = 1 },
        { name = "Ichor of Undeath", qty = 1 },
    }},
    { name = "Lesser Wizard Oil", outputQty = 1, mats = {
        { name = "Vision Dust", qty = 3 },
        { name = "Stranglekelp", qty = 2 },
        { name = "Leaded Vial", qty = 1 },
    }},
    { name = "Enchant Gloves - Healing Power", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 3 },
        { name = "Greater Eternal Essence", qty = 8 },
        { name = "Living Essence", qty = 1 },
    }},
    { name = "Brilliant Mana Oil", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 2 },
        { name = "Purple Lotus", qty = 3 },
        { name = "Imbued Vial", qty = 1 },
    }},
    { name = "Brilliant Wizard Oil", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 2 },
        { name = "Firebloom", qty = 3 },
        { name = "Imbued Vial", qty = 1 },
    }},
    { name = "Enchant Weapon - Agility", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 6 },
        { name = "Greater Eternal Essence", qty = 6 },
        { name = "Illusion Dust", qty = 4 },
        { name = "Essence of Air", qty = 2 },
    }},
    { name = "Enchant Cloak - Minor Agility", outputQty = 1, mats = {
        { name = "Lesser Astral Essence", qty = 1 },
    }},
    { name = "Enchant Shield - Lesser Block", outputQty = 1, mats = {
        { name = "Greater Mystic Essence", qty = 2 },
        { name = "Vision Dust", qty = 2 },
        { name = "Large Glowing Shard", qty = 1 },
    }},
    { name = "Enchant Bracer - Superior Stamina", outputQty = 1, mats = {
        { name = "Illusion Dust", qty = 15 },
    }},

    -- WoW Forever Enchanting Formulae (Populated)
    { name = "Polished Driftwood Icon", outputQty = 1, mats = {
        { name = "Large Glimmering Shard", qty = 1 },
        { name = "Greater Magic Essence", qty = 2 },
        { name = "Strange Dust", qty = 3 },
        { name = "Simple Wood", qty = 1 },
    } },
    { name = "Blueprint: Arcane Salvager", outputQty = 1, mats = {
        { name = "Vision Dust", qty = 2 },
        { name = "Lesser Nether Essence", qty = 1 },
    } },
    { name = "Enchant Weapon - Insight", outputQty = 1, mats = {
        { name = "Strange Dust", qty = 10 },
        { name = "Large Glimmering Shard", qty = 4 },
        { name = "Greater Astral Essence", qty = 4 },
        { name = "Pyrite", qty = 4 },
        { name = "Frilled Lichen", qty = 4 },
    } },
    { name = "Enchant Weapon - Recovery", outputQty = 1, mats = {
        { name = "Soul Dust", qty = 6 },
        { name = "Large Glimmering Shard", qty = 4 },
        { name = "Greater Astral Essence", qty = 6 },
        { name = "Pyrite", qty = 4 },
        { name = "Silver Ore", qty = 4 },
    } },
    { name = "Enchant Weapon - Revelation", outputQty = 1, mats = {
        { name = "Soul Dust", qty = 8 },
        { name = "Large Glimmering Shard", qty = 6 },
        { name = "Greater Astral Essence", qty = 2 },
        { name = "Cerulean Dye", qty = 2 },
        { name = "Sulfuric Acid", qty = 4 },
    } },
    { name = "Enchant Bracer - Lesser Healing Power", outputQty = 1, mats = {
        { name = "Lesser Mystic Essence", qty = 2 },
    } },
    { name = "Enchant 2H Weapon - Lesser Agility", outputQty = 1, mats = {
        { name = "Vision Dust", qty = 2 },
        { name = "Large Glowing Shard", qty = 1 },
        { name = "Lesser Nether Essence", qty = 1 },
    } },
    { name = "Enchant Necklace - Agility", outputQty = 1, mats = {
        { name = "Greater Nether Essence", qty = 2 },
        { name = "Large Radiant Shard", qty = 2 },
        { name = "Dream Dust", qty = 6 },
        { name = "Sulfuric Acid", qty = 4 },
        { name = "Magenta Dye", qty = 2 },
    } },
    { name = "Enchant Necklace - Deflection", outputQty = 1, mats = {
        { name = "Greater Nether Essence", qty = 8 },
        { name = "Large Radiant Shard", qty = 2 },
        { name = "Dream Dust", qty = 2 },
        { name = "Cerulean Dye", qty = 2 },
        { name = "Magenta Dye", qty = 2 },
    } },
    { name = "Enchant Necklace - Healing Power", outputQty = 1, mats = {
        { name = "Greater Nether Essence", qty = 3 },
        { name = "Large Radiant Shard", qty = 2 },
        { name = "Dream Dust", qty = 4 },
        { name = "Pyrite", qty = 4 },
        { name = "Rosecap", qty = 4 },
    } },
    { name = "Enchant Necklace - Spell Power", outputQty = 1, mats = {
        { name = "Greater Nether Essence", qty = 5 },
        { name = "Large Radiant Shard", qty = 2 },
        { name = "Dream Dust", qty = 8 },
        { name = "Cerulean Dye", qty = 2 },
        { name = "Magenta Dye", qty = 2 },
    } },
    { name = "Enchant Necklace - Strength", outputQty = 1, mats = {
        { name = "Greater Nether Essence", qty = 4 },
        { name = "Large Radiant Shard", qty = 2 },
        { name = "Dream Dust", qty = 10 },
        { name = "Sulfuric Acid", qty = 4 },
        { name = "Bauxite", qty = 4 },
    } },
    { name = "Enchant Gloves - Advanced Skinning", outputQty = 1, mats = {
        { name = "Dream Dust", qty = 2 },
        { name = "Cured Rugged Hide", qty = 1 },
    } },
    { name = "Brilliant Wand", outputQty = 1, mats = {
        { name = "Greater Eternal Essence", qty = 1 },
        { name = "Illusion Dust", qty = 3 },
        { name = "Large Brilliant Shard", qty = 2 },
        { name = "Star Wood", qty = 1 },
    } },
    { name = "Enchant Chest - Major Stamina", outputQty = 1, mats = {
        { name = "Illusion Dust", qty = 6 },
        { name = "Small Brilliant Shard", qty = 1 },
    } },
    { name = "Enchant Chest - Major Intellect", outputQty = 1, mats = {
        { name = "Greater Eternal Essence", qty = 3 },
        { name = "Small Brilliant Shard", qty = 1 },
    } },
    { name = "Enchant Gloves - Lotus Claw", outputQty = 1, mats = {
        { name = "Death Lotus", qty = 1 },
        { name = "Small Brilliant Shard", qty = 2 },
        { name = "Illusion Dust", qty = 12 },
        { name = "Lesser Eternal Essence", qty = 4 },
    } },
    { name = "Blueprint: Arcane Forge", outputQty = 1, mats = {
        { name = "Maker's Spark", qty = 1 },
        { name = "Large Brilliant Shard", qty = 2 },
        { name = "Greater Eternal Essence", qty = 4 },
    } },
    { name = "Enchant 2H Weapon - Mighty Healing Power", outputQty = 1, mats = {
        { name = "Fel Crystal", qty = 4 },
        { name = "Greater Eternal Essence", qty = 6 },
        { name = "Azerothium Bar", qty = 4 },
        { name = "Stranglevine", qty = 4 },
        { name = "Nexus Crystal", qty = 4 },
        { name = "Torbernite", qty = 4 },
    } },
    { name = "Enchant 2H Weapon - Mighty Spell Power", outputQty = 1, mats = {
        { name = "Fel Crystal", qty = 2 },
        { name = "Greater Eternal Essence", qty = 6 },
        { name = "Essence of Earth", qty = 4 },
        { name = "Essence of Undeath", qty = 4 },
        { name = "Nexus Crystal", qty = 2 },
        { name = "Torbernite", qty = 2 },
    } },
    { name = "Enchant 2H Weapon - Spellblasting", outputQty = 1, mats = {
        { name = "Nexus Crystal", qty = 3 },
        { name = "Illusion Dust", qty = 24 },
        { name = "Blood of Heroes", qty = 1 },
        { name = "Purple Lotus", qty = 6 },
    } },
    { name = "Enchant Bracer - Greater Spellpower", outputQty = 1, mats = {
        { name = "Greater Eternal Essence", qty = 3 },
        { name = "Illusion Dust", qty = 9 },
        { name = "Essence of Undeath", qty = 12 },
        { name = "Purple Lotus", qty = 2 },
    } },
    { name = "Enchant Bracer - Superior Deflection", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 3 },
    } },
    { name = "Enchant Gloves - Superior Agility", outputQty = 1, mats = {
        { name = "Nexus Crystal", qty = 3 },
        { name = "Large Brilliant Shard", qty = 8 },
        { name = "Essence of Air", qty = 4 },
    } },
    { name = "Enchant Off-Hand - Excellent Spirit", outputQty = 1, mats = {
        { name = "Nexus Crystal", qty = 2 },
        { name = "Illusion Dust", qty = 18 },
        { name = "Essence of Water", qty = 2 },
    } },
    { name = "Enchant Off-Hand - Superior Intellect", outputQty = 1, mats = {
        { name = "Nexus Crystal", qty = 2 },
        { name = "Illusion Dust", qty = 18 },
        { name = "Essence of Air", qty = 2 },
    } },
    { name = "Enchant Off-Hand - Wisdom", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 6 },
        { name = "Illusion Dust", qty = 18 },
        { name = "Essence of Air", qty = 1 },
        { name = "Essence of Water", qty = 1 },
    } },
    { name = "Enchant Shield - Critical Strike", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 5 },
        { name = "Illusion Dust", qty = 15 },
        { name = "Blood of Heroes", qty = 1 },
    } },
    { name = "Enchant Shield - Excellent Stamina", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 6 },
        { name = "Illusion Dust", qty = 18 },
        { name = "Essence of Earth", qty = 2 },
    } },
    { name = "Idol of the Dream", outputQty = 1, mats = {
        { name = "Large Brilliant Shard", qty = 2 },
        { name = "Greater Eternal Essence", qty = 4 },
        { name = "Illusion Dust", qty = 6 },
        { name = "Viridian Dye", qty = 4 },
        { name = "Magenta Dye", qty = 2 },
        { name = "Cerulean Dye", qty = 2 },
        { name = "Star Wood", qty = 4 },
    } },
    { name = "Idol of Swiftness", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 1 },
        { name = "Nexus Crystal", qty = 1 },
        { name = "Greater Eternal Essence", qty = 2 },
        { name = "Illusion Dust", qty = 12 },
    } },
    { name = "Libram of Infusion", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 1 },
        { name = "Nexus Crystal", qty = 1 },
        { name = "Greater Eternal Essence", qty = 2 },
        { name = "Illusion Dust", qty = 12 },
    } },
    { name = "Steadfast Libram", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 1 },
        { name = "Nexus Crystal", qty = 1 },
        { name = "Greater Eternal Essence", qty = 2 },
        { name = "Illusion Dust", qty = 12 },
    } },
    { name = "Torch of Light", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 2 },
        { name = "Nexus Crystal", qty = 1 },
        { name = "Large Brilliant Shard", qty = 6 },
        { name = "Lesser Eternal Essence", qty = 5 },
    } },
}

-- ============================================================================
-- Column E: Engineering Schematics
-- ============================================================================
recipesByProfession["Engineering"] = {
    -- Standard Classic WoW Schematics
    { name = "Field Repair Bot 74A", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 12 },
        { name = "Rugged Leather", qty = 16 },
        { name = "Fused Wiring", qty = 2 },
        { name = "Elemental Fire", qty = 1 },
        { name = "Thorium Widget", qty = 2 },
    }},
    { name = "Thorium Widget", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 3 },
        { name = "Runecloth", qty = 1 },
    }},
    { name = "Thorium Shells", outputQty = 200, mats = {
        { name = "Thorium Bar", qty = 2 },
        { name = "Dense Blasting Powder", qty = 1 },
    }},
    { name = "Delicate Arcanite Converter", outputQty = 1, mats = {
        { name = "Arcanite Bar", qty = 1 },
        { name = "Ironweb Spider Silk", qty = 1 },
    }},
    { name = "Thorium Tube", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 6 },
    }},
    { name = "Force Reactive Disk", outputQty = 1, mats = {
        { name = "Arcanite Bar", qty = 6 },
        { name = "Delicate Arcanite Converter", qty = 2 },
        { name = "Essence of Earth", qty = 8 },
        { name = "Essence of Air", qty = 8 },
        { name = "Living Essence", qty = 12 },
        { name = "Star Ruby", qty = 4 },
    }},
    { name = "Truesilver Transformer", outputQty = 1, mats = {
        { name = "Truesilver Bar", qty = 2 },
        { name = "Elemental Earth", qty = 2 },
        { name = "Elemental Air", qty = 1 },
    }},
    { name = "Goblin Jumper Cables", outputQty = 1, mats = {
        { name = "Iron Bar", qty = 6 },
        { name = "Unstable Trigger", qty = 2 },
        { name = "Flask of Oil", qty = 2 },
        { name = "Silk Cloth", qty = 2 },
        { name = "Shadowgem", qty = 2 },
        { name = "Fused Wiring", qty = 1 },
    }},
    { name = "Snowmaster 9000", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 8 },
        { name = "Gyrochronatom", qty = 4 },
        { name = "Frost Oil", qty = 4 },
        { name = "Elemental Water", qty = 4 },
    }},
    { name = "Sniper Scope", outputQty = 1, mats = {
        { name = "Mithril Tube", qty = 1 },
        { name = "Star Ruby", qty = 1 },
        { name = "Truesilver Bar", qty = 2 },
    }},
    { name = "Accurate Scope", outputQty = 1, mats = {
        { name = "Bronze Tube", qty = 1 },
        { name = "Jade", qty = 1 },
        { name = "Citrine", qty = 1 },
    }},
    { name = "Powerful Seaforium Charge", outputQty = 1, mats = {
        { name = "Thorium Widget", qty = 2 },
        { name = "Dense Blasting Powder", qty = 3 },
        { name = "Rugged Leather", qty = 2 },
        { name = "Refreshing Spring Water", qty = 1 },
    }},
    { name = "Goblin Jumper Cables XL", outputQty = 1, mats = {
        { name = "Thorium Widget", qty = 2 },
        { name = "Truesilver Transformer", qty = 2 },
        { name = "Fused Wiring", qty = 2 },
        { name = "Ironweb Spider Silk", qty = 2 },
        { name = "Star Ruby", qty = 2 },
    }},
    { name = "Arcanite Dragonling", outputQty = 1, mats = {
        { name = "Mithril Mechanical Dragonling", qty = 1 },
        { name = "Delicate Arcanite Converter", qty = 8 },
        { name = "Enchanted Thorium Bar", qty = 10 },
        { name = "Enchanted Leather", qty = 6 },
        { name = "Gold Power Core", qty = 4 },
        { name = "Thorium Widget", qty = 6 },
    }},
    { name = "Lil' Smoky", outputQty = 1, mats = {
        { name = "Core of Earth", qty = 1 },
        { name = "Gyrochronatom", qty = 2 },
        { name = "Fused Wiring", qty = 1 },
        { name = "Mithril Bar", qty = 2 },
        { name = "Truesilver Bar", qty = 1 },
    }},
    { name = "Deadly Scope", outputQty = 1, mats = {
        { name = "Mithril Tube", qty = 1 },
        { name = "Aquamarine", qty = 2 },
        { name = "Thick Leather", qty = 2 },
    }},
    { name = "Thorium Grenade", outputQty = 3, mats = {
        { name = "Thorium Widget", qty = 1 },
        { name = "Thorium Bar", qty = 3 },
        { name = "Dense Blasting Powder", qty = 3 },
        { name = "Runecloth", qty = 3 },
    }},
    { name = "Gnomish Poultryizer", outputQty = 1, mats = {
        { name = "Mithril Tube", qty = 1 },
        { name = "Thorium Widget", qty = 4 },
        { name = "Gold Power Core", qty = 2 },
        { name = "Inlaid Mithril Cylinder", qty = 2 },
        { name = "Truesilver Bar", qty = 2 },
        { name = "Black Pearl", qty = 1 },
    }},
    { name = "Large Seaforium Charge", outputQty = 1, mats = {
        { name = "Solid Blasting Powder", qty = 2 },
        { name = "Heavy Leather", qty = 2 },
        { name = "Refreshing Spring Water", qty = 1 },
    }},
    { name = "Biznicks 247x128 Accurascope", outputQty = 1, mats = {
        { name = "Thorium Tube", qty = 6 },
        { name = "Delicate Arcanite Converter", qty = 4 },
        { name = "Essence of Earth", qty = 2 },
        { name = "Dark Iron Bar", qty = 4 },
        { name = "Lava Core", qty = 2 },
    }},
    { name = "Minor Recombobulator", outputQty = 1, mats = {
        { name = "Bronze Tube", qty = 1 },
        { name = "Whirring Bronze Gizmo", qty = 2 },
        { name = "Medium Leather", qty = 2 },
        { name = "Moss Agate", qty = 1 },
    }},
    { name = "Core Marksman Rifle", outputQty = 1, mats = {
        { name = "Fiery Core", qty = 4 },
        { name = "Lava Core", qty = 2 },
        { name = "Delicate Arcanite Converter", qty = 2 },
        { name = "Arcanite Bar", qty = 6 },
        { name = "Thorium Tube", qty = 2 },
    }},
    { name = "Flash Bomb", outputQty = 1, mats = {
        { name = "Blue Pearl", qty = 1 },
        { name = "Silk Cloth", qty = 1 },
        { name = "Heavy Blasting Powder", qty = 1 },
    }},
    { name = "Mechanical Dragonling", outputQty = 1, mats = {
        { name = "Bronze Framework", qty = 1 },
        { name = "Iron Strut", qty = 4 },
        { name = "Gyrochronatom", qty = 4 },
        { name = "Citrine", qty = 2 },
        { name = "Fused Wiring", qty = 1 },
    }},
    { name = "Gnomish Cloaking Device", outputQty = 1, mats = {
        { name = "Gyrochronatom", qty = 4 },
        { name = "Jade", qty = 2 },
        { name = "Lesser Moonstone", qty = 2 },
        { name = "Citrine", qty = 2 },
        { name = "Fused Wiring", qty = 1 },
    }},
    { name = "Parachute Cloak", outputQty = 1, mats = {
        { name = "Bolt of Mageweave", qty = 4 },
        { name = "Shadow Silk", qty = 2 },
        { name = "Unstable Trigger", qty = 1 },
        { name = "Solid Blasting Powder", qty = 4 },
    }},
    { name = "EZ-Thro Dynamite II", outputQty = 1, mats = {
        { name = "Solid Blasting Powder", qty = 1 },
        { name = "Mageweave Cloth", qty = 2 },
    }},
    { name = "Goblin Rocket Boots", outputQty = 1, mats = {
        { name = "Black Mageweave Boots", qty = 1 },
        { name = "Mithril Tube", qty = 2 },
        { name = "Heavy Leather", qty = 4 },
        { name = "Goblin Rocket Fuel", qty = 2 },
        { name = "Unstable Trigger", qty = 1 },
    }},
    { name = "Mithril Mechanical Dragonling", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 14 },
        { name = "Heart of Fire", qty = 4 },
        { name = "Truesilver Bar", qty = 4 },
        { name = "Inlaid Mithril Cylinder", qty = 2 },
        { name = "Goblin Rocket Fuel", qty = 2 },
        { name = "Star Ruby", qty = 2 },
    }},
    { name = "Shadow Goggles", outputQty = 1, mats = {
        { name = "Medium Leather", qty = 4 },
        { name = "Shadowgem", qty = 2 },
    }},
    { name = "Ultra-Flash Shadow Reflector", outputQty = 1, mats = {
        { name = "Dark Iron Bar", qty = 8 },
        { name = "Truesilver Transformer", qty = 4 },
        { name = "Living Essence", qty = 6 },
        { name = "Essence of Undeath", qty = 4 },
        { name = "Azerothian Diamond", qty = 2 },
        { name = "Large Opal", qty = 2 },
    }},
    { name = "Moonsight Rifle", outputQty = 1, mats = {
        { name = "Bronze Tube", qty = 3 },
        { name = "Whirring Bronze Gizmo", qty = 3 },
        { name = "Heavy Stock", qty = 1 },
        { name = "Lesser Moonstone", qty = 2 },
    }},
    { name = "Discombobulator Ray", outputQty = 1, mats = {
        { name = "Whirring Bronze Gizmo", qty = 3 },
        { name = "Silk Cloth", qty = 2 },
        { name = "Jade", qty = 1 },
        { name = "Bronze Tube", qty = 1 },
    }},
    { name = "Masterwork Target Dummy", outputQty = 1, mats = {
        { name = "Mithril Casing", qty = 1 },
        { name = "Truesilver Transformer", qty = 1 },
        { name = "Thorium Widget", qty = 2 },
        { name = "Thorium Tube", qty = 1 },
        { name = "Rugged Leather", qty = 4 },
        { name = "Runecloth", qty = 4 },
    }},

    -- WoW Forever Engineering Schematics (Populated)
    { name = "EZ-Thro Wrap", outputQty = 1, mats = {
        { name = "Wool Cloth", qty = 1 },
        { name = "Sulfuric Acid", qty = 1 },
    } },
    { name = "9-60 Battery Pack", outputQty = 1, mats = {
        { name = "Cerulean Dye", qty = 1 },
        { name = "Pyrite", qty = 1 },
        { name = "Iron Bar", qty = 1 },
    } },
    { name = "Blueprint: Repair Bot", outputQty = 1, mats = {
        { name = "Whirring Bronze Gizmo", qty = 2 },
        { name = "Bronze Tube", qty = 1 },
        { name = "Heavy Leather", qty = 1 },
    } },
    { name = "Hoof-Shaped Foot Pedal", outputQty = 1, mats = {
        { name = "Iron Strut", qty = 3 },
        { name = "Bronze Framework", qty = 2 },
        { name = "Gyrochronatom", qty = 1 },
        { name = "Gold Power Core", qty = 1 },
        { name = "Heavy Leather", qty = 4 },
    } },
    { name = "EZ-Thro Fireproof Fuse", outputQty = 1, mats = {
        { name = "Silver Contact", qty = 1 },
        { name = "Pristine Hide", qty = 1 },
    } },
    { name = "Bent Goggles", outputQty = 1, mats = {
        { name = "Ornate Spyglass", qty = 1 },
        { name = "Gyrochronatom", qty = 1 },
        { name = "Heavy Leather", qty = 8 },
    } },
    { name = "Dented Goggles", outputQty = 1, mats = {
        { name = "Ornate Spyglass", qty = 1 },
        { name = "Gyrochronatom", qty = 1 },
        { name = "Mithril Bar", qty = 2 },
    } },
    { name = "Compact Critter Carrier", outputQty = 1, mats = {
        { name = "Heavy Leather", qty = 10 },
        { name = "Mithril Tube", qty = 10 },
        { name = "Greater Nether Essence", qty = 2 },
        { name = "Gold Power Core", qty = 1 },
    } },
    { name = "Gnomish Army Knife", outputQty = 1, mats = {
        { name = "Mithril Casing", qty = 1 },
        { name = "Gold Power Core", qty = 1 },
        { name = "Thorium Widget", qty = 2 },
    } },
    { name = "Ultralight Goblin Glider", outputQty = 1, mats = {
        { name = "Viridian Dye", qty = 2 },
        { name = "Azerothium Bar", qty = 2 },
        { name = "Pristine Scale", qty = 8 },
        { name = "Thorium Bar", qty = 6 },
    } },
    { name = "Unsanctified Grenade", outputQty = 3, mats = {
        { name = "Truesilver Transformer", qty = 1 },
        { name = "Thorium Bar", qty = 1 },
        { name = "Dense Blasting Powder", qty = 3 },
        { name = "Runecloth", qty = 2 },
    } },
    { name = "Loot-A-Rang", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 5 },
        { name = "Greater Eternal Essence", qty = 5 },
    } },
    { name = "SAF-T Clever Dynamite", outputQty = 1, mats = {
        { name = "Dense Blasting Powder", qty = 2 },
        { name = "Runecloth", qty = 3 },
        { name = "SAF-T Tube", qty = 1 },
    } },
    { name = "SAF-T Tube", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 1 },
        { name = "Azerothium Bar", qty = 1 },
    } },
    { name = "EZ-Thro Shell", outputQty = 1, mats = {
        { name = "Thorium Bar", qty = 2 },
        { name = "Pristine Scale", qty = 1 },
    } },
    { name = "EZ-Thro Thorium Grenade", outputQty = 1, mats = {
        { name = "Thorium Widget", qty = 1 },
        { name = "Thorium Bar", qty = 3 },
        { name = "Dense Blasting Powder", qty = 3 },
        { name = "EZ-Thro Shell", qty = 1 },
    } },
    { name = "Blueprint: Anarchist's Workbench", outputQty = 1, mats = {
        { name = "Essence of Anarchy", qty = 1 },
        { name = "Thorium Widget", qty = 2 },
    } },
    { name = "Dimensional Transporter: Mt. Hyjal", outputQty = 1, mats = {
        { name = "Mithril Bar", qty = 10 },
        { name = "Truesilver Transformer", qty = 1 },
        { name = "Core of Earth", qty = 4 },
        { name = "Essence of Air", qty = 4 },
        { name = "Legionite Bar", qty = 2 },
    } },
    { name = "EZ and SAF Field Transporter: Mt. Hyjal", outputQty = 1, mats = {
        { name = "Dimensional Transporter - Mt. Hyjal", qty = 1 },
        { name = "EZ-Thro Shell", qty = 1 },
        { name = "SAF-T Tube", qty = 1 },
    } },
    { name = "EZ-Thro Field Transporter: Gadgetzan", outputQty = 1, mats = {
        { name = "Ultrasafe Transporter: Gadgetzan", qty = 1 },
        { name = "EZ-Thro Shell", qty = 1 },
    } },
    { name = "Hyper Deluxe Sniper Rifle Mk XVII", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 4 },
        { name = "Legionite Bar", qty = 2 },
        { name = "Heavy Thorium Bar", qty = 10 },
        { name = "Azerothian Diamond", qty = 1 },
    } },
    { name = "Moongazer's Lens", outputQty = 1, mats = {
        { name = "Radiant Power Crystal", qty = 1 },
        { name = "Delicate Arcanite Converter", qty = 12 },
        { name = "Thorium Tube", qty = 4 },
        { name = "Fused Wiring", qty = 5 },
    } },
    { name = "SAF-T Emergency Ripper: Everlook", outputQty = 1, mats = {
        { name = "Dimensional Ripper - Everlook", qty = 1 },
        { name = "SAF-T Tube", qty = 2 },
    } },
    { name = "SAF-T Nitro Boosts", outputQty = 1, mats = {
        { name = "Schematic: Tinker: Nitro Boosts", qty = 1 },
        { name = "SAF-T Tube", qty = 2 },
    } },
    { name = "SAF-T Teleport", outputQty = 1, mats = {
        { name = "Schematic: Tinker: Teleport", qty = 1 },
        { name = "SAF-T Tube", qty = 2 },
    } },
    { name = "SAF-T Ultra Precision Scope", outputQty = 1, mats = {
        { name = "Legionite Bar", qty = 1 },
        { name = "Heavy Thorium Bar", qty = 12 },
    } },
    { name = "Stealthman 52", outputQty = 1, mats = {
        { name = "Thorium Widget", qty = 2 },
        { name = "Illusion Dust", qty = 2 },
        { name = "Dense Blasting Powder", qty = 2 },
    } },
    { name = "Swiftfeather Arrow", outputQty = 200, mats = {
        { name = "Heavy Thorium Bar", qty = 8 },
        { name = "Light Feather", qty = 5 },
        { name = "Elemental Air", qty = 1 },
    } },
    { name = "Swiftstrike Shot", outputQty = 200, mats = {
        { name = "Heavy Thorium Bar", qty = 8 },
        { name = "Dense Stone", qty = 8 },
        { name = "Elemental Earth", qty = 1 },
    } },
    { name = "Ultrasafe Rechargeable Battery", outputQty = 1, mats = {
        { name = "Sulfuric Acid", qty = 2 },
        { name = "Pitchblende", qty = 1 },
        { name = "Viridian Dye", qty = 1 },
        { name = "Thorium Bar", qty = 2 },
        { name = "Mithril Bar", qty = 1 },
        { name = "Death Lotus", qty = 1 },
    } },
}

-- ============================================================================
-- Column F: First Aid Books
-- ============================================================================
recipesByProfession["First Aid"] = {
    -- Standard Classic WoW Recipes
    { name = "Heavy Silk Bandage", outputQty = 1, mats = {
        { name = "Silk Cloth", qty = 2 },
    }},
    { name = "Mageweave Bandage", outputQty = 1, mats = {
        { name = "Mageweave Cloth", qty = 1 },
    }},
    { name = "Strong Anti-Venom", outputQty = 1, mats = {
        { name = "Large Venom Sac", qty = 1 },
    }},
    { name = "Powerful Anti-Venom", outputQty = 1, mats = {
        { name = "Huge Venom Sac", qty = 1 },
    }},

    -- WoW Forever First Aid Recipes (Populated)
    { name = "Manual: Major Healing Potion", outputQty = 1, mats = {
        { name = "Crystal Vial", qty = 1 },
        { name = "Soothing Spices", qty = 3 },
        { name = "Golden Sansam", qty = 1 },
    } },
    { name = "Manual: Superior Healing Potion", outputQty = 1, mats = {
        { name = "Crystal Vial", qty = 1 },
        { name = "Soothing Spices", qty = 1 },
        { name = "Sungrass", qty = 1 },
    } },
    { name = "Manual: Greater Healing Potion", outputQty = 1, mats = {
        { name = "Leaded Vial", qty = 1 },
        { name = "Hot Spices", qty = 3 },
        { name = "Liferoot", qty = 1 },
    } },
    { name = "Manual: Powerful Poultice", outputQty = 1, mats = {
        { name = "Essence of Water", qty = 1 },
        { name = "Hot Spices", qty = 1 },
        { name = "Flagon of Dwarven Honeymead", qty = 1 },
    } },
    { name = "Blueprint: Toxin Study", outputQty = 1, mats = {
        { name = "Anti-Venom", qty = 1 },
        { name = "Mageweave Bandage", qty = 2 },
        { name = "Simple Wood", qty = 2 },
    } },
    { name = "Blueprint: Plague Doctor's Laboratory", outputQty = 1, mats = {
        { name = "Simple Wood", qty = 2 },
        { name = "Strong Anti-Venom", qty = 2 },
        { name = "Heavy Runecloth Bandage", qty = 5 },
    } },
    { name = "Manual: Surgical Tourniquet", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 2 },
        { name = "Runecloth", qty = 2 },
        { name = "Heavy Silken Thread", qty = 2 },
    } },
    { name = "Manual: Clever Poultice", outputQty = 1, mats = {
        { name = "Murloc Fin", qty = 1 },
        { name = "Soothing Spices", qty = 1 },
        { name = "Thunder Ale", qty = 1 },
    } },
    { name = "Manual: Superior Poultice", outputQty = 1, mats = {
        { name = "Elemental Water", qty = 1 },
        { name = "Hot Spices", qty = 1 },
        { name = "Skin of Dwarven Stout", qty = 1 },
    } },
    { name = "Manual: Potent Anti-Venom", outputQty = 1, mats = {
        { name = "Swollen Venom Sac", qty = 1 },
    } },
    { name = "Manual: Leather Tourniquet", outputQty = 1, mats = {
        { name = "Thick Leather", qty = 2 },
        { name = "Silken Thread", qty = 2 },
    } },
    { name = "Formula: Powerful Smelling Salts", outputQty = 1, mats = {
        { name = "Deeprock Salt", qty = 4 },
    } },
}

-- ============================================================================
-- Column G: Fishing Books
-- ============================================================================
recipesByProfession["Fishing"] = {
    -- WoW Forever Fishing Blueprints (Populated)
    { name = "Blueprint: Fishing Rack", outputQty = 1, mats = {
        { name = "Simple Wood", qty = 2 },
        { name = "Crystal Vial", qty = 1 },
        { name = "Raw Mithril Head Trout", qty = 2 },
    } },
    { name = "Blueprint: Fishing Hut", outputQty = 1, mats = {
        { name = "Simple Wood", qty = 5 },
        { name = "Bolt of Runecloth", qty = 2 },
        { name = "Seasonal Fish Steaks", qty = 1 },
    } },
}

-- ============================================================================
-- Column H: Leatherworking Patterns
-- ============================================================================
recipesByProfession["Leatherworking"] = {
    -- Standard Classic WoW Patterns
    { name = "Wicked Leather Gauntlets", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 8 },
        { name = "Black Dye", qty = 1 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Devilsaur Gauntlets", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 30 },
        { name = "Devilsaur Leather", qty = 8 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Devilsaur Leggings", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 30 },
        { name = "Devilsaur Leather", qty = 14 },
        { name = "Cured Rugged Hide", qty = 1 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Runic Leather Headband", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 14 },
        { name = "Runecloth", qty = 10 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Black Dragonscale Helm", outputQty = 1, mats = {
        { name = "Black Dragonscale", qty = 90 },
        { name = "Cured Rugged Hide", qty = 2 },
        { name = "Enchanted Leather", qty = 6 },
        { name = "Rune Thread", qty = 2 },
    }},
    { name = "Hide of the Wild", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 30 },
        { name = "Living Essence", qty = 12 },
        { name = "Essence of Water", qty = 10 },
        { name = "Larval Acid", qty = 8 },
        { name = "Cured Rugged Hide", qty = 3 },
        { name = "Rune Thread", qty = 4 },
    }},
    { name = "Living Shoulders", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 12 },
        { name = "Living Essence", qty = 4 },
        { name = "Cured Rugged Hide", qty = 1 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Raptor Hide Belt", outputQty = 1, mats = {
        { name = "Heavy Leather", qty = 4 },
        { name = "Raptor Hide", qty = 4 },
        { name = "Fine Thread", qty = 2 },
    }},
    { name = "Turtle Scale Gloves", outputQty = 1, mats = {
        { name = "Thick Leather", qty = 6 },
        { name = "Turtle Scale", qty = 8 },
        { name = "Silken Thread", qty = 1 },
    }},
    { name = "Ironfeather Leggings", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 24 },
        { name = "Ironfeather", qty = 40 },
        { name = "Cured Rugged Hide", qty = 1 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Barbaric Leggings", outputQty = 1, mats = {
        { name = "Heavy Leather", qty = 10 },
        { name = "Fine Thread", qty = 2 },
        { name = "Moss Agate", qty = 1 },
    }},
    { name = "Barbaric Bracers", outputQty = 1, mats = {
        { name = "Heavy Leather", qty = 8 },
        { name = "Cured Heavy Hide", qty = 2 },
        { name = "Small Lustrous Pearl", qty = 4 },
        { name = "Raptor Hide", qty = 1 },
        { name = "Large Fang", qty = 4 },
    }},
    { name = "Raptor Hide Harness", outputQty = 1, mats = {
        { name = "Heavy Leather", qty = 4 },
        { name = "Raptor Hide", qty = 6 },
        { name = "Fine Thread", qty = 2 },
    }},
    { name = "Warbear Woolies", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 24 },
        { name = "Warbear Leather", qty = 14 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Warbear Harness", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 28 },
        { name = "Warbear Leather", qty = 12 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Heavy Scorpid Helm", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 8 },
        { name = "Heavy Scorpid Scale", qty = 12 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Herbalist's Gloves", outputQty = 1, mats = {
        { name = "Medium Leather", qty = 8 },
        { name = "Kingsblood", qty = 4 },
        { name = "Fine Thread", qty = 2 },
    }},
    { name = "Red Whelp Gloves", outputQty = 1, mats = {
        { name = "Medium Leather", qty = 4 },
        { name = "Red Whelp Scale", qty = 6 },
        { name = "Fine Thread", qty = 1 },
    }},
    { name = "Stormshroud Gloves", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 20 },
        { name = "Essence of Air", qty = 4 },
        { name = "Essence of Water", qty = 2 },
        { name = "Cured Rugged Hide", qty = 1 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Stormshroud Pants", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 20 },
        { name = "Essence of Air", qty = 2 },
        { name = "Essence of Water", qty = 4 },
        { name = "Cured Rugged Hide", qty = 1 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Gem-studded Leather Belt", outputQty = 1, mats = {
        { name = "Cured Heavy Hide", qty = 4 },
        { name = "Jade", qty = 2 },
        { name = "Citrine", qty = 1 },
        { name = "Lesser Moonstone", qty = 1 },
        { name = "Fine Thread", qty = 1 },
    }},
    { name = "Ironfeather Shoulders", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 24 },
        { name = "Ironfeather", qty = 40 },
        { name = "Jade", qty = 2 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Ironfeather Breastplate", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 40 },
        { name = "Ironfeather", qty = 120 },
        { name = "Cured Rugged Hide", qty = 1 },
        { name = "Jade", qty = 2 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Shifting Cloak", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 30 },
        { name = "Essence of Air", qty = 12 },
        { name = "Guardian Stone", qty = 8 },
        { name = "Skin of Shadow", qty = 4 },
        { name = "Cured Rugged Hide", qty = 4 },
        { name = "Rune Thread", qty = 4 },
    }},
    { name = "Tough Scorpid Breastplate", outputQty = 1, mats = {
        { name = "Thick Leather", qty = 12 },
        { name = "Scorpid Scale", qty = 12 },
        { name = "Silken Thread", qty = 4 },
    }},
    { name = "Dark Leather Shoulders", outputQty = 1, mats = {
        { name = "Medium Leather", qty = 12 },
        { name = "Elixir of Shadow Power", qty = 1 },
        { name = "Fine Thread", qty = 2 },
    }},
    { name = "Comfortable Leather Hat", outputQty = 1, mats = {
        { name = "Thick Leather", qty = 12 },
        { name = "Cured Thick Hide", qty = 2 },
        { name = "Silken Thread", qty = 2 },
    }},
    { name = "Wild Leather Helmet", outputQty = 1, mats = {
        { name = "Thick Leather", qty = 10 },
        { name = "Wildvine", qty = 2 },
        { name = "Cured Thick Hide", qty = 1 },
        { name = "Silken Thread", qty = 1 },
    }},
    { name = "Wild Leather Vest", outputQty = 1, mats = {
        { name = "Thick Leather", qty = 12 },
        { name = "Wildvine", qty = 2 },
        { name = "Cured Thick Hide", qty = 1 },
        { name = "Silken Thread", qty = 1 },
    }},
    { name = "Heavy Leather Ball", outputQty = 1, mats = {
        { name = "Heavy Leather", qty = 2 },
        { name = "Fine Thread", qty = 1 },
    }},

    -- WoW Forever Leatherworking Patterns (Populated)
    { name = "Light Leather Reagent Bag", outputQty = 1, mats = {
        { name = "Light Leather", qty = 8 },
        { name = "Cured Light Hide", qty = 1 },
        { name = "Coarse Thread", qty = 3 },
    } },
    { name = "Brawler's Leather Hood", outputQty = 1, mats = {
        { name = "Medium Leather", qty = 8 },
        { name = "Cured Medium Hide", qty = 2 },
        { name = "Pristine Leather", qty = 4 },
        { name = "Fine Thread", qty = 2 },
        { name = "Shadowgem", qty = 4 },
    } },
    { name = "Blueprint: Tanning Rack", outputQty = 1, mats = {
        { name = "Medium Leather", qty = 5 },
        { name = "Fine Thread", qty = 3 },
        { name = "Simple Wood", qty = 2 },
    } },
    { name = "Brawler's Leather Helm", outputQty = 1, mats = {
        { name = "Medium Leather", qty = 12 },
        { name = "Cured Medium Hide", qty = 2 },
        { name = "Fine Thread", qty = 3 },
    } },
    { name = "Forceful Heavy Armor Kit", outputQty = 1, mats = {
        { name = "Heavy Armor Kit", qty = 1 },
        { name = "Soul Dust", qty = 2 },
        { name = "Elixir of Giant Growth", qty = 2 },
    } },
    { name = "Mystic Heavy Armor Kit", outputQty = 1, mats = {
        { name = "Heavy Armor Kit", qty = 1 },
        { name = "Soul Dust", qty = 2 },
        { name = "Lesser Mana Potion", qty = 2 },
    } },
    { name = "Gloves of the Greatfather", outputQty = 1, mats = {
        { name = "Heavy Leather", qty = 8 },
        { name = "Elemental Earth", qty = 4 },
        { name = "Silken Thread", qty = 1 },
    } },
    { name = "Forceful Thick Armor Kit", outputQty = 1, mats = {
        { name = "Thick Armor Kit", qty = 1 },
        { name = "Vision Dust", qty = 2 },
        { name = "Elixir of Ogre Strength", qty = 2 },
    } },
    { name = "Mystic Thick Armor Kit", outputQty = 1, mats = {
        { name = "Thick Armor Kit", qty = 1 },
        { name = "Vision Dust", qty = 2 },
        { name = "Mana Potion", qty = 2 },
    } },
    { name = "Blue Suede Shoes", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 8 },
        { name = "Rune Thread", qty = 1 },
        { name = "Blue Dye", qty = 1 },
    } },
    { name = "Forceful Rugged Armor Kit", outputQty = 1, mats = {
        { name = "Rugged Armor Kit", qty = 1 },
        { name = "Dream Dust", qty = 2 },
        { name = "Elixir of Greater Strength", qty = 2 },
        { name = "Pristine Scale", qty = 1 },
        { name = "Fel Hide", qty = 1 },
    } },
    { name = "Mystic Rugged Armor Kit", outputQty = 1, mats = {
        { name = "Rugged Armor Kit", qty = 1 },
        { name = "Dream Dust", qty = 2 },
        { name = "Major Mana Potion", qty = 2 },
        { name = "Pristine Scale", qty = 1 },
        { name = "Fel Hide", qty = 1 },
    } },
    { name = "Blue Suede Shoulders", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 10 },
        { name = "Rune Thread", qty = 1 },
        { name = "Blue Dye", qty = 2 },
    } },
    { name = "Heavy Timbermaw Belt", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 12 },
        { name = "Essence of Earth", qty = 3 },
        { name = "Living Essence", qty = 3 },
        { name = "Rune Thread", qty = 1 },
    } },
    { name = "Supple Scorpid Vest", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 20 },
        { name = "Heavy Scorpid Scale", qty = 10 },
        { name = "Rune Thread", qty = 1 },
    } },
    { name = "Tooled Leather Bracers", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 10 },
        { name = "Rune Thread", qty = 1 },
        { name = "Orange Dye", qty = 1 },
    } },
    { name = "Blue Suede Bracers", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 10 },
        { name = "Rune Thread", qty = 1 },
        { name = "Blue Dye", qty = 1 },
    } },
    { name = "Blue Suede Hat", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 16 },
        { name = "Rune Thread", qty = 1 },
        { name = "Blue Dye", qty = 4 },
    } },
    { name = "Winter Boots", outputQty = 1, mats = {
        { name = "Copper Bar", qty = 1 },
        { name = "Bolt of Woolen Cloth", qty = 1 },
        { name = "Rugged Leather", qty = 4 },
        { name = "Rune Thread", qty = 1 },
    } },
    { name = "Mongoose Boots", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 12 },
        { name = "Essence of Air", qty = 6 },
        { name = "Cured Rugged Hide", qty = 4 },
        { name = "Black Diamond", qty = 2 },
        { name = "Rune Thread", qty = 4 },
    } },
    { name = "Invulnerable Mail", outputQty = 1, mats = {
        { name = "Pristine Leather", qty = 20 },
        { name = "Enchanted Leather", qty = 30 },
        { name = "Huge Emerald", qty = 6 },
        { name = "Azerothian Diamond", qty = 6 },
        { name = "Pristine Scale", qty = 10 },
        { name = "Rune Thread", qty = 2 },
    } },
    { name = "Timbermaw Brawlers", outputQty = 1, mats = {
        { name = "Enchanted Leather", qty = 8 },
        { name = "Powerful Mojo", qty = 6 },
        { name = "Living Essence", qty = 6 },
        { name = "Cured Rugged Hide", qty = 2 },
        { name = "Ironweb Spider Silk", qty = 2 },
    } },
    { name = "Blueprint: Sewing Machine", outputQty = 1, mats = {
        { name = "Undeath Engine", qty = 1 },
        { name = "Rugged Leather", qty = 5 },
        { name = "Rune Thread", qty = 1 },
    } },
    { name = "Dawn Armor", outputQty = 1, mats = {
        { name = "Enchanted Leather", qty = 6 },
        { name = "Guardian Stone", qty = 10 },
        { name = "Essence of Water", qty = 20 },
        { name = "Pristine Scale", qty = 10 },
        { name = "Cured Rugged Hide", qty = 4 },
        { name = "Rune Thread", qty = 10 },
        { name = "Fel Leather", qty = 20 },
    } },
    { name = "Drums of Glory", outputQty = 1, mats = {
        { name = "Smoldering Hide of the Beast", qty = 1 },
        { name = "Cured Rugged Hide", qty = 12 },
        { name = "Rugged Leather", qty = 48 },
    } },
    { name = "Grimstitch Pants", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 5 },
        { name = "Cured Rugged Hide", qty = 4 },
        { name = "Fel Leather", qty = 24 },
        { name = "Rune Thread", qty = 8 },
    } },
    { name = "Living Crown", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 20 },
        { name = "Living Essence", qty = 20 },
        { name = "Essence of Water", qty = 20 },
        { name = "Pristine Scale", qty = 10 },
        { name = "Cured Rugged Hide", qty = 4 },
        { name = "Rune Thread", qty = 10 },
        { name = "Fel Leather", qty = 20 },
    } },
    { name = "Outlaw's Collar", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 3 },
        { name = "Fel Hide", qty = 2 },
        { name = "Fel Leather", qty = 22 },
    } },
    { name = "Pristine Scorpid Leggings", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 20 },
        { name = "Heavy Scorpid Scale", qty = 40 },
        { name = "Enchanted Leather", qty = 12 },
        { name = "Cured Rugged Hide", qty = 4 },
        { name = "Pristine Scale", qty = 10 },
        { name = "Rune Thread", qty = 2 },
        { name = "Fel Leather", qty = 20 },
    } },
    { name = "Timbermaw Tunic", outputQty = 1, mats = {
        { name = "Enchanted Leather", qty = 6 },
        { name = "Powerful Mojo", qty = 20 },
        { name = "Living Essence", qty = 20 },
        { name = "Pristine Scale", qty = 10 },
        { name = "Cured Rugged Hide", qty = 4 },
        { name = "Rune Thread", qty = 10 },
        { name = "Fel Leather", qty = 20 },
    } },
    { name = "Warbear Helm", outputQty = 1, mats = {
        { name = "Rugged Leather", qty = 20 },
        { name = "Warbear Leather", qty = 20 },
        { name = "Rune Thread", qty = 4 },
        { name = "Cured Rugged Hide", qty = 2 },
        { name = "Pristine Scale", qty = 10 },
        { name = "Fel Leather", qty = 20 },
    } },
    { name = "Wild Leather Armor Kit", outputQty = 1, mats = {
        { name = "Fel Leather", qty = 22 },
        { name = "Rune Thread", qty = 3 },
    } },
    { name = "Wildstalker's Legguards", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 5 },
        { name = "Cured Rugged Hide", qty = 4 },
        { name = "Fel Leather", qty = 24 },
        { name = "Rune Thread", qty = 8 },
    } },
    { name = "Wildstalker's Spaulders", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 3 },
        { name = "Cured Rugged Hide", qty = 2 },
        { name = "Fel Leather", qty = 18 },
        { name = "Rune Thread", qty = 8 },
    } },
}

-- ============================================================================
-- Column I: Tailoring Patterns
-- ============================================================================
recipesByProfession["Tailoring"] = {
    -- Standard Classic WoW Patterns
    { name = "Mooncloth", outputQty = 1, mats = {
        { name = "Felcloth", qty = 2 },
    }},
    { name = "Belt of the Archmage", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 16 },
        { name = "Mooncloth", qty = 10 },
        { name = "Essence of Fire", qty = 12 },
        { name = "Essence of Water", qty = 12 },
        { name = "Essence of Air", qty = 12 },
        { name = "Rune Thread", qty = 6 },
    }},
    { name = "Red Winter Clothes", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Red Dye", qty = 2 },
        { name = "Rune Thread", qty = 1 },
        { name = "Bolt of Woolen Cloth", qty = 1 },
    }},
    { name = "Mooncloth Bag", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Mooncloth", qty = 1 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Bottomless Bag", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 8 },
        { name = "Mooncloth", qty = 12 },
        { name = "Large Brilliant Shard", qty = 2 },
        { name = "Core Leather", qty = 2 },
        { name = "Rune Thread", qty = 2 },
    }},
    { name = "Runecloth Bag", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 5 },
        { name = "Rugged Leather", qty = 2 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Azure Silk Cloak", outputQty = 1, mats = {
        { name = "Bolt of Silk Cloth", qty = 3 },
        { name = "Blue Dye", qty = 2 },
        { name = "Fine Thread", qty = 2 },
    }},
    { name = "Robe of Winter Night", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 10 },
        { name = "Felcloth", qty = 12 },
        { name = "Essence of Undeath", qty = 4 },
        { name = "Essence of Water", qty = 4 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Green Winter Clothes", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Green Dye", qty = 2 },
        { name = "Rune Thread", qty = 1 },
        { name = "Bolt of Woolen Cloth", qty = 1 },
    }},
    { name = "Felcloth Gloves", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Felcloth", qty = 6 },
        { name = "Demonic Rune", qty = 4 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Robe of the Archmage", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 12 },
        { name = "Essence of Fire", qty = 10 },
        { name = "Essence of Water", qty = 10 },
        { name = "Essence of Air", qty = 10 },
        { name = "Essence of Earth", qty = 10 },
        { name = "Rune Thread", qty = 2 },
    }},
    { name = "Green Holiday Shirt", outputQty = 1, mats = {
        { name = "Bolt of Linen Cloth", qty = 5 },
        { name = "Green Dye", qty = 1 },
        { name = "Coarse Thread", qty = 1 },
    }},
    { name = "Robe of the Void", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 12 },
        { name = "Felcloth", qty = 40 },
        { name = "Essence of Undeath", qty = 12 },
        { name = "Essence of Fire", qty = 12 },
        { name = "Demonic Rune", qty = 20 },
        { name = "Rune Thread", qty = 2 },
    }},
    { name = "Wizardweave Turban", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 6 },
        { name = "Dream Dust", qty = 4 },
        { name = "Star Ruby", qty = 1 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Cenarion Herb Bag", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 5 },
        { name = "Purple Lotus", qty = 10 },
        { name = "Morrowgrain", qty = 8 },
        { name = "Rune Thread", qty = 2 },
    }},
    { name = "Mantle of the Timbermaw", outputQty = 1, mats = {
        { name = "Mooncloth", qty = 8 },
        { name = "Living Essence", qty = 8 },
        { name = "Rune Thread", qty = 2 },
    }},
    { name = "Green Silk Pack", outputQty = 1, mats = {
        { name = "Bolt of Silk Cloth", qty = 4 },
        { name = "Heavy Leather", qty = 3 },
        { name = "Fine Thread", qty = 3 },
        { name = "Green Dye", qty = 1 },
    }},
    { name = "Runecloth Shoulders", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 7 },
        { name = "Ironweb Spider Silk", qty = 2 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Robes of Arcana", outputQty = 1, mats = {
        { name = "Bolt of Silk Cloth", qty = 4 },
        { name = "Spider's Silk", qty = 2 },
        { name = "Fine Thread", qty = 2 },
    }},
    { name = "Truefaith Vestments", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 12 },
        { name = "Mooncloth", qty = 10 },
        { name = "Golden Pearl", qty = 4 },
        { name = "Ghost Dye", qty = 4 },
        { name = "Rune Thread", qty = 2 },
    }},
    { name = "Black Silk Pack", outputQty = 1, mats = {
        { name = "Bolt of Silk Cloth", qty = 5 },
        { name = "Heavy Leather", qty = 2 },
        { name = "Fine Thread", qty = 3 },
        { name = "Black Dye", qty = 1 },
    }},
    { name = "Gloves of Spell Mastery", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 10 },
        { name = "Mooncloth", qty = 8 },
        { name = "Golden Pearl", qty = 2 },
        { name = "Essence of Fire", qty = 4 },
        { name = "Essence of Water", qty = 4 },
        { name = "Rune Thread", qty = 2 },
    }},
    { name = "Runecloth Gloves", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Rugged Leather", qty = 4 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Runecloth Cloak", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Enchanted Runecloth Bag", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 5 },
        { name = "Greater Eternal Essence", qty = 2 },
        { name = "Rune Thread", qty = 2 },
    }},
    { name = "Runecloth Boots", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Ironweb Spider Silk", qty = 2 },
        { name = "Rugged Leather", qty = 4 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Soul Pouch", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 6 },
        { name = "Rugged Leather", qty = 4 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Red Woolen Bag", outputQty = 1, mats = {
        { name = "Bolt of Woolen Cloth", qty = 4 },
        { name = "Red Dye", qty = 1 },
        { name = "Fine Thread", qty = 1 },
    }},
    { name = "White Bandit Mask", outputQty = 1, mats = {
        { name = "Bolt of Mageweave", qty = 1 },
        { name = "Bleach", qty = 1 },
        { name = "Heavy Silken Thread", qty = 1 },
    }},
    { name = "Wisdom of the Timbermaw", outputQty = 1, mats = {
        { name = "Mooncloth", qty = 8 },
        { name = "Essence of Water", qty = 6 },
        { name = "Living Essence", qty = 6 },
        { name = "Rune Thread", qty = 2 },
    }},
    { name = "Brightcloth Cloak", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Gold Bar", qty = 2 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Red Linen Bag", outputQty = 1, mats = {
        { name = "Bolt of Linen Cloth", qty = 4 },
        { name = "Red Dye", qty = 1 },
        { name = "Coarse Thread", qty = 1 },
    }},
    { name = "Bright Yellow Shirt", outputQty = 1, mats = {
        { name = "Bolt of Silk Cloth", qty = 1 },
        { name = "Yellow Dye", qty = 1 },
        { name = "Fine Thread", qty = 1 },
    }},
    { name = "Felcloth Shoulders", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 7 },
        { name = "Felcloth", qty = 6 },
        { name = "Demonic Rune", qty = 4 },
        { name = "Rune Thread", qty = 2 },
    }},
    { name = "Mooncloth Circlet", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 6 },
        { name = "Mooncloth", qty = 4 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Core Felcloth Bag", outputQty = 1, mats = {
        { name = "Felcloth", qty = 12 },
        { name = "Fiery Core", qty = 4 },
        { name = "Ironweb Spider Silk", qty = 4 },
        { name = "Bloodvine", qty = 2 },
    }},
    { name = "Crimson Silk Robe", outputQty = 1, mats = {
        { name = "Bolt of Silk Cloth", qty = 8 },
        { name = "Red Dye", qty = 4 },
        { name = "Fine Thread", qty = 2 },
    }},
    { name = "Enchanted Mageweave Pouch", outputQty = 1, mats = {
        { name = "Bolt of Mageweave", qty = 4 },
        { name = "Vision Dust", qty = 4 },
        { name = "Heavy Silken Thread", qty = 2 },
    }},
    { name = "Wizardweave Robe", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 8 },
        { name = "Dream Dust", qty = 2 },
        { name = "Rune Thread", qty = 1 },
    }},
    { name = "Shadoweave Mask", outputQty = 1, mats = {
        { name = "Bolt of Mageweave", qty = 2 },
        { name = "Shadow Silk", qty = 8 },
        { name = "Heavy Silken Thread", qty = 1 },
    }},

    -- WoW Forever Tailoring Patterns (Populated)
    { name = "Woolen Reagent Bag", outputQty = 1, mats = {
        { name = "Bolt of Woolen Cloth", qty = 3 },
        { name = "Fine Thread", qty = 1 },
        { name = "Cerulean Dye", qty = 1 },
    } },
    { name = "Silk Reagent Bag", outputQty = 1, mats = {
        { name = "Bolt of Silk Cloth", qty = 3 },
        { name = "Heavy Leather", qty = 2 },
        { name = "Fine Thread", qty = 3 },
        { name = "Cerulean Dye", qty = 3 },
    } },
    { name = "Black Slippers", outputQty = 1, mats = {
        { name = "Bolt of Mageweave", qty = 8 },
        { name = "Heavy Silken Thread", qty = 4 },
        { name = "Magenta Dye", qty = 2 },
        { name = "Cerulean Dye", qty = 2 },
        { name = "Black Pearl", qty = 2 },
    } },
    { name = "Blueprint: Spinning Wheel", outputQty = 1, mats = {
        { name = "Simple Wood", qty = 2 },
        { name = "Bolt of Silk Cloth", qty = 5 },
        { name = "Fine Thread", qty = 3 },
    } },
    { name = "Mageweave Reagent Bag", outputQty = 1, mats = {
        { name = "Bolt of Mageweave", qty = 4 },
        { name = "Heavy Silken Thread", qty = 2 },
        { name = "Magenta Dye", qty = 1 },
        { name = "Cerulean Dye", qty = 1 },
    } },
    { name = "Stormcloth Vest", outputQty = 1, mats = {
        { name = "Bolt of Mageweave", qty = 5 },
        { name = "Globe of Water", qty = 3 },
        { name = "Heavy Silken Thread", qty = 2 },
    } },
    { name = "Netherpearl Shoulders", outputQty = 1, mats = {
        { name = "Bolt of Mageweave", qty = 8 },
        { name = "Heavy Silken Thread", qty = 3 },
        { name = "Magenta Dye", qty = 2 },
        { name = "Cerulean Dye", qty = 2 },
        { name = "Black Pearl", qty = 4 },
    } },
    { name = "Netherpearl Cuffs", outputQty = 1, mats = {
        { name = "Bolt of Mageweave", qty = 10 },
        { name = "Heavy Silken Thread", qty = 3 },
        { name = "Magenta Dye", qty = 4 },
        { name = "Cerulean Dye", qty = 2 },
        { name = "Black Pearl", qty = 6 },
    } },
    { name = "Black Waistcord", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 8 },
        { name = "Heavy Silken Thread", qty = 4 },
        { name = "Magenta Dye", qty = 8 },
        { name = "Cerulean Dye", qty = 5 },
        { name = "Black Pearl", qty = 12 },
    } },
    { name = "Runecloth Reagent Bag", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Rugged Leather", qty = 2 },
        { name = "Rune Thread", qty = 1 },
        { name = "Viridian Dye", qty = 1 },
    } },
    { name = "Black Sandals", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 6 },
        { name = "Heavy Silken Thread", qty = 4 },
        { name = "Magenta Dye", qty = 6 },
        { name = "Cerulean Dye", qty = 4 },
        { name = "Black Pearl", qty = 6 },
        { name = "Pristine Leather", qty = 4 },
    } },
    { name = "Runecloth Cuffs", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 5 },
        { name = "Ironweb Spider Silk", qty = 1 },
        { name = "Rune Thread", qty = 1 },
    } },
    { name = "Mooncloth Reagent Bag", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Mooncloth", qty = 1 },
        { name = "Rune Thread", qty = 1 },
        { name = "Viridian Dye", qty = 10 },
        { name = "Magenta Dye", qty = 1 },
        { name = "Cerulean Dye", qty = 1 },
    } },
    { name = "Venomspew Gloves", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Small Brilliant Shard", qty = 1 },
        { name = "Essence of Air", qty = 3 },
        { name = "Rune Thread", qty = 6 },
    } },
    { name = "Venomspew Cord", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 6 },
        { name = "Small Brilliant Shard", qty = 1 },
        { name = "Essence of Air", qty = 3 },
        { name = "Rune Thread", qty = 6 },
    } },
    { name = "Venomspew Footpads", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 5 },
        { name = "Small Brilliant Shard", qty = 1 },
        { name = "Essence of Air", qty = 3 },
        { name = "Rune Thread", qty = 6 },
    } },
    { name = "Blueprint: Loom", outputQty = 1, mats = {
        { name = "Bottled Screams", qty = 1 },
        { name = "Bolt of Runecloth", qty = 4 },
        { name = "Simple Wood", qty = 4 },
    } },
    { name = "Bottomless Reagent Bag", outputQty = 1, mats = {
        { name = "Bolt of Runecloth", qty = 8 },
        { name = "Mooncloth", qty = 4 },
        { name = "Large Brilliant Shard", qty = 2 },
        { name = "Pristine Leather", qty = 5 },
        { name = "Rune Thread", qty = 2 },
        { name = "Pristine Hide", qty = 5 },
        { name = "Pristine Scale", qty = 5 },
    } },
    { name = "Demonheart Leggings", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 5 },
        { name = "Mooncloth", qty = 3 },
        { name = "Bolt of Runecloth", qty = 22 },
        { name = "Rune Thread", qty = 8 },
    } },
    { name = "Demonheart Spaulders", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 3 },
        { name = "Mooncloth", qty = 2 },
        { name = "Bolt of Runecloth", qty = 16 },
        { name = "Rune Thread", qty = 8 },
    } },
    { name = "Fel Cape", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 1 },
        { name = "Mooncloth", qty = 1 },
        { name = "Bolt of Runecloth", qty = 5 },
    } },
    { name = "Felblood Soul Bag", outputQty = 1, mats = {
        { name = "Felcloth", qty = 8 },
        { name = "Bolt of Runecloth", qty = 6 },
    } },
    { name = "Leggings of Conviction", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 5 },
        { name = "Mooncloth", qty = 3 },
        { name = "Bolt of Runecloth", qty = 22 },
        { name = "Rune Thread", qty = 8 },
    } },
    { name = "Manaflare Pants", outputQty = 1, mats = {
        { name = "Malleable Essence of Nature", qty = 5 },
        { name = "Mooncloth", qty = 3 },
        { name = "Bolt of Runecloth", qty = 22 },
        { name = "Rune Thread", qty = 8 },
    } },
}

return recipesByProfession
