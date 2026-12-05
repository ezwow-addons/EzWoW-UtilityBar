--===========================================================================
-- EzWoW - Utility Bar
-- Data/NameRules.lua : the last resort when no ID or item class decides
-- (names in the client's language; the word lists of the earlier versions, so
-- nothing that had a button loses it), the effect of food and potions, and
-- the "best only" choice
--===========================================================================
local _, ns = ...
ns.Data = ns.Data or {}
local D = ns.Data
local NR = {}
ns.NameRules = NR
local lowerText = ns.LowerText
local ipairs, math = ipairs, math

-----------------------------------------------------------------------------
-- Spells
-----------------------------------------------------------------------------
D.FORM_PATTERNS = {
    DRUID   = { "곰 변신", "광포한 곰 변신", "표범 변신", "날쌘 동물 변신", "여행 변신", "수중 동물 변신", "수중 생물 변신",
                "바다표범 변신", "치타 변신", "달빛야수 변신", "나무정령 변신", "bear form", "dire bear form", "cat form",
                "travel form", "aquatic form", "moonkin form", "tree of life", "flight form" },
    WARRIOR = { "전투 태세", "방어 태세", "광폭 태세", "battle stance", "defensive stance", "berserker stance" },
    ROGUE   = { "은신", "stealth" },
    HUNTER  = { "치타의 상", "매의 상", "원숭이의 상", "야수의 상", "독사의 상", "치타 무리의 상", "야생의 상", "용매의 상",
                "aspect of" },
    PALADIN = { "기원의 오라", "응보의 오라", "집중의 오라", "성전사의 오라", "저항의 오라", "암흑 저항의 오라", "냉기 저항의 오라",
                "화염 저항의 오라", "신성의 오라", "헌신의 오라", "devotion aura", "retribution aura", "concentration aura",
                "crusader aura", "resistance aura", "shadow resistance aura", "frost resistance aura",
                "fire resistance aura", "sanctity aura" },
    SHAMAN  = { "늑대 정령", "ghost wolf" },
    PRIEST  = { "어둠의 형상", "shadowform" },
    WARLOCK = { "악마의 형상", "metamorphosis" },
}

D.CAMPING_SPELLS = { "basic campfire", "작은 모닥불", "기본 모닥불", "수습 모닥불", "숙련 모닥불", "journeyman campfire",
    "expert campfire" }

D.PROFESSION_KEYWORDS = {
    "disenchant", "enchanting", "engineering", "leatherworking", "alchemy", "blacksmithing",
    "tailoring", "skinning", "smelting", "fishing", "cooking", "first aid", "mining",
    "jewelcrafting", "prospecting", "inscription", "milling", "survival",
    "find herbs", "find minerals", "find treasure",
    "마력 추출", "마법부여", "기계공학", "가죽세공", "연금술", "대장기술", "재봉술",
    "무두질", "제련", "낚시", "요리", "응급치료", "채광", "보석세공", "보석 추출",
    "주문각인", "제분", "생존기술", "광물 찾기", "약초 찾기", "보물 찾기",
}

D.TRAVEL_SPELLS = {
    "군마 소환", "천리마 소환", "지옥마 소환", "공포마 소환", "해골마 소환",
    "영혼의 귀환", "달숲으로 순간이동", "달숲 순간이동", "귀환", "천상의 귀환",
    "순간이동:", "순간이동 ", "차원문:", "차원문 ", "포탈 열기", "포탈열기",
    "소환 의식", "전력 질주", "질주", "점멸", "저속 낙하", "공중 부양",
    "수면 걷기", "수중 호흡", "영원의 숨결", "철수",
    "summon warhorse", "summon charger", "summon felsteed", "summon dreadsteed",
    "astral recall", "teleport: moonglade", "teleport:", "portal:", "teleport ", "portal ",
    "ritual of summoning", "sprint", "dash", "blink", "slow fall", "levitate",
    "water walking", "water breathing", "unending breath", "disengage",
    "召唤战马", "召喚戰馬", "召唤地狱战马", "召喚地獄戰馬", "召唤恐惧战马", "召喚恐懼戰馬",
    "星界传送", "星界傳送", "传送", "傳送", "传送门", "傳送門", "召唤仪式", "召喚儀式",
    "疾跑", "闪现术", "閃現術", "缓落术", "緩落術", "漂浮术", "漂浮術", "水上行走", "水下呼吸",
    "призыв коня", "призыв скакуна", "астральное возвращение", "телепортация", "портал:",
    "ритуал призыва", "спринт", "порыв", "скачок", "замедленное падение", "левитация",
    "хождение по воде", "подводное дыхание",
}

