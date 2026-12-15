# LakeSong roadmap after the initial Accessibility and Multiplayer updates

Status: planning document, updated 2026-12-15. Nothing in this
roadmap is implemented, committed, or published by this document.
LakeSong is a temporary working title for a small two-player voxel
clearing survival slice in Godot 4, separate from Voix du Lac and
Lantern Hollow. Lantern Hollow dates and scope are not LakeSong
commitments; Lantern Hollow material appears here only where the
user stated the same cozy survival direction for shared blind/visual
play.

Current baseline: v0.9.5 Build 16 (startup freeze speech
isolation; self-test 378/0, leak orphans 0), published Latest
2026-12-15 after the Windows gate passed and the user authorized
publication. Prior baseline v0.9.4 Build 15 (updater
replacement/retention repair) froze on opening in a fresh
installed folder (music continued, window immovable, forced close
via Task Manager); root cause was Godot's Windows SAPI driver
enumerating voice tokens on the main thread. v0.9.5 isolates
Windows speech in a bounded helper process; Windows evidence
2026-12-15: v0.9.5 Build 16 works on the user's Windows machine.
Updater pruning and previous-version preservation passed on
Windows under v0.9.4 evidence. AccessKit with NVDA/JAWS/Narrator, partner
playtest, in-person LAN, and long-session Windows RAM/exit remain
unverified. No blind-playability claim is made until the partner
playtests.

## Priority order (stated 2026-12-15)

1. **Groundwork first:** basic game functionality and menus. The
   game must open, navigate, play, save, exit, and update reliably
   before any new system is added. Freeze/stability repairs,
   menu/focus/speech reliability, and the Phase 0 gates come
   before content.
2. **Then systems by operation and interaction:** everything else
   is organized below by how it operates inside the game and how
   systems feed each other (see System interaction map), not as a
   feature wishlist. A system enters a phase only when the systems
   it depends on already work and are verified.
3. Partner-created accessibility/ease fixes slot in at the top of
   whatever phase is active (Phase 0.1 process), never behind new
   content.

## Rules that apply to every phase

- Accessibility is an acceptance gate for every feature, not a later
  pass. No feature ships if the blind partner cannot find, operate,
  and understand it without a mouse and without screen text being
  read aloud in full.
- Built-in speech speaks only the selected item and
  player-triggered or event announcements. Never read all screen
  text. Repeat (L), announcement log (J), Speech On/Off, and Stop
  current speech (K, rebindable) remain available. Speech uses the
  default system voice; the removed Speech Voice button and
  voice-list enumeration do not return without a separate verified
  repair and partner approval.
- Keyboard first: predictable linear menus, visible focus, focus
  guard recovery, no skipping/dropping/resetting focus, rapid Enter
  never deselects a menu. Escape only closes menus one level and
  opens the Save/Exit pause menu in game. H only toggles help.
  Each key has one clear purpose; help text matches actual bindings.
- Every control and world object gets an accessible name and
  description (AccessKit), a spoken name/value/state where relevant,
  redundant sound + text + visual feedback, and text that wraps and
  scrolls at 80-160% text size without horizontal runoff.
- Audio: Universal/Music/Ping/Effects sliders and toggles, Speech
  separate. Procedural coded tones are exempt from the human-made
  media rule; any recorded audio/music must be verified human-made
  unless the user expressly uses the cue word "generate". No
  generated images or media without express consent.
- Timed reflex prompts only where already authorized: taking pies
  out of the oven before they burn, and hunting. Sewing, other
  cooking, and other minigames have no timed stitching and no
  reflex-only failure. Timing is pauseable/adjustable where used.
- No win conditions. The winter feast is a shared moment, not a
  win condition. No hydration/thirst/drinking system: none was
  authorized for this game.
- Crafting stays in the inventory screen. Recipes define slots
  matching ingredient tags; recipes themselves do not carry tags.
- Architecture: new/changed menus, assets, and related scripts use
  separate Godot nodes with their own scripts/scenes. No return to
  a monolithic main script.
- Collaboration: check repository commits, branches, and pull
  requests before editing or publishing; preserve and integrate
  partner accessibility/ease-of-use fixes; stop on conflict. New
  branch from latest main per change; merge by pull request only
  after all tests pass, including the mandatory memory-leak check;
  tag and release from main; manually mark Latest; extra
  information in the optional release description. Exception
  (2026-12-14): simple updates with no partner changes may commit
  directly to main after the partner/conflict check.
- Verification honesty: distinguish code-text presence, script
  parsing, headless tests, rendered screenshots, exported-build
  testing, Windows testing, and partner playtesting. Named dated
  backup with contents evidence before editing an existing project.
  Visual comfort is an acceptance criterion.
- SemVer 2.0.0 for all new releases; past calendar releases are
  unchanged. During 0.y.z, backward-compatible features increment
  MINOR, backward-compatible bug fixes increment PATCH, and
  breaking changes are stated in the optional description.
  1.0.0 only when the public contract is stable and depended on:
  save/settings/keybind-profile formats, LAN/network protocol and
  PIN joining, updater manifest fields and stable asset names,
  documented keyboard/accessibility behavior, documented game
  rules. After 1.0.0, incompatible contract changes increment
  MAJOR, compatible features MINOR, compatible fixes PATCH.
  Released contents are never modified; corrections are new
  versions. Deprecate in a MINOR release before later removal.

