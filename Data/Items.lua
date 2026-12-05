--===========================================================================
-- EzWoW - Utility Bar
-- Data/Items.lua : items known by their ID (Classic content and the WoW
-- Forever additions only; nothing from later expansions)
--===========================================================================
-- An ID decides the category before anything else: it does not depend on the
-- client's language or on the item's data being loaded.
local _, ns = ...
ns.Data = ns.Data or {}
local D = ns.Data

local function set(list, value)
    local t = {}
    for _, id in ipairs(list) do t[id] = value == nil and true or value end
    return t
end

-- category by item ID
D.ITEM_CATEGORY = {}
local function put(list, cat)
    for _, id in ipairs(list) do D.ITEM_CATEGORY[id] = cat end
end

put({ 6948 }, "travel")    -- Hearthstone

-- Forever camping items (279938-279990)
D.CAMPING_ITEMS = set({
    279938, 279940, 279941, 279943, 279944, 279945, 279947, 279948, 279949, 279950,
    279951, 279952, 279955, 279956, 279957, 279959, 279960, 279961, 279962, 279964,
    279965, 279966, 279967, 279968, 279969, 279970, 279972, 279973, 279974, 279976,
    279978, 279979, 279981, 279982, 279985, 279987, 279988, 279989, 279990,
})
for id in pairs(D.CAMPING_ITEMS) do D.ITEM_CATEGORY[id] = "camping" end

-- weapon enhancements (put on a weapon or a fishing pole)
D.WEAPON_BUFF_ITEMS = set({
    -- rogue poisons: Instant I-VI, Deadly I-V, Crippling I-II, Mind-numbing I-III, Wound I-IV
    6947, 6949, 6950, 8926, 8927, 8928,
    2892, 2893, 8984, 8985, 20844,
    3775, 3776,
    5237, 6951, 9186,
    10918, 10920, 10921, 10922,
    -- sharpening stones and weightstones
    2862, 2863, 2871, 7964, 12404, 18262, 23122,
    3239, 3240, 3241, 7965, 12643,
    -- oils
    3824, 3829, 20744, 20745, 20746, 20747, 20748, 20749, 20750, 23123,
    -- fishing lures
    6529, 6530, 6532, 6533, 6811, 7307,
    -- warlock Firestone (Lesser, -, Greater, Major) and Spellstone (-, Greater, Major): weapon enchants on Forever
    1254, 13699, 13700, 13701,
    5522, 13602, 13603,
})
for id in pairs(D.WEAPON_BUFF_ITEMS) do D.ITEM_CATEGORY[id] = "weaponbuff" end

-- potions and stones that a name would not always tell
put({
    -- Healthstones (Minor, Lesser, -, Greater, Major; the talent variants after each)
    5512, 19004, 19005, 5511, 19006, 19007, 5509, 19008, 19009, 5510, 19010, 19011, 9421, 19012, 19013,
    -- Soulstones (Minor, Lesser, -, Greater, Major)
    5232, 16892, 16893, 16895, 16896,
    -- mage mana gems: Agate, Jade, Citrine, Ruby
    5514, 5513, 8007, 8008,
    -- Thistle Tea, Demonic Rune, Dark Rune, Whipper Root Tuber, Night Dragon's Breath
    7676, 12662, 20520, 11951, 11952,
}, "potion")

-- class reagents and tools: ID -> "low stock" threshold (false: a tool, never low)
D.CLASS_REAGENTS = {
    DRUID   = { [17034] = 2, [17035] = 2, [17036] = 2, [17037] = 2, [17038] = 2, [22147] = 2,
                [17021] = 5, [17026] = 5, [22148] = 5 },
    HUNTER  = {},
    MAGE    = { [17020] = 5, [17031] = 5, [17032] = 5, [17056] = 5 },
    PALADIN = { [21177] = 20, [17033] = 2 },
    PRIEST  = { [17028] = 5, [17029] = 5, [17056] = 5 },
    ROGUE   = { [5140] = 5, [5530] = 5 },
    -- Ankh, Shiny Fish Scales, Fish Oil; the four totems (tools)
    SHAMAN  = { [17030] = 2, [17057] = 5, [17058] = 5, [5175] = false, [5176] = false, [5177] = false, [5178] = false },
    WARLOCK = { [6265] = 3, [5565] = 1, [16583] = 1 },
    WARRIOR = {},
}

-- classes whose ammo counts as a reagent (bows, guns, thrown)
D.AMMO_CLASSES = { HUNTER = true, WARRIOR = true, ROGUE = true }
D.AMMO_LOW = 200

-- vendor reagents that the Forever talent Reagent Economy makes free: no "low stock" red then
D.REAGENT_ECONOMY_SPELL = 1225503
D.VENDOR_REAGENTS = set({ 17020, 17021, 17026, 17028, 17029, 21177 })

-- an item's use spell -> category (Forever food items share one use spell)
D.USE_SPELL_CATEGORY = { [1248377] = "food" }

-- GetItemInfoInstant classID / subClassID facts (language free)
D.CLASS_CONSUMABLE, D.CLASS_PROJECTILE, D.CLASS_TRADEGOODS = 0, 6, 7
D.CLASS_RECIPE, D.CLASS_QUEST, D.CLASS_MISC = 9, 12, 15
D.CONSUMABLE_SUBCLASS = { [1] = "potion", [2] = "elixir", [3] = "elixir", [4] = "elixir", [5] = "food",
    [6] = "weaponbuff", [7] = "bandage" }
D.TRADEGOODS_EXPLOSIVES, D.TRADEGOODS_DEVICES = 2, 3
D.MISC_MOUNT = 5
D.BIND_QUEST = 4

-- categories whose items warn when few are left
D.LOW_STOCK_CATEGORIES = { potion = 5, elixir = 5, weaponbuff = 5, food = 5, bandage = 5 }