local UTILITY_PREFIXES = {
    "부활", "환생", "되살리기", "야수 되살리기", "구원", "선조의 영혼", "부활의 기원", "천상의 중재",
    "resurrection", "resurrect", "redemption", "rebirth", "revive pet", "ancestral spirit", "reincarnation",
    "resurrection prayer", "divine intervention",
    "은신", "숨기", "천리안", "독수리의 눈", "정신의 시야", "야수의 눈", "킬로그의 눈", "주의 분산", "소매치기",
    "stealth", "prowl", "far sight", "eagle eye", "mind vision", "eyes of the beast", "eye of kilrogg", "distract",
    "pick pocket",
    "추적", "야수 추적", "인간형 추적", "언데드 추적", "악마 추적", "용족 추적", "정령 추적", "거인 추적", "은신 추적",
    "야수 부르기", "야수 소환", "야수 해제", "야수 먹이주기", "야수 치료", "야수 되살리기",
    "track ", "tracking ", "detect ", "call pet", "dismiss pet", "feed pet", "mend pet",
    "음식 창조", "물 창조", "생명석 창조", "영혼석 창조", "화염석 창조", "주문석 창조",
    "마법 증폭", "마법 감쇠", "저주 해제", "독 해제", "질병 치료", "독 치료", "정화", "마법 무효화",
    "야생의 징표", "가시", "인내의 기원", "축복", "자유의 축복", "보호의 축복",
    "자물쇠 따기", "독 제조", "무기 독 바르기",
    "conjure food", "conjure water", "create healthstone", "create soulstone", "create firestone",
    "create spellstone", "amplify magic", "dampen magic", "remove curse", "remove lesser curse", "abolish poison",
    "cure poison", "cure disease", "abolish disease", "purify", "cleanse", "dispel magic", "mark of the wild",
    "gift of the wild", "thorns", "prayer of fortitude", "power word: fortitude",
    "blessing of ", "greater blessing of ", "pick lock", "apply poison",
    "复活", "复生", "救赎", "救贖", "先祖之魂",
    "潜行", "潛行", "追踪", "追蹤", "召唤", "召喚", "祝福", "隐形", "隱形",
    "воскрешение", "возрождение", "оживление",
    "незаметность", "выслеживание", "призыв", "благословение",
}

local UTILITY_EXACT = {
    ["환생"] = true, ["되살리기"] = true, ["부활"] = true,
    ["윤회"] = true, ["구원"] = true, ["야수 되살리기"] = true,
    ["revive pet"] = true, ["reincarnation"] = true,
}

local UTILITY_CONTAINS = { "의 축복", "blessing of", "祝福" }