## System interaction map

How the systems operate together. Read each row as: this system
consumes inputs from, and produces outputs for, the others. Phase
order follows these dependencies.

| System | Operates on | Feeds into | Depends on |
| --- | --- | --- | --- |
| Menus / focus / speech | Every panel and control | All player actions; announcements | Groundwork stability; settings |
| Settings / keybinds | Speech, audio, text size, keys | Menus, movement, handbook text | Save/persistence format |
| Movement / camera / collision | World geometry | Gathering, building, hunting, sonar/GPS targets | World assets; input |
| Sonar / GPS / spoken map / beacon | World objects, partner position | Navigation to gather/build/chat partners | World state; multiplayer sync |
| Gathering / world nodes | Faced objects, tools | Personal inventory | Movement; inventory capacity |
| Inventory (personal + shared + hotbar/bags) | Gathered/crafted items | Crafting, cooking, building, eating, storage | Host-authoritative transactions |
| Crafting (in inventory) | Ingredient tags, have/need counts | Tools, blocks, clothing, bags, food prep | Inventory; recipe data |
| Campfire / pot / jug cooking | Ingredients, water route, fire | Food, brewing inputs, feast | Inventory; timers; sparse speech |
| Seasons / timers | Calendar state, growth/ferment timers | Foraging/gardening availability, brewing, feast | Multiplayer sync; save format |
| Building / camp | Blocks, storage furniture | Shared storage access, shelter, decor placement | Inventory; collision; sonar naming |
| Chat / presence | Partner connection | Coordination for every shared system | Multiplayer; focus rules |
| Save / load / migration | All persistent state | Continue, rejoin, update safety | Versioned format; every system above |
| Updater / release | Installed files, manifest | Safe delivery of every fix | Stable asset names; retention rules |
| Handbook / help / tutorials | Actual bindings and rules | Learnability of every system | Features existing first; search gate |

Interaction rules that follow from the map:

- No system ships without its menu route, spoken name/value/state,
  refusal reasons, help entry, and save/sync behavior defined.
- Inventory is the hub: gathering, crafting, cooking, building,
  clothing, and storage all transact through it, host-authoritative
  and atomic, so inventory defects block those systems.
- Seasons gate inputs (forage/garden) and outputs (feast), so
  season sync and save migration land before seasonal content.
- Navigation (sonar/GPS/map/beacon) is how a blind player reaches
  every other system; new world content adds sonar names and
  categories in the same change, never later.

## Voix du Lac intent: what transfers, what does not

Sources reviewed 2026-12-15: `~/memory/topics/voix-du-lac.md`, the
Voix du Lac README and EDITING_GUIDE in the shared archive copy
(`~/workspace/project-review/voix-du-lac-copy-b/`), and the recorded
discussion of the user's intent for that local-AI project. Voix du
Lac work itself is stopped and is not resumed; its code is not
copied (one copy truncated, the other a 28,860-line monolith that
fails parsing). Only design intent transfers, filtered through
LakeSong's smaller two-player cozy scope and stated rules.

Intent that transfers (already reflected in phases below):

- Natively playable by blind players without a mouse: built-in
  speech, AccessKit names/descriptions/live regions, sonar,
  voiced GPS, spoken status and map, distinct material sounds,
  faced-object announcements, replayable announcements.
- Keyboard-first menus with predictable focus; help reopenable and
  re-spoken; status readout on request rather than constant chatter.
- Host-authoritative multiplayer with LAN discovery and manual
  address fallback; partner presence in sonar; join/leave
  announcements. (LakeSong adds PIN joining; separate-network play
  still needs relay/port-forwarding/VPN and is not claimed.)
- Vintage Story-spirit survival loops in cozy form: gathering,
  inventory crafting, campfire cooking, seasons, farming/gardening,
  building, storage, clothing/sewing.
- Guided first objectives / tutorials inside relevant sections.
- Handbook as categorized, searchable reference generated from
  actual game data (Phase 7, after the search gate).
- Procedural coded audio; no bundled third-party textures/assets;
  human-made media rule applies to anything recorded.
- Self-test discipline: headless checks for world, menus, speech
  text, save/load, multiplayer; exact pass/fail counts. LakeSong
  adds the mandatory leak check and Windows/partner gates Voix
  lacked, because Voix's claimed checks did not match its code.

Intent that does not transfer / remains uncertain (see Uncertain
section; each needs an explicit user/partner decision):

- Procedural terrain, biomes, large world generation, mining depth,
  ore/smithing chains.
- Knapping, clayforming, chiseling/microvoxels, shaping minigames.
- Armor, races, classes, gifts/burdens, magic, dragons, mobs/combat.
- Mod Maker / no-code content tools and mod-pack transfer.
- Hunger/health/stamina/breath meters, fall damage, fainting,
  spoilage, room scoring, trading, carts/tents/nomadic systems.
  LakeSong needs stay gentle and recoverable; hydration is ruled out.
