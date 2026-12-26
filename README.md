# Auction House Cost Calculator

A World of Warcraft addon that adds a shopping list window to the Auction House. It's an early work in progress.

## What it does now

- Opens a window docked to the right side of the Auction House, and closes with it
- Switches between two tabs, Shopping List and Professions (both are still empty)
- Shows or hides the window with `/ahcc` while the Auction House is open

## Where it's going

- **Shopping list:** add the items you need, see what they cost in total, and hopefully buy everything on the list with one button
- **Profession profits:** compare what a craft's materials cost with what it sells for, to see whether it's worth making, then buy the materials that are available on the Auction House

## How I'm building it

I'm writing the addon's code myself, with [Claude Code](https://claude.com/claude-code) as a guide. It reads my code, explains how the WoW API works, lays out the next step, and checks what I wrote. I do the coding in `AuctionHouseCostCalculator.lua`.

The guiding comes from a skill in this repo, [`guideme`](.claude/skills/guideme/SKILL.md), which tells Claude to explain a change instead of writing it for me. I found the skill in [SemyonSinchenko/sem-skills](https://github.com/SemyonSinchenko/sem-skills). The copy here was slightly modified on 2026-12-24 (small fixes to wording and formatting), and it stays under the original [GPL-3.0 license](.claude/skills/guideme/LICENSE).

`CraftingTab.txt` and `RecipesByProfession.lua` are left over from an earlier version, and the addon doesn't load them.

## Installing

Put the files in a folder named `AuctionHouseCostCalculator` inside your WoW `Interface/AddOns` folder, then restart the game.
