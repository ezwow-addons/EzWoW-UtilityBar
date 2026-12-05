# EzWoW - Utility Bar (`EzWoW-UtilityBar`)

## CurseForge

- **Project ID / 프로젝트 ID:** `1741884`
- **Project page / 프로젝트 페이지:** [EzWoW-UtilityBar](https://www.curseforge.com/wow/addons/easyutilitybar)

**[한국어](#한국어) · [English](#english)**

WoW Forever (`Interface: 16001`) · `/ezub`

---

## 한국어

### 개요

가방 속 사용 아이템, 착용 중인 사용 효과 장비, 전문기술, 변신·태세, 직업 보조 스킬을 **분류별로 자동 정리해서 작은 단축바 하나에 모아 주는** 애드온입니다. 새 물약을 줍거나 스킬을 배우면 바로 단축바에 추가되고, 다 쓰면 사라집니다. 전투 중에도 보안 액션 버튼으로 동작하므로 그대로 클릭해서 쓸 수 있습니다.

### 화면 미리보기

![단축바 화면](docs/images/ui_ko.png)

![설정창](docs/images/settings_ko.png)

> 실제 게임 화면입니다(WoW Forever, 한국어 클라이언트). 캐릭터 · 다른 플레이어 이름과 채팅 내용은 가렸습니다.

### 설치

1. `EzWoW-UtilityBar` 폴더를 게임의 `Interface/AddOns/` 폴더에 폴더째 넣습니다.
2. 캐릭터 선택 화면의 **애드온** 목록에서 `EzWoW - Utility Bar`를 켭니다.
3. 접속하면 화면 가운데 아래쪽에 단축바가 나타납니다. 설정은 `/ezub`로 엽니다.

### 단축바 사용법

| 번호 | 부분 | 설명 |
|---|---|---|
| ① | 제목 줄 | 마우스를 올리면 조작 안내 툴팁이 나오고, **1초 동안** 올려 두면 테두리와 **전체 접기/펼치기 · 잠금/해제 · 설정(⚙)** 버튼이 나타나 마우스가 단축바 안에 있는 동안 유지됩니다. 잠금 해제 상태에서는 제목을 **좌클릭 드래그**, 잠긴 상태에서는 **Ctrl + 드래그**로 단축바를 옮깁니다. |
| ② | 분류 헤더 | `v 분류 이름 | 개수` 형태입니다. 클릭하면 그 분류를 접고 펼치며, 상태는 저장됩니다. 잠금을 풀면 헤더를 위·아래로 끌어서 **분류 순서**를 바꿀 수 있습니다. |
| ③ | 아이콘 숨기기 | 잠금 해제 상태에서 제목에 마우스를 1초 동안 올려 두면 아이콘 오른쪽 위에 작은 **x**가 생깁니다. 누르면 그 아이콘만 숨겨집니다. 설정창의 **숨긴 아이콘 복원**으로 되돌립니다. |
| ④ | 접힌 분류 | `>` 표시와 개수만 보입니다. 다시 누르면 펼쳐집니다. |
| ⑤ | 크기 조절 · 재고 경고 | 잠금 해제 상태에서 오른쪽 아래 모서리를 끌어 너비·높이를 직접 바꿉니다. 아이콘의 숫자는 기본 단축바처럼 남은 사용 횟수입니다(충전 아이템은 남은 충전 수, 재료가 필요한 아이템·직업 스킬은 재료로 쓸 수 있는 횟수). 수량이 얼마 남지 않은 소모품·직업 재료·탄약은 숫자가 **빨간색**으로 바뀝니다. |

#### 분류 (16개)

| 분류 | 들어가는 것 |
|---|---|
| 물약·생명석 | 생명력·마나 물약, 생명석 |
| 착용 장비 | 장신구, 기계공학 모자/장화/장갑 등 **착용 중인** 사용 효과 장비 |
| 비약·영약·두루마리 | 비약, 영약, 능력치 두루마리 |
| 무기 강화 | 숫돌, 무기 오일 등 |
| 음식·음료 | 일반 음식, 음료, 버프 음식 |
| 붕대 | 응급치료 붕대 |
| 야영 | 야영 용품 |
| 퀘스트 | 사용 가능한 퀘스트 아이템 |
| 이동 수단 | 귀환석, 탈것 아이템, 탈것 소환 주문 |
| 기계공학 장치 | 폭탄·폭발물과 기계공학 도구 |
| 상자·기타 | 상자 등 그 밖의 사용 아이템 |
| 전문기술 | 배운 전문기술 창·기술 |
| 변신·태세 | 드루이드 변신(바다표범 변신 포함), 전사 태세, 성기사 오라(저항의 오라 포함) 등 |
| 직업 스킬 | 부활, 순간이동/차원문, 축복·버프, 추적, 소환수 관리·악마 소환, 주술사 토템, 창조 등 보조 주문 |
| 직업 재료·탄약 | 주문 재료(재료 가방 포함), 토템, 화살·탄환 |
| 메모 | 직접 쓰는 메모(아래 참고) |

- **전투 중 동작**: 전투 중에는 단축바 구성을 바꿀 수 없는 게임 규칙 때문에 목록은 그대로 두고, 수량·재사용 대기·흐림 표시는 실시간으로 갱신합니다. 분류 헤더를 눌러 접고 펼치는 것은 전투 중에도 됩니다. 전투 중 다 쓴 아이템은 반투명하게 표시했다가 전투가 끝나면 정리합니다. 단축바를 옮기거나 크기를 바꾸는 중에 전투가 시작되면 그 자리에서 멈추고 위치를 저장합니다.
- 단추는 아이템·주문마다 정해져 있어, 가방이 바뀌어도 게임패드나 `/click` 매크로가 다른 아이템을 누르지 않습니다.
- 제조법 아이템은 단축바에 넣지 않습니다.
- **최고 등급만 표시**를 켜면 생명력 물약, 마나 물약, 일반 음식, 음료, 버프 음식, 붕대마다 **내 레벨에서 쓸 수 있는 가장 좋은 것 1개**만 남깁니다.
- **키 누를 때 시전**: 단축바 단추는 게임의 “키를 누를 때 시전” 설정을 그대로 따릅니다(전투 중에 바꾸면 전투가 끝난 뒤 적용).

#### 메모

- **메모** 분류의 **+** 단추로 메모를 만듭니다. 메모마다 단추가 하나씩 생기고(첫 아이템 링크의 아이콘, 없으면 쪽지 아이콘), 마우스를 올리면 내용이, 누르면 메모 창이 열립니다.
- 메모 창이 열려 있을 때 가방·채팅의 아이템이나 퀘스트 목록·퀘스트 추적의 퀘스트를 **Shift+클릭**하면 메모의 커서 자리에 링크가 들어갑니다. 채팅 입력창이 열려 있으면 링크는 채팅창으로 갑니다. 파티 찾기 글쓰기 칸과 함께 열려 있으면 지금 쓰고 있거나 마지막에 쓰던 칸이 받습니다.
- 메모 안의 링크에 마우스를 올리면 툴팁이 나오고, Shift+클릭하면 열린 채팅 입력창에 넣습니다.
- 메모 창 위의 **제목**을 누르면 메모 이름을 바꿀 수 있습니다(Enter로 저장, Esc로 취소, 비우면 "메모 N"). 이름은 단추 툴팁 맨 위에 나옵니다.
- 내용도 이름도 없는 메모는 창을 닫을 때 지워집니다. 메모는 계정의 모든 캐릭터가 함께 씁니다.

#### 애완동물 자동 소환 (기본 꺼짐)

설정에서 켜면 애완동물이 나와 있지 않을 때 즐겨찾기 애완동물 중 하나(즐겨찾기가 없으면 아무 애완동물)를 불러냅니다.

- 전투 · 탈것 · 비행 · 탈것 장치 · 죽음 · 은신 · 죽은 척 · 인스턴스 · 시전 중에는 부르지 않습니다.
- 애완동물을 직접 넣으면 다시 부를 때까지(또는 재접속할 때까지) 쉽니다.

### 설정창 (`/ezub`)

| 번호 | 항목 | 설명 | 기본값 |
|---|---|---|---|
| ① | 표시할 분류 | 위 16개 분류(메모 포함)를 하나씩 켜고 끕니다. | 모두 켬 |
| ② | 분류 헤더 없이 모든 아이콘을 한곳에 합쳐서 표시 | 통합 모드. 헤더 없이 아이콘만 이어서 보여 줍니다. | 끔 |
| ② | 음식·물약·붕대는 최고 등급만 표시 | 종류별 최고 등급 1개만 남깁니다. | 끔 |
| ② | 위로 펼치기 | 단축바를 화면 아래쪽에 둘 때 위로 자라게 합니다. | 끔 |
| ② | 소모품·직업 재료·탄약 부족 시 빨간색 경고 표시 | 재고가 적으면 숫자를 빨간색으로 표시합니다. | 켬 |
| ② | 애완동물 자동 소환 (직접 넣으면 쉼) | 애완동물이 없을 때 즐겨찾기 애완동물을 불러냅니다. 애완동물 도감 기능이 있는 클라이언트에서만 보입니다. | 끔 |
| ② | 언어 | 상자를 누르고 목록(Auto · 한국어 · English · Deutsch · Français · Español · Русский · 简体中文 · 繁體中文)에서 고릅니다. | Auto |
| ② | 스킬 단계 | 직업 스킬을 **최고 단계**만 보일지 **모든 단계**를 보일지 고릅니다. | 최고 단계 |
| ③ | 아이콘 크기 | 24~64 (2 단위) | 36 |
| ③ | 한 줄 개수 | 4~16 | 8 |
| ③ | 불투명도 | 30~100% (10% 단위) | 100% |
| ③ | 마우스 올릴 때만 표시 | 평소에는 숨기고 마우스를 올리면 나타납니다. 숨어 있는 동안에는 클릭을 받지 않고, 전투 중에는 계속 보입니다. | 끔 |
| ④ | 단축바 잠금 / 숨김 | 잠그면 배경이 투명해지고, Ctrl을 누르지 않으면 움직이지 않습니다. 숨김은 단축바 전체를 감춥니다. | 잠금 해제 · 표시 |
| ④ | 전체 펼치기 / 전체 접기 / 새로고침 | 모든 분류를 펼치거나 접고, 가방·장비·주문을 다시 읽습니다. | - |
| ④ | 숨긴 아이콘 복원 (n) | 괄호 안 숫자만큼 숨긴 아이콘을 모두 되돌립니다. | - |
| ⑤ | 단축바 위치 초기화 | 위치·직접 조절한 크기를 지우고 화면 가운데 아래로 되돌립니다. | - |
| ⑤ | 후원하기 · 주소 복사 | 후원 주소를 복사할 수 있는 창을 엽니다. | - |

게임의 **설정 → 애드온 → EzWoW - Utility Bar** 화면에서도 이 설정창을 열 수 있습니다.

### 명령어 (`/ezub`, `/eub`, `/fub`, `/ezwowutilitybar`)

| 명령어 | 설명 |
|---|---|
| `/ezub` | 설정창 열기/닫기 |
| `/ezub lock` | 단축바 잠금/해제 |
| `/ezub show` / `/ezub hide` | 단축바 표시 / 숨기기 |
| `/ezub refresh` | 가방·장비·주문 다시 읽기 |
| `/ezub memo` | 새 메모 쓰기 |
| `/ezub lang <auto\|ko\|en\|de\|fr\|es\|ru\|cn\|tw>` | 표시 언어 변경 |

### 저장 데이터

- `EzWoW_UtilityBarDB` (계정 공통): 분류 표시·순서·접힘, 숨긴 아이콘, 위치·크기, 언어, 메모 등.

### 알아두면 좋은 점

- 단축바를 옮기려면 제목을 끕니다. 잠긴 상태에서는 **Ctrl**을 누른 채 끌어야 움직입니다.
- 크기 조절 모서리와 분류 순서 바꾸기는 **잠금 해제** 상태에서만 됩니다.
- 아이콘을 숨기는 **x** 버튼은 **잠금 해제** 상태에서만 보입니다.
- 전투 중에는 새 아이템이 단축바에 바로 추가되지 않습니다. 전투가 끝나면 자동으로 정리됩니다.

<!-- ezwow-pad-share -->
### 게임패드
- 게임패드 UI를 켜면 EzWoW 창을 패드로 다룰 수 있습니다. 방향키로 이동, A(✕)로 누르기, X(□)로 오른쪽 클릭, LB/RB로 스크롤, B(○)로 닫기입니다. 창 아래에 연결된 패드 모양으로 키 안내가 나옵니다.
- 블리자드 창이 열려 있지 않을 때 **보기(Back) / Create 버튼**을 누르면 화면의 EzWoW 프레임(유틸리티 바, 퀘스트 목록 등)으로 이동합니다. 다시 누르거나 B를 누르면 돌아갑니다.
- 다른 버튼을 쓰려면 설정 > 단축키 > 애드온 > EzWoW > "게임패드: EzWoW 창으로 이동/돌아가기"에 지정합니다(EzWoW-MapFinder가 설치돼 있을 때).

### 기록 공유
- 모든 EzWoW 애드온이 함께 쓰는 기록 공유가 **기본으로 켜져 있습니다**. 직접 확인한 퀘스트 NPC, 희귀 몬스터 목격, 아이템 드롭, 채집 위치를 다른 EzWoW 사용자와 나눕니다.
- `/ezshare` 또는 `/공유`: `on` / `off` 켜기·끄기, `channel on` / `channel off` 서버 채널 사용, `status` 현재 상태와 기록 수.
- 같은 기록을 되풀이해 보내지 않고, 상대에게 없는 기록만 주고받습니다. `/ezshare` 창의 사람 탭에서 상대가 쓰는 공유 버전과 EzWoW 애드온 버전을 볼 수 있습니다.

---

## English

### Overview

Utility Bar **collects usable bag items, equipped on-use gear, professions, forms/stances and class utility spells into one compact bar, sorted by category**. Loot a new potion or learn a skill and it shows up at once; use the last one and it disappears. Buttons are secure action buttons, so they keep working in combat.

### Screenshots

![Utility bar](docs/images/ui_en.png)

![Settings window](docs/images/settings_en.png)

> In-game screenshots with the addon set to English. The game client is Korean, so game text such as zone, item and spell names stays Korean. Character and player names and chat text are blurred.

### Installation

1. Copy the `EzWoW-UtilityBar` folder into the game's `Interface/AddOns/` folder.
2. Enable `EzWoW - Utility Bar` in the **AddOns** list on the character select screen.
3. The bar appears near the lower centre of the screen. Open settings with `/ezub`.

### Using the bar

| No. | Part | Description |
|---|---|---|
| ① | Title bar | Hover for a controls tooltip; keep the mouse on it for **1 second** to bring up the frame and **collapse/expand all · lock/unlock · settings (⚙)**, which stay while the mouse is on the bar. While unlocked, **left-drag** the title to move the bar; while locked, use **Ctrl + drag**. |
| ② | Category header | Shows `v Name | count`. Click to collapse/expand (saved). While unlocked, drag a header up or down to **reorder categories**. |
| ③ | Hide an icon | While unlocked, keep the mouse on the title for 1 second and a small **x** appears on each icon. Click it to hide that icon. Bring icons back with **Restore hidden icons**. |
| ④ | Collapsed category | Shows `>` and the count only. Click again to expand. |
| ⑤ | Resize · low stock | While unlocked, drag the bottom-right corner to set width/height. The number on an icon is the uses left, as on the game's action bar (charges for items with charges, reagent uses for items and class skills that take reagents). Consumables, reagents and ammo that are running low show a **red** count. |

#### Categories (16)

| Category | Contents |
|---|---|
| Potions & Stones | Health/mana potions, healthstones |
| Equipped Gear | On-use gear you are **wearing** (trinkets, engineering helms/boots/gloves, …) |
| Elixirs, Flasks & Scrolls | Elixirs, flasks, stat scrolls |
| Weapon Buffs | Sharpening stones, weapon oils, … |
| Food & Drink | Food, drink, buff food |
| Bandages | First Aid bandages |
| Camping | Camping items |
| Quest Items | Usable quest items |
| Travel & Mounts | Hearthstone, mount items, mount spells |
| Engineering Gadgets | Bombs and explosives together with engineering devices |
| Chests & Other | Lockboxes and other usable items |
| Professions | Learned profession windows/skills |
| Forms & Stances | Druid forms (including Sea Lion Form), warrior stances, paladin auras (including resistance auras), … |
| Class Skills | Resurrection, teleports/portals, blessings and buffs, tracking, pet care and demon summons, shaman totems, conjuration, … |
| Reagents & Ammo | Spell reagents (the reagent bag too), totems, arrows and bullets |
| Memos | Your own memos (see below) |

- **In combat**: the game does not allow rebuilding the bar during combat, so the layout stays as it is while counts, cooldowns and the dimmed look update live. Clicking a category header folds or opens it in combat too. Items used up during combat are dimmed and removed after combat. If combat starts while you are moving or resizing the bar, it stops right there and keeps the position.
- Each button belongs to its item or spell, so a gamepad or a `/click` macro never presses another item after your bags change.
- Recipe items are never put on the bar.
- With **best only** enabled, the bar keeps just **one best usable item per type** (health potion, mana potion, food, drink, buff food, bandage) for your level.
- **Cast on key down**: the bar's buttons follow the game's “cast on key down” option (a change made in combat applies after combat).

#### Memos

- Click **+** in the **Memos** category to write a memo. Each memo gets a button (the icon of its first item link, or a note); hover it to read the memo, click it to open the memo window.
- While the memo window is open, **Shift+click** an item (bags, chat) or a quest (quest log, quest trackers) to put its link at the cursor. With the chat box open the link goes to chat; with the Group Finder post open too, the box you are typing in (or typed in last) takes it.
- Hover a link in a memo for its tooltip; Shift+click it to put it into the open chat box.
- Click the **title** of the memo window to name the memo (Enter keeps it, Esc cancels, empty is "Memo N" again). The name shows on top of the button's tooltip.
- A memo with no text and no name is removed when you close the window. Memos are shared by all characters of the account.

#### Auto-summon companion pet (off by default)

Turn it on in the settings and, whenever no companion pet is out, the bar summons one of your favourite pets (any pet if you have no favourites).

- Never in combat, mounted, flying, in a vehicle, dead, stealthed, feigning death, in an instance or while casting.
- If you put your pet away yourself, it waits until you summon one again (or log in again).

### Settings window (`/ezub`)

| No. | Option | Description | Default |
|---|---|---|---|
| ① | Visible categories | Turn each of the 16 categories (memos included) on or off. | All on |
| ② | Show all icons without categories | Unified mode: icons only, no headers. | Off |
| ② | Food, potions, bandages: best only | Keep one best item per type. | Off |
| ② | Grow upward | Lets the bar grow upward when placed at the bottom of the screen. | Off |
| ② | Highlight low-stock consumables, reagents & ammo | Red count when stock is low. | On |
| ② | Auto-summon companion pet (pauses if you dismiss it) | Summons a favourite pet when none is out. Shown only on clients with the pet journal. | Off |
| ② | Language | Click the box and pick from the list (Auto · 한국어 · English · Deutsch · Français · Español · Русский · 简体中文 · 繁體中文). | Auto |
| ② | Spell ranks | Show class skills at **Highest rank** only or **All ranks**. | Highest rank |
| ③ | Icon size | 24–64 (steps of 2) | 36 |
| ③ | Icons per row | 4–16 | 8 |
| ③ | Opacity | 30–100% (steps of 10) | 100% |
| ③ | Show only on mouseover | Hidden until you mouse over it; while hidden it takes no clicks, and in combat it stays shown. | Off |
| ④ | Lock / Hide toolbar | Locking makes the background transparent; the bar then only moves with Ctrl held. Hide hides the whole bar. | Unlocked · shown |
| ④ | Expand all / Collapse all / Refresh | Expand or collapse every category; rescan bags, gear and spells. | - |
| ④ | Restore hidden icons (n) | Brings back all hidden icons (count in brackets). | - |
| ⑤ | Reset bar position | Clears position and manual size and moves the bar back near the lower centre. | - |
| ⑤ | Support · Copy link | Opens a box with the support link to copy. | - |

The same window can also be opened from the game's **Settings → AddOns → EzWoW - Utility Bar** page.

### Slash commands (`/ezub`, `/eub`, `/fub`, `/ezwowutilitybar`)

| Command | Description |
|---|---|
| `/ezub` | Open/close settings |
| `/ezub lock` | Lock/unlock the bar |
| `/ezub show` / `/ezub hide` | Show / hide the bar |
| `/ezub refresh` | Rescan bags, gear and spells |
| `/ezub memo` | Write a new memo |
| `/ezub lang <auto\|ko\|en\|de\|fr\|es\|ru\|cn\|tw>` | Change display language |

### Saved data

- `EzWoW_UtilityBarDB` (account-wide): visible categories, order and collapsed state, hidden icons, position/size, language, memos, etc.

### Tips

- To move the bar, drag its title. While the bar is locked, hold **Ctrl** while dragging.
- The resize corner and reordering categories only work while the bar is **unlocked**.
- The **x** hide buttons only appear while the bar is **unlocked**.
- New items are not added during combat; the bar updates automatically when combat ends.

### Gamepad
- With the gamepad UI on, EzWoW windows work with a gamepad: D-pad to move, A (✕) to press, X (□) for right-click, LB/RB to scroll, B (○) to close. A key guide in your pad's button style shows under the window.
- With no game window open, press **View (Back) / Create** to move to the EzWoW frames on screen (Utility Bar, quest list and more). Press it again or B to go back.
- To use another button, set Key Bindings > AddOns > EzWoW > "Gamepad: move to / leave the EzWoW frames" (with EzWoW-MapFinder installed).

### Record sharing
- Record sharing, used by all EzWoW addons, is **on by default**. Quest NPCs, rare monster sightings, item drops and gathering spots you have seen yourself are shared with other EzWoW users.
- `/ezshare`: `on` / `off` to turn it on or off, `channel on` / `channel off` for the server channel, `status` for the current state and record counts.
- Records are not sent again and again: players exchange only what the other side does not have yet. The Players tab of the `/ezshare` window shows each player's sharing version and EzWoW addon versions.

---

## Support / 후원

If you find this addon useful, you can support its development.

애드온이 도움이 되셨다면 개발 후원으로 응원해 주세요.

[Buy Me a Coffee ☕](https://buymeacoffee.com/qqhrqqhr2)

<a href="https://buymeacoffee.com/qqhrqqhr2"><img src="docs/images/bmc_qr.png" alt="Buy Me a Coffee 후원 QR 코드" width="220" /></a>