- Speech voice selection (Voix had it; LakeSong removed it after
  freeze/memory reports; return needs verified repair + partner
  approval).
- Visual-mode-only extras that bypass blind operation (draggable/
  pinnable menus, graphical-only hotbar, minimap-only information):
  visual mode may add, never replace, the keyboard/speech route.
- Monolithic main script and claim-first documentation: explicitly
  rejected; separate nodes and verified counts only.

## Phase 0 — Groundwork: basic functionality, menus, and completion gates

Nothing in later phases starts as shipped content until these gates
pass. Repairs found here are PATCH releases; a genuinely new
backward-compatible capability is a MINOR release.

### 0.0 Basic game functionality and menus (first priority)

- Reliable open/close: launch to main menu, every menu opens,
  returns, and closes by keyboard with focus preserved; no freeze,
  immovable window, or lingering process on open, Options return,
  or exit. The v0.9.4 startup freeze was the blocking example;
  v0.9.5 Build 16 repaired it (Windows speech isolation) and works
  on the user's Windows machine as of 2026-12-15. Long-session
  RAM/exit and partner verification still gate new content.
- Core loop operable end to end: New Game, Join Game, Options,
  Help (H), Exit; movement/turning, faced-object speech, gather,
  inventory crafting, campfire/pot/jug cooking, eat, place/remove
  blocks, chat, announcement log, save/exit, continue/rejoin,
  Check for Updates.
- Menu groundwork rules hold everywhere: linear predictable order,
  visible focus, rapid Enter never deselects, Escape closes one
  level (Save/Exit pause in game), H only toggles help, text wraps
  and scrolls at 80-160%, selected-item speech only.
- RAM/storage protection: leak check flat, bounded logs/backups/
  rollbacks, retention pruning verified; continued growth blocks
  publication.
- Acceptance: user Windows test of open/menu/exit cycles plus
  partner route in 0.2; sandbox evidence alone never closes 0.0.

### 0.1 Partner-created accessibility and ease-of-use fixes

- Integration slot: partner fixes and uploads are reviewed first,
  preserved, and integrated before conflicting work proceeds.
  Partner work is never overwritten to make room for roadmap work.
- Known partner item: a typical blind-gaming keybind preset was the
  partner's plan. It is not implemented and is not assumed; it
  enters only as partner-created content through the review
  process below, or by explicit user/partner request.
- Partner stopped LakeSong changes for now (2026-12-14) because of
  Godot accessibility limits and frustration with game
  accessibility. Roadmap scheduling must not assume partner labor.
- Acceptance: each partner change has a named backup, conflict
  check, self-test, leak check, rendered check where visual, and a
  plain-language What's New entry. Partner judgment on whether a
  fix helps is recorded as partner judgment, not inferred.

### 0.2 Partner playtest and blind playability

- Full route with visuals disabled where practical: launch, main
  menu, options, keybinds, help, host/join, movement, sonar, GPS,
  spoken map, gather, craft in inventory, campfire/pot/jug cooking,
  eat, place/remove blocks, chat, announcement log, save/exit,
  rejoin/continue, Check for Updates.
- Cognitive-load check on ordinary tasks: number of steps, speech
  verbosity, announcement overlap, recovery from wrong menu, wrong
  PIN, cancel join, dry pot, occupied block cell, already-full jug.
- Acceptance: partner completes the route without mouse recovery,
  without all-screen-text reading, and reports where navigation or
  speech still frustrates. Defects become Phase 0 repairs before
  new content.

### 0.3 AccessKit and screen readers

- Verify exported Windows build with NVDA, JAWS, and Narrator:
  names, roles, values, states, live regions, focus order, modal
  focus entry/exit, slider value speech, form errors.
- Decide and document interaction between built-in speech and a
  running screen reader so speech does not overlap uncontrollably.
  Built-in speech only remains the chosen default unless the user
  and partner revisit it; reference preference for screen-reader
  integration does not override that choice by itself.
- Updater window: native controls, progress name/role/value,
  sparse milestone announcements, keyboard operation, prompt-first
  Godot-files behavior, minimize/restore/maximize, visible launch.
- Acceptance: screen-reader pass recorded per reader; failures are
  Phase 0 defects. No WCAG certification is claimed.

### 0.4 LAN, PIN, and multiplayer completion

- In-person LAN test on two computers, one instance each; never two
  instances on the user's computer. Discovery broadcast, PIN
  joining, wrong-PIN rejection, manual Join by Address fallback,
  cancel search/connect by button and Escape, Windows Firewall
  private-network allowance (UDP 47771, TCP 47770).
- Host-authoritative shared state: inventory, campfire, gathered
  nodes, placed blocks, chat, partner position; disconnect,
  rejoin, host save/continue, quit routes.
- Separate-network play is not claimed: PIN-only joining across
  networks would need a rendezvous/relay service or port
  forwarding/VPN, which is a separate decision, not Phase 0.
- Acceptance: in-person join succeeds and fails safely; shared
  state stays in sync; no stuck connecting screen.

