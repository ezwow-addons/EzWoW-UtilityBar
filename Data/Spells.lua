--===========================================================================
-- EzWoW - Utility Bar
-- Data/Spells.lua : class and profession spells known by their ID, every
-- Classic rank, for the nine classes (Forever additions noted; removed
-- spells left out). A spell's other ranks that Forever gave new IDs are found
-- by the client's own name for the family (Modules/Catalog.lua).
--===========================================================================
local _, ns = ...
ns.Data = ns.Data or {}
local D = ns.Data

D.CLASSES = { "DRUID", "HUNTER", "MAGE", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR" }

-- class -> category -> { spell IDs } (every rank)
D.CLASS_SPELLS = {
    DRUID = {
        forms = {
            5487, 9634, 768, 783, 1066, 24858,          -- Bear, Dire Bear, Cat, Travel, Aquatic, Moonkin Form
        },
        classskill = {
            1126, 5232, 6756, 5234, 8907, 9884, 9885,   -- Mark of the Wild 1-7
            21849, 21850,                               -- Gift of the Wild 1-2
            467, 782, 1075, 8914, 9756, 9910,           -- Thorns 1-6
            20484, 20739, 20742, 20747, 20748,          -- Rebirth 1-5
            2782, 2893, 8946,                           -- Remove Curse, Abolish Poison, Cure Poison
            5215, 6783, 9913,                           -- Prowl 1-3
            5225,                                       -- Track Humanoids
            437138, 1237948, 1237949, 1237950, 1237951, -- Revive (Forever, out of combat)
        },
        travel = {
            18960,                                      -- Teleport: Moonglade
            1850, 9821, 9823,                           -- Dash 1-3
        },
    },
    HUNTER = {
        forms = {
            13163,                                      -- Aspect of the Monkey
            13165, 14318, 14319, 14320, 14321, 14322, 25296, -- Aspect of the Hawk 1-7
            5118, 13159,                                -- Aspect of the Cheetah, of the Pack
            13161, 1299445, 1299446, 1299447,           -- Aspect of the Beast (+ Forever ranks)
            20043, 20190,                               -- Aspect of the Wild 1-2
        },
        classskill = {
            883, 2641, 6991, 982,                       -- Call Pet, Dismiss Pet, Feed Pet, Revive Pet
            136, 3111, 3661, 3662, 13542, 13543, 13544, -- Mend Pet 1-7
            6197, 1002,                                 -- Eagle Eye, Eyes of the Beast
            1515, 1462, 5149,                           -- Tame Beast, Beast Lore, Beast Training
            1494, 19883, 19884, 19885, 19880, 19878, 19882, 19879, -- Track Beasts .. Dragonkin
        },
        travel = {
            781, 14272, 14273,                          -- Disengage 1-3
        },
    },
    MAGE = {
        classskill = {
            587, 597, 990, 6129, 10144, 10145, 28612,   -- Conjure Food 1-7
            5504, 5505, 5506, 6127, 10138, 10139, 10140, -- Conjure Water 1-7
            759, 3552, 10053, 10054,                    -- Conjure Mana Agate, Jade, Citrine, Ruby
            1459, 1460, 1461, 10156, 10157, 23028,      -- Arcane Intellect 1-5, Arcane Brilliance
            1008, 8455, 10169, 10170,                   -- Amplify Magic 1-4
            604, 8450, 8451, 10173, 10174,              -- Dampen Magic 1-5
            475,                                        -- Remove Lesser Curse
            168, 7300, 7301,                            -- Frost Armor 1-3
            7302, 7320, 10219, 10220,                   -- Ice Armor 1-4
            6117, 22782, 22783,                         -- Mage Armor 1-3
            12051,                                      -- Evocation
        },
        travel = {
            3561, 3562, 3563, 3565, 3566, 3567,         -- Teleport: SW, IF, UC, Darn, TB, Org
            10059, 11416, 11417, 11418, 11419, 11420,   -- Portal: SW, IF, Org, UC, Darn, TB
            1953, 130,                                  -- Blink, Slow Fall
        },
    },
    PALADIN = {
        forms = {
            465, 10290, 643, 10291, 1032, 10292, 10293, -- Devotion Aura 1-7
            7294, 10298, 10299, 10300, 10301,           -- Retribution Aura 1-5
            19746,                                      -- Concentration Aura
            19876, 19895, 19896,                        -- Shadow Resistance Aura 1-3
            19888, 19897, 19898,                        -- Frost Resistance Aura 1-3
            19891, 19899, 19900,                        -- Fire Resistance Aura 1-3
        },
        classskill = {
            7328, 10322, 10324, 20772, 20773,           -- Redemption 1-5
            19752,                                      -- Divine Intervention
            19740, 19834, 19835, 19836, 19837, 19838, 25291, -- Blessing of Might 1-7
            19742, 19850, 19852, 19853, 19854, 25290,   -- Blessing of Wisdom 1-6
            20217,                                      -- Blessing of Kings
            1022, 5599, 10278,                          -- Blessing of Protection 1-3
            1044,                                       -- Blessing of Freedom
            6940, 20729,                                -- Blessing of Sacrifice 1-2
            25782, 25916, 25894, 25918, 25898,          -- Greater Blessing of Might, Wisdom, Kings
            4987, 1152,                                 -- Cleanse, Purify
            5502, 25780,                                -- Sense Undead, Righteous Fury
        },
        travel = {
            13819, 23214,                               -- Summon Warhorse, Summon Charger
        },
    },
    PRIEST = {
        forms = {
            15473,                                      -- Shadowform
        },
        classskill = {
            2006, 2010, 10880, 10881, 20770,            -- Resurrection 1-5
            2096, 10909,                                -- Mind Vision 1-2
            1243, 1244, 1245, 2791, 10937, 10938,       -- Power Word: Fortitude 1-6
            21562, 21564,                               -- Prayer of Fortitude 1-2
            14752, 14818, 14819, 27841, 27681,          -- Divine Spirit 1-4, Prayer of Spirit
            976, 10957, 10958, 27683,                   -- Shadow Protection 1-3, Prayer of Shadow Protection
            527, 988, 528, 552,                         -- Dispel Magic 1-2, Cure Disease, Abolish Disease
            453, 8192, 10953,                           -- Mind Soothe 1-3
            586, 9578, 9579, 9592, 10941, 10942,        -- Fade 1-6
        },
        travel = {
            1706,                                       -- Levitate
        },
    },
    ROGUE = {
        forms = {
            1784, 1785, 1786, 1787,                     -- Stealth 1-4
        },
        classskill = {
            921, 1804, 1725, 2836,                      -- Pick Pocket, Pick Lock, Distract, Detect Traps
            2842,                                       -- Poisons
            1856, 1857, 2094,                           -- Vanish 1-2, Blind (they take a powder)
        },
        travel = {
            2983, 8696, 11305,                          -- Sprint 1-3
        },
    },
    SHAMAN = {
        forms = {
            2645,                                       -- Ghost Wolf
        },
        classskill = {
            2008, 20609, 20610, 20776, 20777,           -- Ancestral Spirit 1-5
            20608,                                      -- Reincarnation (when the client lists it as a spell to cast)
            6196, 526, 2870, 370, 8012,                 -- Far Sight, Cure Poison, Cure Disease, Purge 1-2
            -- earth totems: Stoneskin 1-6, Earthbind, Stoneclaw 1-6, Strength of Earth 1-5, Tremor
            8071, 8154, 8155, 10406, 10407, 10408, 2484, 5730, 6390, 6391, 6392, 10427, 10428,
            8075, 8160, 8161, 10442, 25361, 8143,
            -- fire totems: Searing 1-6, Fire Nova 1-5, Magma 1-4, Frost Resistance 1-3, Flametongue 1-4
            3599, 6363, 6364, 6365, 10437, 10438, 1535, 8498, 8499, 11314, 11315,
            8190, 10585, 10586, 10587, 8181, 10478, 10479, 8227, 8249, 10526, 16387,
            -- water totems: Healing Stream 1-5, Mana Spring 1-4, Poison and Disease Cleansing,
            -- Fire Resistance 1-3, Mana Tide 1-3
            5394, 6375, 6377, 10462, 10463, 5675, 10495, 10496, 10497, 8166, 8170,
            8184, 10537, 10538, 16190, 17354, 17359,
            -- air totems: Grounding, Nature Resistance 1-3, Windfury 1-3, Grace of Air 1-3, Windwall 1-3,
            -- Sentry, Tranquil Air
            8177, 10595, 10600, 10601, 8512, 10613, 10614, 8835, 10627, 25359,
            15107, 15111, 15112, 6495, 25908,
        },
        weaponbuff = {
            8017, 8018, 8019, 10399, 16314, 16315, 16316, -- Rockbiter Weapon 1-7
            8024, 8027, 8030, 16339, 16341, 16342,      -- Flametongue Weapon 1-6
            8033, 8038, 10456, 16355, 16356,            -- Frostbrand Weapon 1-5
            8232, 8235, 10486, 16362,                   -- Windfury Weapon 1-4
        },
        travel = {
            556, 546, 131,                              -- Astral Recall, Water Walking, Water Breathing
        },
    },
    WARLOCK = {
        classskill = {
            688, 697, 712, 691, 1122, 18540,            -- Summon Imp, Voidwalker, Succubus, Felhunter; Inferno, Ritual of Doom
            126, 5500, 1098, 11725, 11726,              -- Eye of Kilrogg, Sense Demons, Enslave Demon 1-3
            6201, 6202, 5699, 11729, 11730,             -- Create Healthstone (Minor .. Major)
            693, 20752, 20755, 20756, 20757,            -- Create Soulstone (Minor .. Major)
            6366, 17951, 17952, 17953,                  -- Create Firestone (Lesser .. Major)
            2362, 17727, 17728,                         -- Create Spellstone (- .. Major)
            132, 2970, 11743,                           -- Detect Lesser / - / Greater Invisibility
        },
        travel = {
            5784, 23161,                                -- Summon Felsteed, Summon Dreadsteed
            698, 5697,                                  -- Ritual of Summoning, Unending Breath
        },
    },
    WARRIOR = {
        forms = {
            2457, 71, 2458,                             -- Battle, Defensive, Berserker Stance
        },
    },
}

-- every class: professions, their tools and racials
D.COMMON_SPELLS = {
    profession = {
        2259, 3101, 3464, 11611,                        -- Alchemy
        2018, 3100, 3538, 9785,                         -- Blacksmithing
        7411, 7412, 7413, 13920,                        -- Enchanting
        4036, 4037, 4038, 12656,                        -- Engineering
        2108, 3104, 3811, 10662,                        -- Leatherworking
        3908, 3909, 3910, 12180,                        -- Tailoring
        3273, 3274, 7924, 10846,                        -- First Aid
        2550, 3102, 3413, 18260,                        -- Cooking
        7620, 7731, 7732, 18248,                        -- Fishing
        2656, 13262,                                    -- Smelting, Disenchant
        2580, 2383, 2481,                               -- Find Minerals, Find Herbs, Find Treasure (dwarf)
    },
    camping = {
        818,                                            -- Basic Campfire
    },
}

-- removed from the game (Forever build 70790): never on the bar, never in these tables
D.REMOVED_SPELLS = {
    1038, 25895,                                        -- Blessing of Salvation, Greater
    19977, 19978, 19979, 25890,                         -- Blessing of Light 1-3, Greater
    20911, 20912, 20913, 20914, 25899,                  -- Blessing of Sanctuary 1-4, Greater
}

-- forms that are a buff, not a stance on the stance bar: their gold edges come from
-- the player's own aura (out of combat) and from the player's own cast
D.AURA_FORM_CLASSES = { HUNTER = true, PALADIN = true }

-- spell ID -> category (all classes; the spellbook holds only the player's own)
D.SPELL_CATEGORY = {}
for _, cats in pairs(D.CLASS_SPELLS) do
    for cat, list in pairs(cats) do
        for _, id in ipairs(list) do D.SPELL_CATEGORY[id] = cat end
    end
end
for cat, list in pairs(D.COMMON_SPELLS) do
    for _, id in ipairs(list) do D.SPELL_CATEGORY[id] = cat end
end
for _, id in ipairs(D.REMOVED_SPELLS) do D.SPELL_CATEGORY[id] = nil end