local function startsWith(s, word) return s == word or s:sub(1, #word) == word end

function NR.IsFormSpellName(name, playerClass)
    local low = lowerText(name)
    if low == "" then return false end
    local list = D.FORM_PATTERNS[playerClass]
    if not list then return false end
    for _, pattern in ipairs(list) do
        if low == pattern or (pattern == "aspect of" and startsWith(low, pattern)) then return true end
        if playerClass == "DRUID" and startsWith(low, pattern .. " (") then return true end
    end
    return false
end

function NR.IsClassUtilitySpellName(name)
    local low = lowerText(name)
    if low == "" then return false end
    if UTILITY_EXACT[low] then return true end
    for _, word in ipairs(UTILITY_PREFIXES) do
        if startsWith(low, word) then return true end
    end
    for _, word in ipairs(UTILITY_CONTAINS) do
        if low:find(word, 1, true) then return true end
    end
    return false
end

-- category of a spell by its name, or nil
function NR.SpellCategoryByName(name, playerClass)
    local low = lowerText(name)
    if low == "" then return nil end
    if NR.IsFormSpellName(name, playerClass) then return "forms" end
    for _, word in ipairs(D.CAMPING_SPELLS) do
        if startsWith(low, word) then return "camping" end
    end
    for _, word in ipairs(D.TRAVEL_SPELLS) do
        if startsWith(low, word) then return "travel" end
    end
    for _, word in ipairs(D.PROFESSION_KEYWORDS) do
        if low:find(word, 1, true) then return "profession" end
    end
    if NR.IsClassUtilitySpellName(name) then return "classskill" end
    return nil
end

-----------------------------------------------------------------------------
-- Items: name and tooltip words (only after the item's class did not decide)
-----------------------------------------------------------------------------
local function any(s, words)
    for i = 1, #words do
        if s:find(words[i], 1, true) then return true end
    end
    return false
end

local EXPLOSIVE = { "폭탄", "다이너마이트", "수류탄", "유탄", "지뢰", "폭발물", "grenade", "bomb", "bombe", "dynamite",
    "sapper charge", "land mine" }
local CAMP_NAME = { "야영", "모닥불", "캠프파이어", "캠핑", "camping", "campfire", "feu de camp", "camp fire", "campsite",
    "camp tent", "camp chair", "露营", "露營", "篝火", "lagerfeuer", "палатка", "костёр", "костер" }
local CAMP_TIP = { "모닥불", "야영", "캠핑", "campfire", "campsite", "feu de camp", "lagerfeuer", "hoguera", "костёр", "костра",
    "篝火", "露营", "露營" }
local TRAVEL_NAME = { "귀환석", "귀환 두루마리", "hearthstone", "scroll of recall", "pierre de foyer", "炉石", "爐石",
    "камень возвращения", "ruhestein", "piedra de hogar", "초공간 절단기", "차원 분할기", "웜홀", "ultrasafe transporter",
    "dimensional ripper", "wormhole", "고삐", "호루라기", "reins", "rênes", "whistle", "sifflet", "bridle", "horn of the",
    "기계타조", "mechanostrider", "해골마", "skeletal horse" }
local BANDAGE = { "붕대", "bandage", "verband", "venda", "бинт", "绷带", "繃帶" }
local WEAPONBUFF = { "맹독", "마비독", "감염독", "효과독", "치명적인 독", "신경 독", "정신 마비 독", "상처 감염 독", "순간 효과 독",
    "발화 독", "마취 독", "instant poison", "deadly poison", "crippling poison", "mind-numbing poison", "wound poison",
    "anesthetic poison", "숫돌", "무게추", "마술사 오일", "반짝이는 오일", "마나 오일", "냉기 오일", "암흑 오일",
    "sharpening stone", "weightstone", "wizard oil", "mana oil", "frost oil", "shadow oil", "wetzstein", "gewichtsstein",
    "zauberöl", "manaöl", "pierre à aiguiser", "caillou", "huile de sorcier", "huile de mana", "piedra de afilar",
    "piedra de peso", "aceite de zahorí", "aceite de maná", "точило", "грузило", "волшебное масло", "масло маны",
    "磨刀石", "平衡石", "巫师之油", "巫師之油", "法力之油", "미끼", "물고기 유인기", "bauble", "nightcrawlers", "fish attractor",
    "화염석", "주문석", "firestone", "spellstone" }
local ELIXIR = { "비약", "영약", "두루마리", "elixir", "élixir", "elixier", "эликсир", "药剂", "藥劑", "flask", "flacon",
    "fläschchen", "frasco", "настой", "合剂", "精煉", "scroll of", "parchemin", "rolle der", "pergamino", "свиток", "卷轴",
    "卷軸" }
local POTION = { "물약", "potion", "trank", "poción", "зелье", "药水", "藥水", "생명석", "영혼석", "healthstone", "soulstone",
    "마나 마노", "마나 비취", "마나 황수정", "마나 루비", "마나 에메랄드", "마나석", "mana agate", "mana jade",
    "mana citrine", "mana ruby", "mana emerald", "엉겅퀴 차", "thistle tea", "악마의 룬", "암흑 룬", "demonic rune",
    "dark rune", "채찍뿌리 줄기", "어둠용의 숨결", "whipper root tuber", "night dragon's breath" }
local FOOD_NAME = { "빵", "음료", "구이", "스튜", "수프", "스테이크" }
local FOOD_TIP = { "음식을 먹으려면", "음료를 마시려면", "must remain seated while" }
local ENGINEERING_TIP = { "engineering", "ingénierie", "기계공학", "工程学", "工程學", "инженерн", "ingenieurskunst", "ingenier" }

-- name: the item's name; tip: its tooltip text (may be ""); classID / subClassID from GetItemInfoInstant
function NR.ItemCategoryByName(name, tip, classID, subClassID)
    local s = lowerText(name)
    local t = lowerText(tip)
    if any(s, EXPLOSIVE) or (classID == D.CLASS_TRADEGOODS and subClassID == D.TRADEGOODS_EXPLOSIVES) then
        return "engineering"
    end
    if any(s, CAMP_NAME) or any(t, CAMP_TIP) then return "camping" end
    if any(s, TRAVEL_NAME) or (classID == D.CLASS_MISC and subClassID == D.MISC_MOUNT)
        or t:find("rideable", 1, true) or t:find("탈 수 있는", 1, true)
        or (t:find("이동 속도가", 1, true) and t:find("탈것", 1, true)) then
        return "travel"
    end
    if any(s, BANDAGE) then return "bandage" end
    if any(s, WEAPONBUFF) or t:find("낚싯대에 사용", 1, true) or t:find("applied to your fishing pole", 1, true) then
        return "weaponbuff"
    end
    if any(s, ELIXIR) then return "elixir" end
    if any(s, POTION) then return "potion" end
    if any(s, FOOD_NAME) or any(t, FOOD_TIP) then return "food" end
    if any(t, ENGINEERING_TIP) or (classID == D.CLASS_TRADEGOODS and subClassID == D.TRADEGOODS_DEVICES) then
        return "engineering"
    end
    return "other"
end

-- what a food or potion restores: "buff" (well fed), "both", "health", "mana" or nil
function NR.EffectKind(tip)
    local t = lowerText(tip)
    if t == "" then return nil end
    if t:find("well fed", 1, true) or t:find("포만감", 1, true) or t:find("进食充分", 1, true)
        or t:find("進食充分", 1, true) or t:find("сытость", 1, true) then
        return "buff"
    end
    local hp = t:find("health", 1, true) or t:find("생명력", 1, true) or t:find("生命", 1, true)
        or t:find("здоровь", 1, true) or t:find("gesundheit", 1, true) or t:find("salud", 1, true)
    local mp = t:find("mana", 1, true) or t:find("마나", 1, true) or t:find("法力", 1, true) or t:find("мана", 1, true)
    if hp and mp then return "both" end
    if hp then return "health" end
    if mp then return "mana" end
    return nil
end

-----------------------------------------------------------------------------
-- "Best only": for food, potions and bandages one item per kind of effect,
-- the highest the player can use (level, item level, then the bigger stack)
-----------------------------------------------------------------------------
local BEST_CATEGORIES = { food = true, potion = true, bandage = true }

local function bestCandidate(e)
    return e.type == "item" and not e.inventorySlot and BEST_CATEGORIES[e.category]
        and (e.effect ~= nil or e.category == "bandage")
end

function NR.FilterBest(entries, playerLevel)
    playerLevel = playerLevel or 999
    local function score(e)
        if (e.minLevel or 0) > playerLevel then return -1 end
        return (e.minLevel or 0) * 10000 + (e.ilvl or 0) * 10 + math.min(e.plainCount or 1, 9)
    end
    local best = {}
    for idx, e in ipairs(entries) do
        if bestCandidate(e) then
            local key = e.category .. ":" .. (e.effect or "")
            local prev = best[key]
            if not prev or score(e) > score(entries[prev]) then best[key] = idx end
        end
    end
    local out = {}
    for idx, e in ipairs(entries) do
        if not bestCandidate(e) or best[e.category .. ":" .. (e.effect or "")] == idx then out[#out + 1] = e end
    end
    return out
end