### 0.5 Speech, audio, settings, and Windows behavior

- Windows audibility: built-in speech (default voice), Test speech,
  Test sound, Test ping, Test music, Universal/Music/Ping/Effects
  controls, boiling speedup, sonar, partner beacon, footsteps and
  proximity cues. Freeze/memory behavior after Speech Voice removal.
- Settings persistence: speech, audio buses, text size, camera
  motion, brightness/saturation/FOV, keybinds and named profiles,
  announcement amount. Invalid saved values sanitize safely.
- Windows RAM, long-session stability, exit behavior, updater
  download/retry/cancel, integrity repair, Godot source
  current-skip and repair, previous-version changelog handoff.
- Acceptance: user Windows test plus partner report; sandbox
  results are not presented as Windows evidence.

### 0.6 Searchable navigation (after full accessibility verified)

- Only after 0.1-0.5 pass: make inventory, settings, handbook
  (when added), and help text-searchable for easier navigation.
  This is a future feature recorded 2026-12-14, explicitly not for
  current versions before that gate.
- Search results are a predictable linear list, selected item
  spoken, Escape returns to the prior panel and entry, no
  all-results reading, works at 160% text size.
- SemVer: MINOR (new backward-compatible functionality).

## Partner-created content: integration slots and review process

Partner creations are not invented in this roadmap. The following
slots exist so partner work has a defined place when it arrives:

- Accessibility/ease-of-use fixes (Phase 0.1, highest priority).
- Keybind preset or control-scheme work, if the partner creates it.
- Audio cues, sonar/GPS/map improvements, speech wording.
- Menu, help, handbook, or tutorial text and structure.
- Gameplay systems, items, recipes, world content, or tools the
  partner builds or specifies.
- Code, scenes, assets, or documentation uploaded by the partner.

Review process for every partner item:

1. Check repository commits/branches/pull requests before touching
   related files; stop on conflict.
2. Named dated backup; verify backup contents and show evidence.
3. Read the partner change as submitted; preserve intent; do not
   silently rewrite partner accessibility decisions.
4. Integrate on a new branch from latest main; separate Godot
   nodes for new/changed menus, assets, and scripts.
5. Tests: import, script checks, self-test, mandatory leak check,
   localhost multiplayer where state changes, rendered screenshots
   where visual, extracted-source check for release packages.
6. Partner playtest for accessibility-affecting changes; user
   visual-comfort check for visual changes.
7. Plain-language What's New and changelog entries (Added /
   Improved / Removed / Fixed / Restored). Credit partner work as
   partner work in release notes when the partner agrees.
8. Publish only after all tests pass; SemVer by change type;
   breaking changes stated in the optional description.

## Phase 1 — Shared camp foundation

Depends on: Phase 0 gates.

- Shared camp and shared inventory as the core loop: one camp, one
  inventory, synced seasons and timers when seasons arrive.
- Camp building with placed blocks beyond wood/stone: floors,
  walls, roof pieces, door/opening, storage, work surfaces, placed
  from inventory crafting, removable with return, collision and
  depenetration, faced-object speech and sonar names for every
  piece. Building must be operable by keyboard with spoken cell,
  direction, and refusal reasons; no mouse-only placement.
- Accessible text chat completion: history review entry by entry,
  partner message announcement without flooding, typing never
  triggers game keys, Escape closes and returns focus.
- Partner beacon and presence: directional audio beacon toggle,
  partner direction readout, sonar naming partner first, join/leave
  announcements, independent action while partner is in menus.
- Save/load hardening: versioned save format, migration from older
  saves, damaged-save recovery without softlock, host save with
  quit/rejoin/continue.
- Acceptance: both players build, store, chat, find each other, and
  recover from mistakes; partner completes camp tasks blind.
- SemVer: MINOR per feature release; save-format breaks stated
  during 0.y.z, MAJOR after 1.0.0 if incompatible.

## Phase 2 — Seasons and the yearly loop

Depends on: Phase 1 shared camp/inventory and synced timers.

- Summer and Winter seasons with synced season/timer state for both
  players, spoken season/time readout, and seasonal audio/visual
  change that does not rely on color alone.
- Summer: foraging and gardening only in Summer; finding and
  cultivating wild plants; hunting animals.
- Winter: brewing wines and ales, making soups and pies; no
  foraging or gardening in Winter.
- Year-round in both seasons: cooking, hunting, and brewing.
- Winter feast: a shared seasonal moment using stored food and
  drink; explicitly not a win condition, no score, no fail state
  for missing it.
- Seasonal scarcity is gentle/cozy: preparation and storage matter,
  punishment and death spirals do not. Any hunger/need system stays
  recoverable and clearly announced; no hydration system.

### Individual inventories plus shared camp storage

- Relationship to Phase 1: Phase 1 establishes the shared camp and
  one shared inventory. Phase 2 does not remove that shared pool;
  it splits storage into (a) one personal inventory for each player
  and (b) shared camp storage owned by the camp. Later roadmap
  references to shared inventory mean shared camp storage unless a
  personal inventory is named.
