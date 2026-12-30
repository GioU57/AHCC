# Function reference

Every function the addon uses, what it takes and gives back, a small example, and where it's used in the project. The examples are made up, so they show the idea without being the addon's own code.

The game doesn't load this file. For more detail on any WoW function, search its name on the [Warcraft Wiki](https://warcraft.wiki.gg/wiki/World_of_Warcraft_API).

**Contents**

1. [How to read this](#1-how-to-read-this)
2. [The addon's own functions](#2-the-addons-own-functions)
3. [Lua basics](#3-lua-basics)
4. [Tables](#4-tables)
5. [Text](#5-text)
6. [Making things on screen](#6-making-things-on-screen)
7. [Size and position](#7-size-and-position)
8. [Showing and hiding](#8-showing-and-hiding)
9. [Text labels and buttons](#9-text-labels-and-buttons)
10. [Text boxes](#10-text-boxes)
11. [Scrolling](#11-scrolling)
12. [Reacting to clicks, keys and the mouse](#12-reacting-to-clicks-keys-and-the-mouse)
13. [Dragging the window](#13-dragging-the-window)
14. [Items, money and the cursor](#14-items-money-and-the-cursor)
15. [Hooking into the game](#15-hooking-into-the-game)
16. [Saved data and slash commands](#16-saved-data-and-slash-commands)
17. [Coming up in later steps](#17-coming-up-in-later-steps)
18. [Common mistakes](#18-common-mistakes)

---

## 1. How to read this

`name(a, b, [c]) → result` means: the function takes `a` and `b`, can also take `c`, and gives back `result`.

**Dot or colon?**

- `C_Item.GetItemInfoInstant(...)` uses a **dot**. The function just lives inside `C_Item`.
- `myButton:Show()` uses a **colon**. You're telling `myButton` to do something, and the colon passes `myButton` in for you.

Anything you do *to* a frame, button, text box or string uses a colon.

**With or without `()`?**

- `doThing()` **runs** the function now.
- `doThing` **hands it over** so something else can run it later.

---

## 2. The addon's own functions

| Function | What it does | Gives back |
|---|---|---|
| `findItem(itemID)` | Looks for an item in the current list | Its position, or `nil` |
| `nameMatches(name, typed)` | Checks that every typed word is somewhere in the name, in any order | `true` or `false` |
| `rememberName(itemID)` | Stores an item's name in `CraftBasketDB.names` under its ID, if the game has loaded the name | nothing |
| `findItemID(text)` | Finds the item for a typed ID, link or full name. It also checks the names in `CraftBasketDB.names` | The item's ID, or `nil` |
| `rememberPrice(itemID, count, buyout)` | Works out the price for one, and stores it in `CraftBasketDB.prices` if it's the first or the lowest so far | nothing |
| `readGroup(first, total)` | Reads up to 1,000 listings from a scan, starting at `first`. Then it reads the next group a moment later, or finishes | nothing |
| `startScan(auto)` | Asks for every listing, unless you have Auctionator or it's been less than 15 minutes. With `auto` set to `true`, it doesn't print why it isn't scanning | nothing |
| `finishScan()` | Counts the items that got a price, prints it and refreshes the list | nothing |
| `getPrice(itemID)` | Finds the price for one: from Check Prices first, then Auctionator, then `CraftBasketDB.prices` | The price in copper, or `nil` |
| `sendCheck()` | Asks the Auction House for the prices of only the items on your list | nothing |
| `finishCheck()` | Stores what Check Prices found and refreshes the list | nothing |
| `itemCost(item)` | Works out what one row costs: the price for one, times how many you need | The cost in copper, or `nil` if there's no price |
| `listTotal()` | Adds up what the whole list costs | Two answers: the total, and how many items have no price |
| `sortList(highFirst)` | Sorts the list by what each row costs, lowest first, or highest first if `highFirst` is `true`. Items without a price go last | nothing |
| `showAge()` | Shows where the prices come from or how old they are, at the top right of the window | nothing |
| `nextToBuy()` | Looks for the first item on your list that you haven't skipped | The item, or `nil` at the end of the list |
| `startBuying(auto)` | Asks for the final price of the next item. Only works from a click. With `auto` set to `true`, the item is bought without a popup if the price is close to your list's | nothing |
| `skipItem(reason)` | Prints why, remembers to pass over this item, cancels its purchase if the price hasn't come in yet, and calls `stopBuying` | nothing |
| `findForSale()` | Asks how many of an item are for sale, when there weren't enough | nothing |
| `readForSale()` | Counts those listings, so the next click on Buy Next buys what's there | nothing |
| `stopBuying()` | Forgets which item you're buying, closes the popup and makes the buy buttons work again. It also ends Buy All once nothing is left | nothing |
| `readNamedList(line)` | Reads one named list from an Auctionator export, such as `consume^"mighty rage potion";;0;0;0;0;0;0;0;0;;#;;5^linen cloth` | Three answers: the list's name, its items, and the names it couldn't find |
| `importNamedLists(lines)` | Puts each named list in Saved Lists, and asks first if a name is already used | nothing |
| `saveImported(lists)` | Stores the imported lists in `CraftBasketDB.savedLists` and opens the Saved Lists tab so you can load them | nothing |
| `findMatches(typed)` | Collects the remembered names that match the typed text | A list of `{itemID, name}`, empty if nothing is typed |
| `createMatchRow(index)` | Builds one clickable dropdown row, once. Clicking it adds the item and clears the search box | The row |
| `showMatches()` | Shows up to 5 matches for the search box in the dropdown, makes it as wide as the longest name, or hides it if there are none | nothing |
| `addTyped()` | Adds the item in the search box to the list, and clears the box | The item's ID, or `nil` if the game doesn't know it |
| `searchAH(text)` | Searches for the text on the Auction House's own page. Pressing Enter and shift-clicking a link both use it | nothing |
| `addItem(itemID, [qty])` | Adds an item, or raises its quantity if it's already there. `qty` is 1 if left out | nothing |
| `removeItem(itemID)` | Takes an item off the list | nothing |
| `setQty(itemID, qty)` | Sets an item's quantity, never below 1 | nothing |
| `copyList(list)` | Makes a separate copy of a list | The new list |
| `saveList(name)` | Stores a copy of the current list under a name | nothing |
| `loadList(name)` | Replaces the current list with a copy of a saved one | nothing |
| `exportText(listName)` | Writes a saved list as one line of text, the way Auctionator does | The text |
| `showExport(names)` | Shows the export text for these saved lists, selected and ready to copy | nothing |
| `closeExport()` | Closes the export text and shows the saved lists again | nothing |
| `deleteList(name)` | Removes a saved list, and turns Auto off if it was the automatic one | nothing |
| `createRow(index)` | Builds one empty row, once | The row |
| `refreshList()` | Fills the rows in from the saved list, hides extra rows and shows the total | nothing |
| `getSavedNames()` | Collects the names of the saved lists in alphabetical order | A numbered list of names |
| `createSavedRow(index)` | Builds one empty saved list row, once | The row |
| `refreshSavedLists()` | Fills in the saved list rows and hides extra ones | nothing |
| `ShowTab(tabNumber)` | 1 shows the shopping list, 2 shows Professions, 3 shows Saved Lists | nothing |
| `AttachToAH()` | Docks the window to the Auction House | nothing |

**Inside `createRow`**, so only that row can use them:

| Function | What it does |
|---|---|
| `saveAndNext(self)` | Saves the typed quantity and moves to the next row's box |
| `updateRemove()` | Shows the X if the mouse is over the row, otherwise hides it |

`addItem`, `removeItem` and `setQty` all call `refreshList` at the end, so the window updates by itself. `saveList` and `deleteList` do the same with `refreshSavedLists`.

**What's stored on each row:** `row.name`, `row.qty`, `row.down`, `row.up`, `row.cost`, `row.remove` and `row.itemID`.

---

## 3. Lua basics

### `local`
Makes a variable or function that only this file, function or block can see.

```lua
local score = 10
```

To use a function above the place where it's written, make the name first and fill it in later:

```lua
local sayHi              -- the name exists now

local function greet()
    sayHi()              -- fine, as long as greet runs after sayHi is filled in
end

function sayHi()         -- no "local" here, or it would be a second sayHi
    print("Hi")
end
```

**In the project:** `refreshList` is made this way so `addItem` can call it.

### `if` / `elseif` / `else`
`nil` and `false` count as no. **Everything else counts as yes, including 0 and `""`**, which is different from JavaScript.

```lua
if lives > 1 then
    print("Keep going")
elseif lives == 1 then
    print("Careful")
else
    print("Game over")
end
```

| Lua | JavaScript |
|---|---|
| `and` | `&&` |
| `or` | `\|\|` |
| `not` | `!` |
| `==` | `===` |
| `~=` | `!==` |

### `and`: check that something exists first
Lua stops at the first "no", so the second half never runs on something that's missing.

```lua
if pet and pet:IsShown() then
```

**In the project:** checking for the next row in `saveAndNext`.

### `or`: use a backup value

```lua
name = name or "Unknown"
```

**In the project:** `qty = qty or 1` in `addItem`, reusing or making a row in `refreshList`, and showing the ID when a name isn't loaded.

### `or`: either one is enough
Lua stops at the first "yes", so the check for `nil` goes first.

```lua
if best == nil or score > best then
    best = score
end
```

The other way around, Lua would compare `nil` with a number before it got to the `nil` check, and that's an error.

**In the project:** storing a price in `rememberPrice`, either because it's the first one or because it's lower.

### Counting loop
`for i = first, last, [step] do`. Includes `last`. Doesn't run at all if `first` is already past `last`.

```lua
for i = 1, 3 do
    print(i)      -- 1, 2, 3
end
```

**In the project:** hiding leftover rows in `refreshList`, and reading the scan's listings. Those are numbered from 0, so that loop goes from `0` to `total - 1`.

### `_`: skip answers you don't need
Some functions give back several answers, always in the same order. To reach a later one, you need a name for every answer before it. `_` is the usual name for one you won't use.

```lua
local _, _, price = getNameSizeAndPrice()
```

**In the project:** reading a listing, where only 3 of the 18 answers are needed.

### A function can give back more than one answer
Put a comma between them, on both sides. They're matched by **order**, not by name.

```lua
local function countPets()
    local cats, dogs = 2, 1
    return cats, dogs
end

local first, second = countPets()   -- 2 and 1
```

After that they're two normal variables, and you use whichever one you want by its name. If you put `countPets()` straight inside another function's `()`, **both** answers go in.

**In the project:** `listTotal` gives back the total and how many items have no price.

### `tonumber(value) → number or nil`
Turns text into a number. Gives `nil` if it isn't one.

```lua
tonumber("42")      -- 42
tonumber("hello")   -- nil
```

**In the project:** letting Add Item accept an item ID, and turning an amount in the import into a number.

### `math.max(a, b, ...) → number`
Gives back the biggest. Handy for a lowest allowed value.

```lua
math.max(1, -5)   -- 1
math.max(1, 20)   -- 20
```

**In the project:** keeping quantities at 1 or more in `setQty`, and keeping the list's height above 0.

### `math.min(a, b, ...) → number`
Gives back the smallest. Handy for a highest allowed value.

```lua
math.min(100, 60)    -- 60
math.min(100, 250)   -- 100
```

The order of the numbers doesn't matter in `math.max` or `math.min`.

**In the project:** using 5 dropdown rows at most, and stopping a group at the very last listing.

### `math.floor(number) → number`
Rounds down to a whole number.

```lua
math.floor(83.9)   -- 83
```

**In the project:** the price for one in `rememberPrice`, because there's nothing smaller than 1 copper.

### `math.ceil(number) → number`
Rounds up to a whole number.

```lua
math.ceil(4.1)   -- 5
```

**In the project:** the minutes left until your next scan. Rounded down, the last minute would show as 0.

### A function can call itself
It needs a check that makes it stop, or it never ends.

```lua
local function countDown(number)
    print(number)
    if number > 0 then
        countDown(number - 1)
    end
end

countDown(3)   -- 3, 2, 1, 0
```

**In the project:** `readGroup` calls itself for the next group, until it has read the last listing.

### `print(...)`
Writes to chat. Puts a space between things separated by commas.

```lua
print("Score:", 10)   -- Score: 10
```

**In the project:** "Item was not found" messages. Also the easiest way to see what a variable holds.

---

## 4. Tables

One type covers both JavaScript arrays and objects.

```lua
local colors = { "red", "green" }         -- numbered, starting at 1, not 0
local pet = { name = "Rex", age = 4 }     -- named parts
```

### `#table → number`
How many things are in a numbered list.

```lua
#colors   -- 2
```

**In the project:** finding the first leftover row and setting the scroll height.

### `ipairs(table)`
Goes through a numbered list in order. Gives the position and the thing.

```lua
for index, color in ipairs(colors) do
    print(index, color)
end
```

**In the project:** `findItem`, `copyList` and `refreshList`.

### `pairs(table)`
Goes through **everything**, including named parts, in no particular order.

```lua
for key, value in pairs(pet) do
    print(key, value)
end
```

**In the project:** `getSavedNames`, because saved lists are stored by name.

### `table.insert(table, value)`
Adds to the end of a numbered list.

```lua
table.insert(colors, "blue")
```

**In the project:** `addItem`, `copyList`, and adding the window to `UISpecialFrames`.

### `table.remove(table, position) → the removed thing`
Takes something out of a numbered list and moves the rest up.

```lua
table.remove(colors, 1)
```

**In the project:** `removeItem`.

### `table.sort(table, [comesFirst])`
Puts a numbered list in order. `comesFirst` is your own function that gets two things from the list and gives back `true` if the first one goes before the second. Changes the table you give it and returns nothing.

```lua
table.sort(colors)
```

**In the project:** `getSavedNames`, and `sortList` with its own function.

### Storing things by name
Square brackets use whatever is **inside** the variable. A dot uses the word itself.

```lua
local ages = {}
local who = "Rex"

ages[who] = 4        -- same as ages["Rex"]
print(ages[who])     -- 4
print(ages.who)      -- nil, because it looks for a key called "who"
ages[who] = nil      -- removes it
```

`table.remove` doesn't work on named keys. Set them to `nil` instead.

**In the project:** `rows[index]`, and `CraftBasketDB.savedLists`.

### `=` doesn't copy a table

```lua
local a = { age = 4 }
local b = a
b.age = 9
print(a.age)   -- 9, because a and b are the same table
```

**In the project:** the reason `copyList` exists.

---

## 5. Text

### `text .. text`: joining
Two dots join two texts into one. Numbers can be joined on too. It doesn't add spaces, so put those inside the quotes.

```lua
local line = "Level " .. 5     -- "Level 5"
line = line .. " mage"         -- "Level 5 mage"
```

JavaScript uses `+` and `+=` for this. In Lua, `+` is only for numbers, and there's no `+=`.

**In the project:** the total at the bottom of the window, and how old your prices are.

### `text:match(pattern) → each part in ( )`
Finds the **first** match. Gives `nil` if there isn't one.

```lua
local day, month = ("25 December"):match("(%d+) (%a+)")   -- "25", "December"
```

### `text:gmatch(pattern)`
Finds **every** match, one per time around a loop.

```lua
for word in ("one two three"):gmatch("%a+") do
    print(word)
end
```

**In the project:** the import uses `gmatch` to get each line, then `match` to get the name from it, and the amount if there is one. It reads `10,"Linen Cloth"` (an export, where 10 is the price), `10 Linen Cloth`, `10x Linen Cloth` and `Linen Cloth`. A line with a `^` in it is a named list from Auctionator, and goes to `readNamedList`.

### `text:lower() → text in small letters`
Gives back a new text and leaves the old one alone, so store the answer: `name = name:lower()`.

### `text:find(word, start, plain) → position, or nil`
Looks for a word inside a text. `1` starts at the first letter. `true` means plain text, so symbols like `-` aren't treated as a pattern.

```lua
print(("red apple"):find("app", 1, true))   -- 5  7
print(("red apple"):find("pear", 1, true))  -- nil
```

**In the project:** `nameMatches` uses both.

### Pattern symbols

| Symbol | Means |
|---|---|
| `%d` | a digit |
| `%a` | a letter |
| `%S` | anything except a space, so `%S+` is one word |
| `.` | any character |
| `+` | one or more |
| `-` | as few as possible |
| `^` at the start | must begin here |
| `[^ ]` | any character **except** these |
| `( )` | give me this part back |

---

## 6. Making things on screen

### `CreateFrame(type, [name], [parent], [template]) → frame`

- **type:** what kind of thing it is
- **name:** a global name, usually `nil`
- **parent:** what it belongs to. It moves, shows and hides with its parent
- **template:** a ready-made look

```lua
local button = CreateFrame("Button", nil, UIParent, "UIPanelButtonTemplate")
button:SetSize(100, 24)
button:SetPoint("CENTER")
button:SetText("Click me")
```

| Type | For | In the project |
|---|---|---|
| `"Frame"` | A plain container | `mainFrame`, `listPanel`, rows |
| `"Button"` | Something to click | Add Item, Scan AH, arrows, X |
| `"EditBox"` | Something to type in | `textEntryBox`, `pasteBox`, `row.qty` |
| `"ScrollFrame"` | A window onto something taller | The list and the paste box |

| Template | Look | In the project |
|---|---|---|
| `"BasicFrameTemplateWithInset"` | A full window with a title bar and close button | `mainFrame` |
| `"InsetFrameTemplate"` | A dark box with a border | `listBox`, `importPanel` |
| `"UIPanelButtonTemplate"` | The standard red button | Every button |
| `"InputBoxTemplate"` | A one-line text box | `textEntryBox`, `row.qty` |
| `"UIPanelScrollFrameTemplate"` | A scroll frame with a scroll bar | Both scroll frames |

### `frame:CreateFontString([name], layer, font) → label`
Makes a text label on a frame. It needs a position before it shows up.

```lua
local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
label:SetPoint("TOP", button, "BOTTOM", 0, -4)
label:SetText("Hello")
```

**In the project:** "Shopping List", the window title and `row.name`.

---

## 7. Size and position

### `frame:SetPoint(point, relativeTo, relativePoint, x, y)`
Pins one spot on a frame to a spot on another. **Positive x is right, positive y is up**, so going down is negative.

```lua
-- box's left side goes 10 to the right of icon's right side
box:SetPoint("LEFT", icon, "RIGHT", 10, 0)
```

The spots are `TOPLEFT`, `TOP`, `TOPRIGHT`, `LEFT`, `CENTER`, `RIGHT`, `BOTTOMLEFT`, `BOTTOM` and `BOTTOMRIGHT`.

- **Two opposite corners** stretch the frame between them.
- **Setting the same point again** moves it. The CSV button does this to grow and shrink the list.

### Other size and position functions

| Function | What it does | In the project |
|---|---|---|
| `frame:SetSize(width, height)` | Sets both. **Width first** | Buttons and rows |
| `frame:SetWidth(width)` | Sets the width | `pasteBox`, `dropdown` |
| `frame:SetHeight(height)` | Sets the height | `importPanel`, `listContent` |
| `frame:GetSize() → width, height` | Reads both | Matching the Auction House's height |
| `label:GetStringWidth() → width` | How wide the text is | Sizing the Professions button |
| `label:GetStringHeight() → height` | How tall the text is | Sizing the Professions button |
| `frame:ClearAllPoints()` | Removes every pin, so it can go somewhere new | Docking the window |
| `frame:SetParent(parent)` | Changes what it belongs to | Attaching to the Auction House |
| `frame:SetFrameStrata(layer)` | Sets how far in front it is, such as `"MEDIUM"`, `"HIGH"` or `"DIALOG"` | Keeping the window in front |

---

## 8. Showing and hiding

| Function | What it does | In the project |
|---|---|---|
| `frame:Show()` | Shows it | Panels, rows, the X |
| `frame:Hide()` | Hides it, and everything inside it | Panels, leftover rows, the X |
| `frame:SetShown(true/false)` | Shows it for `true`, hides it for `false`. A check can go straight in: `box:SetShown(count > 0)` | The dropdown |
| `frame:IsShown() → true/false` | Is it set to show? | The CSV button, `saveAndNext`, `/cbasket` |
| `frame:IsMouseOver() → true/false` | Is the mouse on it? | `updateRemove` |

```lua
if panel:IsShown() then
    panel:Hide()
else
    panel:Show()
end
```

---

## 9. Text labels and buttons

| Function | What it does | In the project |
|---|---|---|
| `thing:SetText(text)` | Changes the text on a label, button or text box | Everywhere |
| `thing:GetText() → text` | Reads the text | Add Item and Import |
| `button:SetHighlightTexture(picture)` | The picture a button shows while the mouse is over it. You set it once, with no event | Dropdown rows |
| `button:SetEnabled(true/false)` | `false` turns the button grey, and clicks do nothing | Buy Next, while it's busy |

---

## 10. Text boxes

| Function | What it does | In the project |
|---|---|---|
| `box:SetAutoFocus(true/false)` | Whether it grabs the keyboard as soon as it appears | Off on every box |
| `box:SetNumeric(true/false)` | Only allow digits | `row.qty` |
| `box:GetNumber() → number` | Reads the text as a number. Empty gives 0 | The arrows and `saveAndNext` |
| `box:SetMultiLine(true/false)` | Allow more than one line | `pasteBox` |
| `box:SetFontObject(font)` | Sets the font. Needed when there's no template | `pasteBox` |
| `box:SetFocus()` | Puts the cursor in it | Clicking the paste area, moving to the next row |
| `box:ClearFocus()` | Lets go of the keyboard | Escape and Enter |
| `box:HasFocus() → true/false` | Is someone typing in it? | Shift-clicking an item link |

```lua
local ageBox = CreateFrame("EditBox", nil, UIParent, "InputBoxTemplate")
ageBox:SetSize(40, 20)
ageBox:SetPoint("CENTER")
ageBox:SetAutoFocus(false)
ageBox:SetNumeric(true)
```

---

## 11. Scrolling

### `scrollFrame:SetScrollChild(child)`
Puts one frame inside the scroll frame. The child holds the content, and it scrolls when it's **taller** than the scroll frame.

```lua
local scroll = CreateFrame("ScrollFrame", nil, UIParent, "UIPanelScrollFrameTemplate")
scroll:SetSize(200, 100)
scroll:SetPoint("CENTER")

local content = CreateFrame("Frame", nil, scroll)
content:SetSize(200, 500)
scroll:SetScrollChild(content)
```

The template's scroll bar sits **outside** the right edge, so leave about 28 pixels of room for it.

**In the project:** `listContent` holds the rows, and `pasteBox` is the paste area's child.

---

## 12. Reacting to clicks, keys and the mouse

### `frame:SetScript(event, function)`
Runs your function when something happens. **Replaces** any function already there. Works like JavaScript's `addEventListener`.

```lua
button:SetScript("OnClick", function(self)
    print("Clicked!")
end)
```

`self` is the thing it happened to, so here it's the button. You can also hand over a function by name, with no `()`:

```lua
local function sayHi()
    print("Hi")
end
button:SetScript("OnClick", sayHi)
```

### `frame:HookScript(event, function)`
The same, but **adds** your function and keeps the one already there. Use it on frames you didn't make, or ones with a template.

```lua
button:HookScript("OnLeave", sayHi)
```

### Events used so far

| Event | When it runs | In the project |
|---|---|---|
| `"OnClick"` | A button is clicked | Every button |
| `"OnEnter"` | The **mouse** moves onto it | Rows |
| `"OnLeave"` | The mouse moves off it | Rows and everything in them |
| `"OnMouseDown"` | The mouse is pressed on it | Clicking the paste area |
| `"OnEnterPressed"` | The **Enter key**, in a text box | `row.qty`, `textEntryBox` |
| `"OnTabPressed"` | The Tab key, in a text box | `row.qty` |
| `"OnEscapePressed"` | The Escape key, in a text box | `row.qty`, `pasteBox` |
| `"OnTextChanged"` | The text in a box changes, by typing or by `SetText`. The second thing it gets is `true` only when you typed | `textEntryBox`, `pasteBox`, `row.qty` |
| `"OnEditFocusGained"` and `"OnEditFocusLost"` | The cursor goes into a text box, or leaves it | `row.qty` |
| `"OnReceiveDrag"` | Something is dropped on it | `textEntryBox` |
| `"OnShow"` / `"OnHide"` | It appears or disappears | Following the Auction House |
| `"OnDragStart"` / `"OnDragStop"` | Dragging starts or stops | Moving the window |

### `frame:RegisterEvent("EVENT_NAME")`
Signs a frame up for news from the game. When it happens, the frame's `OnEvent` function runs. One `OnEvent` covers every event the frame signed up for, and `event` says which one it was.

```lua
local goldWatcher = CreateFrame("Frame")
goldWatcher:RegisterEvent("PLAYER_MONEY")
goldWatcher:SetScript("OnEvent", function(self, event)
    print("Your gold changed")
end)
```

`frame:UnregisterEvent("EVENT_NAME")` stops listening. `scanWatcher` does this after the first answer, because the game sends that event more than once.

**In the project:**

| Event | Heard by | When it happens |
|---|---|---|
| `AUCTION_HOUSE_BROWSE_RESULTS_UPDATED` | `browseWatcher` | A new search came back |
| `AUCTION_HOUSE_BROWSE_RESULTS_ADDED` | `browseWatcher` | More results loaded as you scrolled |
| `REPLICATE_ITEM_LIST_UPDATE` | `scanWatcher` | The listings from a full scan arrived |
| `COMMODITY_PRICE_UPDATED` | `buyWatcher` | The final price came in. Brings the price for one and the price for all |
| `COMMODITY_PRICE_UNAVAILABLE` | `buyWatcher` | There aren't enough for sale |
| `COMMODITY_PURCHASE_SUCCEEDED` | `buyWatcher` | You bought it |
| `COMMODITY_PURCHASE_FAILED` | `buyWatcher` | You didn't get it |

Each frame has its own `OnEvent`, so the watchers don't replace each other's.

### Values that come with an event
Some events bring extra values. They arrive after `event`, in a fixed order, and you pick the names. Check `event` first, because the other events on that frame don't bring the same values.

```lua
local dog = CreateFrame("Frame")
dog:RegisterEvent("DOG_HUNGRY")   -- made-up events
dog:RegisterEvent("DOG_ASLEEP")
dog:SetScript("OnEvent", function(self, event, dogName, food)
    if event == "DOG_HUNGRY" then
        print(dogName, "wants", food)
    end
end)
```

**In the project:** `buyWatcher` gets the price for one and the price for all of them from `COMMODITY_PRICE_UPDATED`.

### `frame:EnableMouse(true/false)`
Lets a plain frame notice the mouse. Buttons and text boxes already do.

**In the project:** rows, the paste area and the window.

### Asking "are you sure?"
There are two halves. First, describe the popup once by adding an entry to the game's `StaticPopupDialogs` table:

```lua
StaticPopupDialogs["MYADDON_SELL"] = {
    text = "Do you want to sell %s?",
    button1 = "Yes",
    button2 = "No",
    timeout = 0,
    hideOnEscape = true,
    OnAccept = function(self, data)
        print("Sold", data)
    end
}
```

You make up the entry's name. The names inside it must match exactly, capitals included: `onAccept` would be ignored.

| Name | What it does |
|---|---|
| `OnAccept` | The function for Yes |
| `OnCancel` | The function for No. It also runs when you press Escape |
| `button3` and `OnAlt` | The text and the function for a third button |
| `hideOnEscape = true` | Lets Escape close the popup |
| `timeout = 0` | The popup never closes by itself |
| `noCancelOnReuse = true` | Showing the popup again while it's open doesn't count as a No |

### `StaticPopup_Show(which, [text1], [text2], [data])`
Then show it. `text1` and `text2` fill in the first and second `%s`, and `data` is handed to `OnAccept`.

```lua
StaticPopup_Show("MYADDON_SELL", "Copper Ore", nil, "Copper Ore")
```

**It doesn't wait for an answer.** Code after it runs right away, so anything that needs a Yes goes in `OnAccept`.

With two `%s` in the text, each one gets its own value, in order. For `"Feed %s to %s?"`:

```lua
StaticPopup_Show("MYADDON_FEED", "a bone", "Rex")   -- Feed a bone to Rex?
```

`StaticPopup_Hide(which)` closes a popup without running `OnCancel`.

**In the project:**

| Popup | Asks when |
|---|---|
| `CRAFTBASKET_DELETE_LIST` | Always, before deleting a saved list |
| `CRAFTBASKET_REPLACE_LIST` | You load a list while your shopping list has items on it |
| `CRAFTBASKET_OVERWRITE_LIST` | You save under a name that's already used |
| `CRAFTBASKET_IMPORT_LISTS` | You import lists with names that are already used |
| `CRAFTBASKET_BUY_ALL` | You click Buy All, before the first item |
| `CRAFTBASKET_BUY_ITEM` | The final price came in and you have enough gold |
| `CRAFTBASKET_SAVED_HELP` | The first time you open Saved Lists, or when you click See Tutorial Again. It only explains how loading works |

---

## 13. Dragging the window

These work together to make a window you can move:

| Function | What it does |
|---|---|
| `frame:SetMovable(true)` | Allows it to be moved |
| `frame:RegisterForDrag("LeftButton")` | Picks the mouse button that drags it |
| `frame:StartMoving()` | Makes it follow the mouse |
| `frame:StopMovingOrSizing()` | Drops it |
| `frame:SetUserPlaced(false)` | Tells the game not to remember where it was dropped |

**In the project:** all on `mainFrame`. It docks to the Auction House again next time you open it.

---

## 14. Items, money and the cursor

### `C_Item.GetItemInfoInstant(item) → itemID, ...`
Takes an ID, name or link and gives back the ID first, then other details. `nil` if the game doesn't recognize it. A **name** only works if you've had the item in your bags or bank since logging in. An ID or link always works.

```lua
local itemID = C_Item.GetItemInfoInstant("Linen Cloth")
```

Store the ID in a `local` before passing it on, so the other details don't go along with it.

**In the project:** `findItemID` tries it first, and then looks through the remembered names.

### `C_Item.GetItemNameByID(itemID) → name or nil`
Gives `nil` if the name hasn't loaded yet.

```lua
local name = C_Item.GetItemNameByID(2589) or "Loading..."
```

**In the project:** the names in `refreshList`.

### `C_CurrencyInfo.GetCoinTextureString(copper) → text`
Turns copper into text with gold, silver and copper icons. 1 gold is 10,000 copper and 1 silver is 100.

```lua
print(C_CurrencyInfo.GetCoinTextureString(12345))   -- 1 gold, 23 silver, 45 copper
```

Do the math in copper, and only use this when you show it.

It can also take a second number, the size of the coins. Normally you leave that out.

**In the project:** each row's cost, the total and the price in the Buy popup.

### `GetMoney() → copper`
How much money your character has, in copper.

```lua
if GetMoney() >= 10000 then
    print("You have at least 1 gold")
end
```

**In the project:** `buyWatcher` checks it before asking if you want to buy.

### `GetCursorInfo() → kind, ...`
What's being **dragged**, not where the mouse is. For an item, it gives `"item"`, then its ID, then its link.

```lua
local kind, itemID = GetCursorInfo()
```

### `ClearCursor()`
Lets go of whatever is being dragged.

**In the project:** both are used when you drop an item on `textEntryBox`.

---

## 15. Hooking into the game

### `hooksecurefunc([table], "FunctionName", yourFunction)`
Runs your function **after** one of the game's own functions, with the same values.

```lua
hooksecurefunc("JumpOrAscendStart", function()
    print("Jumped!")
end)
```

**In the project:** watching `ChatFrameUtil.InsertLink`, so shift-clicking an item puts its link in the text box.

### `AuctionHouseFrame.CommoditiesBuyFrame`

The Auction House's buy page for materials. It's a frame stored inside another frame, so you reach it with a dot, like `CraftBasketDB.list`. Gear uses a different page.

| Function | What it does |
|---|---|
| `buyPage:IsShown() → true/false` | Is the page open? |
| `buyPage:GetItemID() → itemID` | Which item is it showing? |

```lua
local window = AuctionHouseFrame.CommoditiesBuyFrame
if window and window:IsShown() then
    print(window:GetItemID())
end
```

**In the project:** the Add Viewed Item button.

### `AuctionHouseFrame.SearchBar`
The Auction House's own search bar.

| Function | What it does |
|---|---|
| `searchBar:SetSearchText(text)` | Fills in its text |
| `searchBar:StartSearch()` | Does the same as clicking its Search button. It searches for whatever text is in the bar, so fill that in first |

**In the project:** pressing Enter in `textEntryBox`, which also adds the item to your list. The results then reach `browseWatcher`, which remembers their names for the dropdown.

### `C_AuctionHouse.GetBrowseResults() → list of results`
The search results the Auction House has loaded so far. Each result has:

| Field | What it is |
|---|---|
| `result.itemKey.itemID` | Which item it is |
| `result.minPrice` | The lowest price, in copper |
| `result.totalQuantity` | How many are for sale |

**In the project:** `browseWatcher` remembers the name of each one.

### `C_AuctionHouse.ReplicateItems()`
Asks the Auction House for every listing at once. It gives nothing back itself. When the listings arrive, the game sends `REPLICATE_ITEM_LIST_UPDATE`.

The game only allows this once every 15 minutes, and it doesn't tell you when you're too early.

**In the project:** `startScan`. It runs when you open the Auction House without Auctionator, and when you click Scan AH. It checks how long ago your last scan was first, and the button tells you if you still have to wait.

### `C_AuctionHouse.GetNumReplicateItems() → number`
How many listings that scan brought back.

**In the project:** the Scan AH button asks, and `scanWatcher` prints how many arrived.

### `C_AuctionHouse.GetReplicateItemInfo(index) → 18 answers`
Tells you about one listing from the scan. The first listing is number 0, so the last one is `GetNumReplicateItems() - 1`. The addon uses these answers:

| Answer | What it is |
|---|---|
| 1st | The item's name. Sometimes it's empty, because the game hasn't loaded it yet |
| 3rd | How many are in the listing |
| 10th | The buyout for all of them, in copper. 0 means you can only bid |
| 17th | The item ID |

**In the project:** `readGroup` reads each listing once and hands it to `rememberPrice`.

### Buying stackable items
Materials are bought in two steps, and the game only holds one purchase at a time.

| Function | What it does |
|---|---|
| `C_AuctionHouse.StartCommoditiesPurchase(itemID, qty)` | Asks for the final price. It spends nothing, but it only works from a click. Call it before you change the button, such as greying it out, or the game may block it |
| `C_AuctionHouse.ConfirmCommoditiesPurchase(itemID, qty)` | Buys them. **This spends your gold**, and unlike starting, it doesn't need a click |
| `C_AuctionHouse.CancelCommoditiesPurchase()` | Drops the purchase you started |

None of them give anything back. The answers arrive as the `COMMODITY_...` events in section 12.

The final price can be a lot higher than your list says. If it's more than one and a half times that, the popup adds a warning.

**In the project:** Buy Next starts, and Yes in the popup confirms. No buys nothing and stays on the item, so you can change the amount and click Buy Next to try again. Skip calls `skipItem`, which moves on to the next item. Buy All asks once, then buys one item per click. It only shows the popup if an item has no price or costs over 1.5 times what your list says. If no price arrives within 10 seconds, the item is skipped. Once everything left has been skipped, Buy Next starts from the top of the list again. `skipItem` only cancels while the price hasn't come in yet. Cancelling after that can show "Internal auction error", so the offer is left to run out.

### Searching for certain items
Both want **item keys**, which you make from an ID with `C_AuctionHouse.MakeItemKey(itemID)`, and a table that says how to sort.

| Function | What it does |
|---|---|
| `C_AuctionHouse.SearchForItemKeys(keys, sorts)` | Asks for the lowest price of up to 100 items at once. The answer comes as `AUCTION_HOUSE_BROWSE_RESULTS_UPDATED` |
| `C_AuctionHouse.SendSearchQuery(key, sorts, false)` | Asks for the listings of one item. For materials, the answer comes as `COMMODITY_SEARCH_RESULTS_UPDATED`, with the item's ID |
| `C_AuctionHouse.GetNumCommoditySearchResults(itemID)` | How many listings came back |
| `C_AuctionHouse.GetCommoditySearchResultInfo(itemID, index)` | One listing: `quantity`, `unitPrice`, and `numOwnerItems` for the ones that are yours |

On this client, the first answer from `SearchForItemKeys` can be empty, even when the items are for sale. Asking again helps.

**In the project:** Check Prices uses the first one and asks up to 4 times. `findForSale` uses the second one.

### `C_Timer.After(seconds, yourFunction)`
Runs your function once, after that many seconds. With 0, it runs as soon as the game has drawn its next picture. The code below it doesn't wait.

```lua
C_Timer.After(2, function()
    print("Two seconds later")
end)
```

**In the project:** the game can't draw while your code is running, so reading every listing in one go would freeze it. `readGroup` lets it draw after every 1,000 listings.

### `GetServerTime() → seconds`
The time right now, as one number that goes up by 1 every second. The number itself doesn't say much, but the difference between two of them tells you how long something took.

```lua
local started = GetServerTime()

C_Timer.After(30, function()
    print("Seconds since then:", GetServerTime() - started)   -- about 30
end)
```

**In the project:** `CraftBasketDB.scanTime` stores when your last scan came in. The seconds you still have to wait are that time, plus 15 minutes, minus the time now. Below 0 means the wait is over. `showAge` does the time now minus that time, which is how old your prices are.

### `EventUtil.ContinueOnAddOnLoaded("AddonName", yourFunction)`
Runs your function once that addon has loaded, or right away if it already has.

**In the project:** the Auction House window doesn't exist until you first open it, so `AttachToAH` waits for `"Blizzard_AuctionHouseUI"`.

### `UISpecialFrames`
A list of window **names** that close when you press Escape. The window needs a global name.

```lua
table.insert(UISpecialFrames, "MyWindowName")
```

**In the project:** `"CraftBasketFrame"`.

### Prices from Auctionator
Auctionator is another addon that saves Auction House prices, and it lets other addons read them. Its functions live in `Auctionator.API.v1`, and the first thing they want is your own addon's name.

| Function | What it does |
|---|---|
| `GetAuctionPriceByItemID("YourAddon", itemID)` | Gives back the price for one in copper, or `nil` |
| `RegisterForDBUpdate("YourAddon", yourFunction)` | Runs your function when Auctionator has new prices |

Not everyone has it, so check that `Auctionator` exists first. `## OptionalDeps: Auctionator` in the `.toc` file makes it load before this addon, but doesn't require it.

**In the project:** `getPrice` uses the price, and the list refreshes itself when new ones arrive.

---

## 16. Saved data and slash commands

### Saved data
`## SavedVariables: CraftBasketDB` in the `.toc` file tells the game to keep `CraftBasketDB` between sessions. It's written to disk when you log out or `/reload`.

Always check before making a default, or you'd erase what was saved:

```lua
if not MyDB then
    MyDB = {}
end
```

**What's in `CraftBasketDB`:**

| Part | Holds |
|---|---|
| `CraftBasketDB.list` | The current list. Each item has `itemID` and `qty` |
| `CraftBasketDB.savedLists` | Saved lists, stored by name |
| `CraftBasketDB.autoList` | The name of the list that loads when you open the Auction House, or `nil` if there isn't one |
| `CraftBasketDB.names` | Names of items the addon has seen, stored by item ID. The dropdown searches these |
| `CraftBasketDB.prices` | The lowest price for one of each item, in copper, stored by item ID |
| `CraftBasketDB.scanTime` | When your last scan came in, in seconds. 0 if you haven't scanned yet |
| `CraftBasketDB.checkTime` | When Check Prices last found prices, in seconds |
| `CraftBasketDB.seenSavedHelp` | `true` once you've seen the Saved Lists explanation, so it doesn't show again |

### Slash commands
A numbered global for what you type, and a function with the matching name.

```lua
SLASH_HELLO1 = "/hello"
SlashCmdList["HELLO"] = function(text)
    print("You typed:", text)
end
```

**In the project:** `/cbasket`.

### Handy chat commands for testing

| Command | What it does |
|---|---|
| `/reload` | Loads your latest code |
| `/dump CraftBasketDB.list` | Shows what's in a table |
| `/run print("hi")` | Runs a line of Lua. It can't see `local` variables |
| `/console scriptErrors 1` | Shows a window whenever your code has an error. `0` turns it off again |

---

## 17. Coming up in later steps

Not in the addon yet.

| Function | For | Step |
|---|---|---|
| `C_AuctionHouse.PlaceBid(auctionID, amount)` | Buying a single item, such as gear | 8b, buying gear |
| `C_TradeSkillUI.GetAllRecipeIDs()` | Listing the open profession's recipes | Professions tab |
| `C_TradeSkillUI.GetRecipeSchematic(recipeID, false)` | What a recipe makes and needs | Professions tab |

---

## 18. Common mistakes

| Mistake | What happens | Instead |
|---|---|---|
| `text.gmatch(...)` | `text` isn't passed in, so it errors | Use a colon: `text:gmatch(...)` |
| `SetScript("OnClick", doThing())` | Runs it now, not on the click | Leave off the `()` |
| `row.qty - 1` | `row.qty` is a box, not a number | `row.qty:GetNumber() - 1` |
| `saved = CraftBasketDB.list` | Both names are the same list | Copy it with `copyList` |
| `{item.itemID, item.qty}` | Stored as 1 and 2, with no names | Name them: `{itemID = ..., qty = ...}` |
| `savedLists.name` | Looks for a key called "name" | `savedLists[name]` |
| `itemID = price` to store an item's price | Changes `itemID` itself, and nothing is stored | Put it in a table: `prices[itemID] = price` |
| `if old > new or old == nil` | Compares `nil` with a number before checking for it, so it errors | Check for `nil` first |
| `SetScript` on the game's own frames | Wipes out what they already did | Use `HookScript` |
| Adding to a list while looping through it | The loop may never end, and the game freezes | Add to a different table |
| `GetCursorInfo()` to check for hovering | It only knows about dragging | `frame:IsMouseOver()` |
| `name:ToLower()` | That's not Lua's name for it, so it errors | `name:lower()` |
| `list = {getList()}` | A list inside a list | `list = getList()` |
| Giving back text where a list is expected | `ipairs` errors, because it needs a list | `return {}` |
| `math.max` to stop a number going too high | It keeps the bigger one, so there's no limit | `math.min` |
| `SetFrameStrata(true)` to show a frame | That picks its layer, not whether it shows | `SetShown(true)` |
| `GetCursorInfo()` to get the item on a page | It only knows what the cursor is holding | Ask the page: `buyPage:GetItemID()` |
| `StaticPopupDialogs = {...}` | Replaces every popup in the game | Add one entry: `StaticPopupDialogs["NAME"] = {...}` |
| Doing the action after `StaticPopup_Show` | It happens before you answer | Put it in `OnAccept` |
| An `if` around `SetScript` | It's checked once, not on each click | Put the `if` inside the function |
| `"mouseenter"` | That's JavaScript's name, so it errors | `"OnEnter"` |
| `C_AuctionHouse:GetBrowseResults()` | The colon passes `C_AuctionHouse` along as an extra first value | Use a dot. A colon is for frames and text |
| `SendBrowseQuery` to get every price | It's a search, so its results come a page at a time | `C_AuctionHouse.ReplicateItems()` |
| `UnregisterEvent("OnEvent")` | That's the script's name, so it keeps listening | Use the event's name: `UnregisterEvent("PLAYER_MONEY")` |
| `pairs` to go through a scan's listings | They aren't in a table, so there's nothing to go through | Count from `0` to `total - 1` |
| `for number = ...` with `index` inside the loop | `index` doesn't exist, so it's `nil` | Use the same name in both places |
| `last == total` to spot the last listing | They're numbered from 0, so the last one is `total - 1` and this is never true | `last == total - 1` |
| `readGroup(first, total)` for the next group | `first` hasn't changed, so it reads the same group forever | `readGroup(last + 1, total)` |
| `CraftBasketDB.scanTime[index] = ...` | `[ ]` only works on a table, and this is a number, so it errors | `CraftBasketDB.scanTime = ...` |
| Working out a wait without the time now | The answer never changes, so you'd wait forever | End with `- GetServerTime()` |
| `GetCoinTextureString(listTotal())` | Both answers go in, and the second one sets the size of the coins | Catch them first, then pass one by its name |
| `CraftBasketDB.list.cost` | The list only holds items, so there's nothing called `cost` and it's `nil` | Use the total that `listTotal()` gives back |
| `"5g" .. "Missing: 1"` | `5gMissing: 1`, because `..` adds no space | Put the space inside the quotes: `" Missing: 1"` |
| `local a, b = event()` | `event` is only the event's name as text, so it errors | Name the values after `event` in the function's `()` |
| `GetMoney > price` | Compares the function itself with a number, so it errors | Run it: `GetMoney() > price` |
| `StaticPopup_Show("", "Feed Rex?")` | There's no popup with that name, so nothing opens | Pass the popup's name first, then only what goes in each `%s` |
| `OnDecline` in a popup | The game doesn't know that name, so No does nothing and there's no error | `OnCancel` |
