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
| `rememberName(itemID)` | Stores an item's name in `AHCCDB.names` under its ID, if the game has loaded the name | nothing |
| `findMatches(typed)` | Collects the remembered names that match the typed text | A list of `{itemID, name}`, empty if nothing is typed |
| `createMatchRow(index)` | Builds one clickable dropdown row, once. Clicking it adds the item and clears the search box | The row |
| `showMatches()` | Shows up to 5 matches for the search box in the dropdown, or hides it if there are none | nothing |
| `addItem(itemID, [qty])` | Adds an item, or raises its quantity if it's already there. `qty` is 1 if left out | nothing |
| `removeItem(itemID)` | Takes an item off the list | nothing |
| `setQty(itemID, qty)` | Sets an item's quantity, never below 1 | nothing |
| `copyList(list)` | Makes a separate copy of a list | The new list |
| `saveList(name)` | Stores a copy of the current list under a name | nothing |
| `loadList(name)` | Loads a saved list into the current one: swaps it in Replace mode, or adds the items to it in Add mode | nothing |
| `deleteList(name)` | Removes a saved list | nothing |
| `createRow(index)` | Builds one empty row, once | The row |
| `refreshList()` | Fills the rows in from the saved list and hides extra rows | nothing |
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

**What's stored on each row:** `row.name`, `row.qty`, `row.down`, `row.up`, `row.remove` and `row.itemID`.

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

### Counting loop
`for i = first, last, [step] do`. Includes `last`. Doesn't run at all if `first` is already past `last`.

```lua
for i = 1, 3 do
    print(i)      -- 1, 2, 3
end
```

**In the project:** hiding leftover rows in `refreshList`.

### `tonumber(value) → number or nil`
Turns text into a number. Gives `nil` if it isn't one.

```lua
tonumber("42")      -- 42
tonumber("hello")   -- nil
```

**In the project:** letting Add Item accept an item ID, and turning the CSV price into a number.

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

**In the project:** using 5 dropdown rows at most.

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

### `table.sort(table)`
Puts a numbered list in order. Changes the table you give it and returns nothing.

```lua
table.sort(colors)
```

**In the project:** `getSavedNames`.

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

**In the project:** `rows[index]`, and `AHCCDB.savedLists`.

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

**In the project:** the CSV import uses `gmatch` to get each line, then `match` to get the price and name from it.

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
| `frame:SetWidth(width)` | Sets the width | `pasteBox` |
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
| `frame:IsShown() → true/false` | Is it set to show? | The CSV button, `saveAndNext`, `/ahcc` |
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
| `"OnTextChanged"` | The text in a box changes, by typing or by `SetText` | `textEntryBox` |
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

`frame:UnregisterEvent("EVENT_NAME")` stops listening.

**In the project:** `browseWatcher` listens for these two:

| Event | When it happens |
|---|---|
| `AUCTION_HOUSE_BROWSE_RESULTS_UPDATED` | A new search came back |
| `AUCTION_HOUSE_BROWSE_RESULTS_ADDED` | More results loaded as you scrolled |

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

### `StaticPopup_Show(which, [text1], [text2], [data])`
Then show it. `text1` and `text2` fill in the first and second `%s`, and `data` is handed to `OnAccept`.

```lua
StaticPopup_Show("MYADDON_SELL", "Copper Ore", nil, "Copper Ore")
```

**It doesn't wait for an answer.** Code after it runs right away, so anything that needs a Yes goes in `OnAccept`.

**In the project:**

| Popup | Asks when |
|---|---|
| `AHCC_DELETE_LIST` | Always, before deleting a saved list |
| `AHCC_REPLACE_LIST` | You load a list in Replace mode |
| `AHCC_OVERWRITE_LIST` | You save under a name that's already used |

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
Takes an ID, name or link and gives back the ID first, then other details. `nil` if the game doesn't recognize it. A **name** may only work if the game has already loaded that item.

```lua
local itemID = C_Item.GetItemInfoInstant("Linen Cloth")
```

Store the ID in a `local` before passing it on, so the other details don't go along with it.

**In the project:** Add Item and the CSV import.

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