- Personal inventory: carried by that player, available away from
  camp, and persistent across disconnect, rejoin, save, and load.
  Each save records which personal inventory belongs to the host
  player and which belongs to the partner player, so reconnecting
  restores the correct inventory rather than merging or swapping
  them. Gathered and crafted items go to the acting player's
  personal inventory by default unless the player explicitly
  chooses shared camp storage where that choice is offered.
- Shared camp storage: remains the common seasonal stockpile for
  winter preparation, the winter feast, building materials, and
  items either player deliberately deposits for both players. It is
  accessed at camp storage, not remotely from anywhere, so camp
  location and storage placement keep a clear purpose.
- Transfer rules: at camp storage, either player can move items
  personal-to-shared and shared-to-personal by one, by stack, or
  all of a selected item type. Every transfer states item, amount,
  source, and destination before confirmation where the amount is
  not one, and announces the result once. Refusals state the exact
  reason and change nothing. Slot capacity is defined by the
  hotbar/bag subsection below; no weight limit is assumed. Every
  capacity refusal states remaining space and changes nothing.
  Dropping items in the world, if added later, must state owner and
  pickup result so personal items are not silently converted into
  shared stock.
- Crafting stays in the inventory screen, with clearly labelled
  Personal and Shared camp storage sections. Have/need counts are
  spoken separately for personal, shared, and combined totals.
  Recipes use the acting player's personal inventory first; shared
  camp storage ingredients are used only when the player explicitly
  enables that source for the craft, and the confirmation names how
  many of each ingredient will come from each place. Crafted output
  goes to the acting player's personal inventory by default.
  Ingredient-tag recipe slots are unchanged.
- Multiplayer sync and conflict prevention: the host is
  authoritative for both personal inventories and shared camp
  storage. Every gather, craft, deposit, withdrawal, consumption,
  placement, and removal is one atomic host-validated transaction
  with a unique request identifier, so a repeated or retried request
  cannot duplicate or lose items. If both players try to withdraw
  or consume the last unit at the same time, exactly one succeeds;
  the other receives a specific spoken refusal and refreshed counts.
  Disconnect during a transfer leaves the item in exactly one
  place. Rejoin sends a complete inventory snapshot before play
  resumes; stale client counts never overwrite host state.
- Accessibility: Personal and Shared camp storage are separate,
  predictable linear sections with spoken headings, item name,
  amount, owner/location, and selected-item speech only; the whole
  inventory is never read aloud. Transfer controls speak action,
  amount, source, and destination, keep focus on the same item or
  its nearest remaining entry after a transfer, and Escape returns
  one level with focus restored. When searchable navigation arrives
  under Phase 0.6, search covers personal inventory, shared camp
  storage, or both by an explicit filter, and each result states
  where the item is stored. Text wraps and scrolls at 80-160%.
- Save migration: the save format version increments. An older
  Phase 1 save migrates with its entire shared inventory becoming
  shared camp storage unchanged and both personal inventories
  starting empty; no items are divided, duplicated, or deleted by
  migration. Migration is tested from the oldest supported save,
  a current save, and a damaged save. A failed migration leaves the
  original save untouched and states the recovery route.
- Acceptance: each player gathers into the correct personal
  inventory; deposits and withdrawals work in both directions by
  one, stack, and all; crafting source selection and output
  destination are correct; simultaneous last-unit withdrawal has
  exactly one winner; disconnect/rejoin during transfer neither
  duplicates nor loses items; migrated Phase 1 stock is intact in
  shared camp storage; the partner completes personal/shared
  transfer and crafting tasks blind without all-screen-text reading.
- SemVer: MINOR for individual inventories as new backward-
  compatible functionality during 0.y.z, with the save-format and
  network-protocol changes stated in the optional release
  description. After 1.0.0, an incompatible save or protocol change
  of this kind increments MAJOR unless migration keeps old saves
  and clients compatible under the documented contract.

### Hotbar and adjustable inventory scale (Vintage Story-inspired)

