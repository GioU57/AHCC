# Changelog

## 1.5

### New
- **Enchants Tab:** Added an **Enchants** tab (panel inside the main window in both Modern and Classic UIs) with per-slot dropdowns across 9 profession slots (`Neck`, `Back`, `Chest`, `Wrist`, `Hands`, `Legs`, `Feet`, `Weapon`, `Ranged`), automatically prioritizing enchants that match your spec's stats (e.g., Strength/AP/Crit/Hit for Warrior DPS) while still listing every enchant below.
- **100% Profession Enchant Coverage:** Added all 28 AH-buyable Blacksmithing, Engineering, and Leatherworking enhancements and all 178 Enchanting formulas with verified **WoW Forever** / Classic reagents (`EnchantPresets.lua`). Clicking **Add** adds the AH item/scroll if found, or its AH-buyable crafting materials.
- **Load Enchant List:** One button replaces your Shopping List with all selected enchant items/materials across slots (asking first if your list already has items).
- **BoP Reagent Reminder Popup:** Excludes non-AH dungeon/world drops (`Blood of Heroes`, `Frayed Abomination Stitching`, `Skin of Shadow`, `Stratholme Holy Water`) from your Shopping List so they never stall **Scan AH** or **Buy All**, and shows a popup telling you which items are missing for each enchant when adding/loading and after **Buy All** finishes.
- **First-Login UI Theme Popup:** Prompts new users to pick **Modern** or **Classic** UI on first login, and moved the **Theme: Modern / Classic** toggle button onto the main bar in both UIs.
- **Automated GitHub Releases:** Added `.github/workflows/release.yml` to automatically build and publish a GitHub Release zip whenever a `v*` tag is pushed.

### Improved
- **Auctionator Import:** Dynamically detects the `"Name"` column in Auctionator CSV exports (handling any tab's column layout and headerless rows) and falls back to partial matching for shopping list terms exported without **Exact Search**.
- **Classic UI Polish:** Switched quantity buttons to `<` and `>`, added fading `"Enter a name for your list"` placeholder to the Saved Lists box, clipped input placeholders so they never bleed past box edges, and updated the Classic import panel hint to reference the `^` button.
- **Unified Add Button:** Enchant rows now always label their action button **Add**.

## 1.4.2

### New
- **Classic / Modern UI Toggle:** Added an option to switch between the Modern dark-slate UI and the Classic Blizzard frame UI (`CraftBasketDB.uiTheme`).
- Toggle anytime via the **Theme: Modern / Classic** button on the **Saved Lists** tab, or with `/cbasket theme`, `/cbasket classic`, or `/cbasket modern` (prompts to reload the UI).

## 1.4.1

### Fixed
- Moved the `-` / `[qty]` / `+` stepper buttons further left so they no longer overlap gold/silver/copper prices.

## 1.4

### Changed
- **Modern Dark-Slate UI Redesign:** Replaced the default Blizzard frame and bevel buttons with a sleek dark-slate (`#14161D`) and gold-accent (`#E5B84B`) interface using `BackdropTemplate`.
- **AH-Matched Sizing:** Sized to match the Auction House height at a balanced width (`~520px`), docked cleanly to the right of `AuctionHouseFrame`.
- **Segmented Tabs & Header:** Added a compact header bar with version badge, price age status, and close button, plus underline-style **Shopping List**, **Saved Lists**, and **Professions** tabs.
- **Improved Shopping List Rows & Footer:** Added cropped 22×22 icons with quality-colored borders and item names, alternating row stripes, hover highlights, a compact `- [qty] +` stepper, crisp shadowless text on gold primary buttons, and a sticky footer with `Total:`, `Buy All`, and `Buy Next`.
- **Collapsible Import Panel:** Starts collapsed by default so the shopping list uses the full window height until you click **Import**.

## 1.3.2

### Changed
- Added **Dense Weightstone** (+8 weapon damage for blunt weapons) alongside **Elemental Sharpening Stone** and **Dense Sharpening Stone** for *Warrior - DPS*, *Paladin - Retribution*, *Rogue - DPS*, and *Shaman - Enhancement*.

## 1.3.1

### New
- **First-login consumable presets popup:** the first time you log into a character, CraftBasket asks if you would like to import predetermined consumable lists (based on `wowsims/forever`) into your Saved Lists.
- **Auto-load on AH open:** accepting your spec's list automatically enables **Auto** for it so it loads whenever you open the Auction House.
- **Spec detection:** checks your talent trees and selects your spec if you have at least 21 points in a tree or its final-tier (capstone) talent, offering **My Spec** (or **My Class** if no tree qualifies yet), **All Classes**, or **No**.
- **Predetermined AH consumable lists** for all 9 classes and 18 specs (96 unique Auction House items with pre-cached names), including budget/alternative tiers for each buff slot and Blasted Lands quest turn-in items (`Snickerfang Jowl`, `Blasted Boar Lung`, `Scorpok Pincer`, `Basilisk Brain`, `Vulture Gizzard`):
  - **Druid:** Balance, Feral Bear, Feral Cat, Restoration
  - **Hunter:** DPS
  - **Mage:** DPS
  - **Paladin:** Holy, Protection, Retribution
  - **Priest:** DPS (Shadow), Healer
  - **Rogue:** DPS
  - **Shaman:** Elemental, Enhancement, Restoration
  - **Warlock:** DPS
  - **Warrior:** DPS, Protection

## 1.2.1

### New
- Without Auctionator, prices are now scanned automatically when you open the Auction House, at most once every 15 minutes.
- **Auto button** on each saved list: loads that list every time you open the Auction House, replacing what's on your shopping list. Only one list can be on Auto.
- **Export** a saved list, or all of them with **Export All**, as text for Auctionator or another CraftBasket player.
- Item icons in the search dropdown.
- Item tooltips when you point at an item in the search dropdown.

### Changed
- The search dropdown is now as wide as its longest item name.
- Loading a saved list now always replaces your shopping list, and asks first if it has items on it. The option to add to your list is gone.

## 1.2

### New
- **Buy All:** confirm the estimated total once, then buy one item per click. It asks again if an item has no price or costs over 1.5 times what your list says.
- **Skip button** when buying, to move on to the next item.
- **Sort button:** sorts your list by cost, low to high. Click again for high to low.
- **Auctionator shopping lists:** paste an export into the import box and each list is added to Saved Lists, with its amounts. You can import several lists at once.
- Item icons in the shopping list.
- A hint in the import box that shows what to paste and how to hide the panel.

### Changed
- **No** now stays on the current item when buying, so you can change the amount and try again.
- Amounts save as you type, so you don't need to press Enter. Clicking somewhere else leaves the box.
- Escape leaves the amount box without undoing what you typed.