**In the project:** the CSV import's price message. Later, each row's cost and the total.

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

The Auction House's buy page for materials. It's a frame stored inside another frame, so you reach it with a dot, like `AHCCDB.list`. Gear uses a different page.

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

**In the project:** pressing Enter in `textEntryBox`. The results then reach `browseWatcher`, which remembers their names for the dropdown.

### `C_AuctionHouse.GetBrowseResults() → list of results`
The search results the Auction House has loaded so far. Each result has:

| Field | What it is |
|---|---|
| `result.itemKey.itemID` | Which item it is |
| `result.minPrice` | The lowest price, in copper |
| `result.totalQuantity` | How many are for sale |

**In the project:** `browseWatcher` remembers the name of each one.

### `EventUtil.ContinueOnAddOnLoaded("AddonName", yourFunction)`
Runs your function once that addon has loaded, or right away if it already has.

**In the project:** the Auction House window doesn't exist until you first open it, so `AttachToAH` waits for `"Blizzard_AuctionHouseUI"`.

### `UISpecialFrames`
A list of window **names** that close when you press Escape. The window needs a global name.

```lua
table.insert(UISpecialFrames, "MyWindowName")
```

**In the project:** `"AHCCMainFrame"`.

---

## 16. Saved data and slash commands

### Saved data
`## SavedVariables: AHCCDB` in the `.toc` file tells the game to keep `AHCCDB` between sessions. It's written to disk when you log out or `/reload`.

Always check before making a default, or you'd erase what was saved:

```lua
if not MyDB then
    MyDB = {}
end
```

**What's in `AHCCDB`:**

| Part | Holds |
|---|---|
| `AHCCDB.list` | The current list. Each item has `itemID` and `qty` |
| `AHCCDB.savedLists` | Saved lists, stored by name |
| `AHCCDB.names` | Meant for item names. Not used yet |

### Slash commands
A numbered global for what you type, and a function with the matching name.

```lua
SLASH_HELLO1 = "/hello"
SlashCmdList["HELLO"] = function(text)
    print("You typed:", text)
end
```

**In the project:** `/ahcc`.

### Handy chat commands for testing

| Command | What it does |
|---|---|
| `/reload` | Loads your latest code |
| `/dump AHCCDB.list` | Shows what's in a table |
| `/run print("hi")` | Runs a line of Lua. It can't see `local` variables |

---

## 17. Coming up in later steps

Not in the addon yet.

| Function | For | Step |
|---|---|---|
| `C_AuctionHouse.ReplicateItems()` | Asking for the whole Auction House | 6, prices |
| `C_AuctionHouse.GetReplicateItemInfo(index)` | Reading one listing from that scan | 6, prices |
| `C_AuctionHouse.StartCommoditiesPurchase(itemID, qty)` | Asking for the final price of stackable items | 8, buying |
| `C_AuctionHouse.ConfirmCommoditiesPurchase(itemID, qty)` | Buying them | 8, buying |
| `C_AuctionHouse.CancelCommoditiesPurchase()` | Backing out | 8, buying |
| `C_AuctionHouse.PlaceBid(auctionID, amount)` | Buying a single item, such as gear | 8, buying |
| `C_TradeSkillUI.GetAllRecipeIDs()` | Listing the open profession's recipes | Professions tab |
| `C_TradeSkillUI.GetRecipeSchematic(recipeID, false)` | What a recipe makes and needs | Professions tab |

---

## 18. Common mistakes

| Mistake | What happens | Instead |
|---|---|---|
| `text.gmatch(...)` | `text` isn't passed in, so it errors | Use a colon: `text:gmatch(...)` |
| `SetScript("OnClick", doThing())` | Runs it now, not on the click | Leave off the `()` |
| `row.qty - 1` | `row.qty` is a box, not a number | `row.qty:GetNumber() - 1` |
| `saved = AHCCDB.list` | Both names are the same list | Copy it with `copyList` |
| `{item.itemID, item.qty}` | Stored as 1 and 2, with no names | Name them: `{itemID = ..., qty = ...}` |
| `savedLists.name` | Looks for a key called "name" | `savedLists[name]` |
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