Reference model, adapted rather than copied: Vintage Story uses a
10-slot main hotbar selected with number keys 1-0, four bag slots,
and portable bags/backpacks that add inventory slots (for example
small baskets add fewer slots than larger backpacks; specialized
bags may restrict item types). Its GUI scale setting also scales
hotbar item size. Sources:
[Vintage Story Wiki: Starter Guide](https://wiki.vintagestory.at/Starter_Guide),
[Vintage Story Wiki: Bag](https://wiki.vintagestory.at/Bag),
[Vintage Story Wiki: Accessibility](https://wiki.vintagestory.at/Accessibility/it).
No Vintage Story assets, text, recipes, or exact item progression
are copied; LakeSong slot counts and bag tiers are tuned for two
players, cozy pacing, and blind-first operation.

- Placement in roadmap: the hotbar ships with Phase 2 individual
  inventories, because personal carry needs a quick-access layer
  distinct from shared camp storage. Bag/backpack capacity
  progression deepens in Phase 4 with crafting/tools/storage.
  Inventory UI scale is a Phase 2 setting, completed with the
  Phase 7 settings pass.
- Hotbar structure: each player has a personal 10-slot hotbar
  (keys 1-9 and 0 by default, rebindable as one documented action
  group), one off-hand/passive slot only if a clear LakeSong use
  exists (for example torch/lantern), and four bag slots. The
  hotbar belongs to the personal inventory; shared camp storage
  has no hotbar and is never selected by number keys. The selected
  hotbar slot is the held/ready item for place, eat, use, and
  tool actions, replacing any implicit "first matching item"
  behavior with an explicit spoken selection.
- Keyboard operation, no mouse dependence: number keys select a
  slot directly; previous/next hotbar keys cycle with wraparound;
  a spoken hotbar review lists slots one at a time on request
  (selected item only, never the whole bar read automatically).
  In the inventory screen, keyboard commands assign the focused
  personal item to a chosen hotbar slot, swap slots, clear a slot,
  and equip/unequip bags, with focus preserved and every result
  announced once. Mouse drag-and-drop may exist as an extra, never
  as the only route.
- Selected-item speech: selecting a slot announces slot number,
  item name, stack amount, and empty state ("Hotbar 3: wooden
  block, 12." / "Hotbar 4: empty."). Bag slots announce bag name,
  slots added, and contents count. Speech verbosity settings may
  shorten this, but slot identity is never visual-only; visible
  highlight, slot number, and icon/name text agree with speech.
- Slot and stack rules: one stack per slot; stack limits are per
  item type and documented in help/handbook; gathering fills the
  selected matching stack first, then other matching stacks, then
  empty hotbar slots, then bag slots, then refuses with a spoken
  full-inventory reason and leaves the world item in place.
  Tools, bags, clothing, and placed-art pieces do not stack unless
  a specific item says otherwise. Splitting/merging stacks is
  keyboard-operable by one, half, stack, and all where relevant.
- Adjustable inventory scale, two separate meanings:
  1. Capacity scale (gameplay): base personal capacity is the
     10 hotbar slots. Equipping crafted bags/backpacks in the four
     bag slots adds personal slots in tiers (small woven basket,
     larger sack, leather backpack, sturdy backpack, and possibly
     specialized gathering/mining-style bags restricted by item
     tags). Removing a non-empty bag keeps its contents inside the
     bag; only empty bags may sit in ordinary slots; a bag cannot
     contain another non-empty bag. Capacity progression is crafted
     in Phase 4 from Phase 3 materials, so early play is
     constrained but never softlocked: shared camp storage remains
     available at camp even with no bags.
  2. UI scale (accessibility setting): an "Inventory scale"
     slider scales hotbar/inventory slot size, icons, and slot
     numbers independently from the existing 80-160% text size,
     with a combined-fit check so inventory scale plus 160% text
     never clips horizontally, pushes controls off screen, or
     traps focus. Settings speak name and value, persist per
     player, sanitize invalid values, and offer reset. This
     mirrors the purpose of Vintage Story GUI scale without
     copying its interface.
- Personal vs shared: hotbar and bags are personal; depositing to
  shared camp storage moves the stack out of its hotbar/bag slot
  and announces the freed slot. Withdrawing from shared storage
  fills personal slots by the gathering fill order and refuses
  atomically if the full requested amount cannot fit, unless the
  player explicitly chooses "take what fits" with the fitted
  amount announced. Crafting counts personal hotbar+bag contents
  as personal; shared ingredients remain explicit opt-in as above.
- Multiplayer sync: host-authoritative slot state (hotbar order,
  selected slot, bag contents, stack amounts) for both players;
  selection changes are local-feeling but validated, item moves
  are atomic transactions with unique request identifiers, and
  simultaneous last-unit or last-slot conflicts have exactly one
  winner with a spoken refusal for the other. Partner-visible
  held item updates without flooding announcements. Rejoin
  restores hotbar order, selected slot, and bag contents exactly.
- Save migration: save version increments. Older saves migrate
  shared stock to shared camp storage unchanged; personal items
  fill hotbar slots in a documented stable order, overflow stays
  in shared camp storage rather than being deleted, selected slot
  defaults to slot 1, and no bags are invented. Settings migration
  defaults inventory scale to 100%. Failed migration leaves the
  original save untouched.
- Acceptance: partner selects every hotbar slot by number key and
  by cycling, hears correct item/amount/empty state, assigns and
  swaps items blind, equips each bag tier and hears added capacity,
  fills inventory and receives a specific full refusal with no item
  loss, deposits/withdraws with slot results announced, sets
  inventory scale at minimum/maximum with 160% text without
  clipping, and disconnect/rejoin preserves order and selection.
  Leak check flat across equip/unequip and stack split/merge cycles.
- SemVer: MINOR for hotbar/bags/inventory-scale as new backward-
  compatible functionality during 0.y.z, with save, settings, and
  network-protocol changes stated in the optional description.
  Later bag tiers are MINOR; changing slot counts, stack limits,
  or fill order after 1.0.0 is a documented game-rule change
  (MAJOR if incompatible with the public contract).

- Acceptance: season change syncs, seasonal availability rules are
  announced before refusal, winter route is completable from stored
  goods, partner can plan by speech/sonar/GPS alone.
- SemVer: MINOR. Season rules are documented game rules in the
  public contract once shipped.

## Phase 3 — Food: foraging, gardening, hunting, cooking, brewing

Depends on: Phase 2 seasons; cooking builds on the existing
campfire/pot/jug route.

- Foraging (Summer): wild plants, berries, mushrooms beyond
  puffball; faced-object speech, sonar categories, regrowth timers
  announced on request, gathering safe under rapid repeat and
  last-node conditions.
- Gardening (Summer): planting, watering by jug route, growth
  stages spoken on inspection, harvest into shared inventory.
  Garden beds are separate asset nodes with sonar names.
- Hunting (year-round): quarry location known through audio cues
  at all times unless the quarry leaves the area; Bop-it style
  timed audio prompt with clear cue and distinct action is the
  only reflex element; adjustable timing; failure is recoverable
  and never blocks food progress entirely.
- Cooking (year-round): extensive food menu over time — soups,
  pies, and further dishes. Ingredient tags with recipe slots
  matching tags. Sparse cooking speech: start, halfway, ready;
  boiling/progress audio speeds up near completion and stops on
  complete/cancel. Dry-pot and wrong-ingredient recovery always
  available; no cooking softlocks.
- Pies: taking pies out of the oven before they burn is the second
  authorized timed prompt; clear audio cue, adjustable window,
  burned pie is a recoverable outcome, not a fail state.
- Brewing (year-round, Winter emphasis): wines and ales with
  fermenting timers, spoken readiness, storage in camp.
- Extensive food menu is added in small verified batches, each
  with inventory crafting entries, have/need counts, spoken
  refusals, and help entries in the cooking section.
- Acceptance: full Summer gather/garden/hunt/cook route and Winter
  brew/soup/pie route completed by partner; every recipe refusal
  states what is missing; no announcement loops.
- SemVer: MINOR per batch; recipe/rule changes stated plainly.

## Phase 4 — Crafting, tools, and building depth

Depends on: Phase 1 camp, Phase 3 materials.

- Crafting remains in the inventory screen with have/need counts
  and spoken refusals. New stations only if they add a clear
  purpose and a keyboard-operable panel with the same focus rules.
- Tools and equipment progression that widens what can be gathered
  or built without gating basic survival behind reflex tests.
- Bag/backpack capacity progression for the Phase 2 hotbar: crafted
  tiers from woven basket to sturdy backpack, plus any specialized
  tag-restricted gathering bags, each with spoken added-slot count,
  contents count, equip/unequip rules, and repair/replacement that
  never deletes contents. Storage furniture (chests/baskets/trunks)
  expands shared camp storage in the same pass, with spoken slot
  counts and search/sonar names.
- Building depth: more block/material types, furniture, storage,
  lighting (torch and successors), camp layout that sonar/GPS/
  spoken map can describe: named places, waypoints, object
  tracking for placed items.
- World expansion beyond one clearing only after the partner
  completes the full current route: larger forest/lake/shore,
  named landmarks, navigation aids before raw size. Procedural
  terrain and biomes were excluded until that gate and remain
  uncertain (see Uncertain section), not scheduled content.
- Acceptance: partner builds and navigates a multi-room camp,
  finds stored items by search/sonar, and recovers from placement
  refusals; leak check flat across build/remove cycles.
- SemVer: MINOR per feature; world/save breaks stated.

## Phase 5 — Character customization and clothing

Depends on: Phase 1 shared state; partner review of identity and
description wording.

- Character customization: appearance options chosen in a linear
  keyboard menu, spoken descriptions of each option, preview by
  description rather than image-only, partner-visible result synced
  in multiplayer, saved per player.
- Clothing making: dressmaker-style sewing minigame using crafted
  hides and cloth; pick pattern parts and put them together in a
  predictable sequence; no timed stitching, no reflex-only fail;
  each step spoken, undo/recovery available, finished clothing
  wearable, stored, and described.
- Clothing function stays cozy: warmth/season expression and
  decoration before stats; any mechanical effect is announced and
  never required to survive a season the player cannot prepare for.
- Acceptance: partner creates a character and a garment blind,
  partner's clothing is correctly described to the other player,
  settings/save persistence verified.
- SemVer: MINOR. Character/save format changes stated.

## Phase 6 — Art, decoration, and soundboard

Depends on: Phase 1 camp building; Phase 5 optional.

- Art creation: sculptures and paintings placeable in homes/camp.
  Creation is step-based and keyboard-operable; every choice spoken;
  finished pieces have names/descriptions, sonar presence, and
  placement/removal like other camp objects.
- Drawing portion linked to a soundboard so the blind partner can
  make music instead; the audio can then be played back in camp.
  Soundboard uses procedural coded tones or verified human-made
  material under the media rule; recording/playback controls are
  keyboard-operable with spoken state; volume follows Effects/
  Music settings as documented.
- Decoration effects, if any, are gentle and announced; decor never
  becomes a hidden requirement for progress.
- No generated images. Visual art assets are procedural/code-drawn
  or verified human-made free stock/clipart under the media rule.
- Acceptance: partner creates, places, finds, plays, and removes a
  piece; the other player hears/sees the same result; playback
  never overlaps speech uncontrollably.
- SemVer: MINOR.

## Phase 7 — Handbook, tutorials, and settings completion

Depends on: features existing to document; searchable navigation
from Phase 0.6.

- Handbook (when added): searchable, linear, selected-entry speech,
  entries grouped by system, opened from help without losing prior
  panel/entry. Handbook text matches actual bindings and rules.
- Tutorials inside their relevant sections, not only a separate
  tutorial list: cooking tutorial at the campfire, sewing tutorial
  in clothing, building tutorial in inventory/camp, settings
  tutorials in Options. Free UX/UI tutorials for settings.
- Settings completion: separate volume sliders and mute per audio
  bus (Master/Universal, Music, Ping, Effects, Speech separate),
  screen-reader-related toggle only if Phase 0.3 establishes one,
  captions for meaningful audio events, text size, inventory scale
  (slot/icon size independent from text size, combined-fit checked
  at 160% text), hotbar keybinds, key rebinding
  with profiles, fullscreen/vsync, reduce motion, settings saved
  to disk and restored on launch. Every setting speaks name and
  value on focus and adjustment.
- Typical blind-gaming keybind preset only as partner-created or
  explicitly requested content (Phase 0.1 slot), never assumed.
- Acceptance: partner finds a setting and a handbook entry by
  search and by linear navigation; tutorial completion is possible
  blind; settings persist across relaunch and update.
- SemVer: MINOR for new capability; documentation-only corrections
  may ride a PATCH release.

## Phase 8 — Stability, content tools, and 1.0.0 readiness

Depends on: Phases 1-7 scope decisions by user and partner.

- Long-session, disconnect/reconnect, save-migration, and
  update-path hardening; crash log remains action names only, no
  chat text, PINs, or addresses.
- Content/mod support only if grounded in an explicit user/partner
  decision: documented data formats for items/recipes/help text,
  validation with specific spoken errors, no arbitrary code
  execution from shared content, partner-created content enters
  through the review process above. A Mod Maker was excluded from
  the slice and is not scheduled without that decision.
- Space test version parity decision: either maintain keybind and
  feature parity or label divergence plainly; parity gaps are
  documented, never silent.
- 1.0.0 gate: public contract stable (save/settings/keybind
  formats, network protocol and PIN joining, updater manifest and
  stable asset names, documented keyboard/accessibility behavior,
  documented game rules), partner playtest passed, Windows and
  screen-reader verification recorded, release contents immutable
  from then on under SemVer major/minor/patch rules.
- Acceptance: two consecutive feature releases with no contract
  break, partner confirmation that accessibility has not regressed,
  user visual-comfort confirmation.

## Uncertain / future ideas — not scheduled

These are recorded so they are not lost, and are not commitments.
Each needs an explicit user/partner decision, an accessibility
design, and a SemVer classification before entering a phase:

- Procedural terrain, biomes, larger world generation.
- Knapping, clayforming, smithing, chiseling (excluded from the
  slice; clay pot sculpting was noted as "comes later" for the pot).
- Armor, races, classes, magic, dragons (excluded from the slice).
- Mod Maker / user content tools (see Phase 8 condition).
- Separate-network online play through rendezvous/relay service,
  port forwarding guidance, or VPN documentation.
- Android/TalkBack version (disregarded for LakeSong 2026-12-14).
- Screen-reader-first mode replacing built-in speech (reference
  preference; current choice is built-in speech only).
- Speech voice selection returning in any form (removed after
  freeze/memory report; needs verified repair and partner approval).
- Hydration/thirst/drinking: not authorized; do not implement.
- Any win condition, score, or fail state: ruled out.
- Dates for LakeSong phases: none set. Phase order is by
  dependency and gates, not calendar.

## Release checklist for every roadmap item

1. Partner/conflict check; new branch from latest main.
2. Named dated backup with contents evidence before editing.
3. Separate Godot nodes for new/changed menus, assets, scripts.
4. Accessibility design stated before implementation: spoken
   names/values, focus route, Escape/H scope, audio cues, text
   scaling, search entry where relevant, tutorial/help entry.
5. Import and script checks exit 0.
6. Self-test with first/second-action and refusal coverage for the
   new route; exact pass/fail counts reported.
7. Mandatory memory-leak check: orphan nodes, object counts,
   memory before/after rebuild cycles, measurement limits stated.
8. Localhost multiplayer host/client check where shared state
   changes; in-person LAN claims only from in-person tests.
9. Rendered screenshots inspected for visual comfort and text fit.
10. Windows export exit 0; exact updater payload bytes in exe;
    packages and SHA256SUMS verified; extracted source alone
    imports and passes self-test.
11. What's New and plain-text changelog entries in plain language;
    unknown previous version lists the full changelog.
12. Publish only after all tests pass: pull request merge, tag
    vMAJOR.MINOR.PATCH, title LakeSong vMAJOR.MINOR.PATCH, manually
    Latest, extra information in optional description, nine stable
    assets, digests verified, unused browser tabs closed.
13. Windows and partner verification recorded separately from
    sandbox evidence; unverified areas stated plainly.
