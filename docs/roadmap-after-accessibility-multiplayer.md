# LakeSong roadmap

## Introduction: planned changes and requirements

LakeSong grows from the current clearing slice into eventual
multiplayer cozy survival, inspired by Lantern Hollow and carrying
Voix du Lac design intent forward without copying its code. Both
were earlier planned projects that never came to fruition: Lantern
Hollow was a cozy accessible survival game for shared blind/visual
play, with seasonal foraging, hunting, cooking, brewing, and camp
life; Voix du Lac was a local-AI attempt at a blind-native voxel
survival sandbox in the spirit of Vintage Story and Minecraft,
playable without a mouse through speech, sonar, and voiced GPS,
with shaping, seasons, biomes, character creation, magic, dragons,
and a Mod Maker, stopped after its copies proved unbuildable.

Planned work, in order: reliable groundwork, menus, speech, AccessKit/screen
readers, LAN/PIN multiplayer, and partner playtest; shared camp,
building, chat, presence, and save hardening; synced seasons,
individual/shared inventories, hotbar/bags, and craftable chests;
foraging, gardening, hunting, cooking, and brewing; procedural
terrain, biomes, large world generation, mining depth, and
ore/smithing chains; exact Vintage Story-style microvoxel chiseling,
knapping, clayforming, smelting, and blacksmithing with Knapster
ease; races, classes, gifts/burdens, clothing pattern cutting,
armor, and inspect descriptions; art, decoration, and a
chiseling-linked soundboard; creatures, mobs/combat, magic, dragons,
and nomad life; searchable handbook/tutorials and completed
settings; stability, Mod Maker/mod packs, and 1.0.0 readiness; and
only after everything else, polished cozy dark academia/cottagecore/
Vintage Story aesthetics as the absolute last addition.

Requirements for every change: groundwork and basic functionality
first; systems enter by operation, interaction, and dependency;
partner accessibility/ease fixes take priority; no feature ships
unless the blind partner can find, operate, and understand it under
partner-defined accessibility parameters, without a mouse or full
screen text read aloud. Eventual systems remain committed unless the
partner deems one too finicky to be accessible. Shaping and pattern
cutting must work for blind and sighted players with no menus or
complicated button combinations; richer sighted layouts never degrade
the keyboard/speech route. No aesthetic polish before functional,
accessibility, and system work is complete; visual comfort and
readability remain acceptance gates throughout. Protect RAM/storage,
preserve partner work, verify with exact tests and Windows/partner
gates, and state unverified areas plainly. SemVer applies
throughout: PATCH for repairs, MINOR for new backward-compatible
capability, and MAJOR after 1.0.0 for incompatible public-contract
changes.

Planning document, updated 2026-12-15. Nothing here is implemented,
committed, or published by this document.

LakeSong is a temporary working title for a Godot 4 voxel survival
game inspired by Lantern Hollow's cozy shared blind/visual direction
(Lantern Hollow dates are not LakeSong deadlines). The current build
is a small two-person clearing slice; eventual scope is multiplayer,
not limited to two players (2026-12-15). Voix du Lac is a separate
stopped project: its design intent transfers as eventual systems
below; its code is not copied or resumed.

Baseline: v0.9.5 Build 16 published Latest 2026-12-15 (self-test
378/0, leak orphans 0; Windows gate passed). It repaired the v0.9.4
fresh-folder startup freeze (Godot Windows SAPI voice enumeration on
the main thread) by isolating Windows speech in a bounded helper.
Still unverified: AccessKit/NVDA/JAWS/Narrator, partner playtest,
in-person LAN, long-session RAM/exit. No blind-playability claim
until the partner playtests.

## Priority order (2026-12-15)

1. **Groundwork first:** basic functionality and menus — open,
   navigate, play, save, exit, update reliably — before new content.
2. **Then systems by operation and interaction** (map below), each
   entering only when its dependencies work and are verified.
3. Partner accessibility/ease fixes slot in at the top of the active
   phase, never behind new content.
4. **Eventual scope is committed:** every Voix du Lac-derived system
   below, including nomad systems, is specifically wanted. The only
   standing exception is the **partner finicky veto** — dropped,
   simplified, or deferred only if the partner deems it too finicky
   to be accessible. Implementation difficulty decides order, never
   inclusion.
5. **Non-negotiable eventual** (user: "I will not budge on this"):
   procedural terrain, biomes, large world generation, mining depth,
   ore/smithing chains; armor, races, classes, gifts/burdens, magic,
   dragons, mobs/combat. Subject only to the finicky veto and the
   accessibility gate.
6. **Aesthetics last:** polished cozy dark academia/cottagecore/
   Vintage Story aesthetics are the absolute last addition, after
   every functional, accessibility, and system phase. Visual comfort
   and readability are not deferred with polish; both gate every phase.

## Phase 0 — Groundwork gates

Nothing later ships until these pass. Repairs are PATCH; genuinely
new backward-compatible capability is MINOR.

### 0.0 Basic functionality and menus (first priority)

- Reliable open/close by keyboard, focus preserved; no freeze,
  immovable window, or lingering process on open, Options return, or
  exit. (v0.9.4 freeze repaired in v0.9.5; long-session RAM/exit and
  partner verification still gate new content.)
- Core loop end to end: New/Join Game, Options, Help (H), Exit;
  movement/turning, faced-object speech, gather, inventory crafting,
  campfire/pot/jug cooking, eat, place/remove blocks, chat,
  announcement log, save/exit, continue/rejoin, Check for Updates.
- Menu rules, RAM/storage bounds, and retention pruning hold
  everywhere. Acceptance: user Windows open/menu/exit cycles plus
  partner route (0.2); sandbox evidence alone never closes 0.0.

### 0.1 Partner fixes

Partner accessibility/ease uploads are reviewed first, preserved,
integrated before conflicting work; never overwritten. The typical
blind-gaming keybind preset is the partner's plan — not implemented
or assumed; it enters only as partner content or explicit request.
Partner stopped LakeSong changes for now (2026-12-14, Godot
accessibility frustration); scheduling must not assume partner
labor. Acceptance per change: backup, conflict check, self-test,
leak check, rendered check where visual, plain What's New; partner
judgment recorded as partner judgment.

### 0.2 Partner playtest

Full route, visuals disabled where practical: launch, menus, options,
keybinds, help, host/join, movement, sonar, GPS, spoken map, gather,
craft, cook, eat, blocks, chat, log, save/exit, rejoin, updates.
Cognitive-load check: steps, verbosity, overlap, recovery from wrong
menu/PIN, cancel join, dry pot, occupied cell, full jug. Acceptance:
route completed without mouse recovery or all-text reading; defects
become Phase 0 repairs before new content.

### 0.3 AccessKit and screen readers

Verify exported Windows build with NVDA, JAWS, Narrator: names,
roles, values, states, live regions, focus order, modal entry/exit,
slider speech, form errors. Document built-in speech vs running
screen reader interaction; built-in speech only remains the default
unless user and partner revisit it. Updater: native controls,
progress name/role/value, sparse milestones, keyboard operation,
Godot-files prompt-first, minimize/restore/maximize, visible launch.
No WCAG certification claimed.

### 0.4 LAN, PIN, multiplayer

In-person test, one instance per computer (never two on the user's):
discovery, PIN join, wrong-PIN rejection, Join by Address fallback,
cancel by button/Escape, Firewall private-network allowance (UDP
47771, TCP 47770). Host-authoritative shared state; disconnect,
rejoin, host save/continue. Eventual player count rises as its own
gated step (RAM/storage, announcement load); identity/inventory/
chat/presence design must not hard-code two players. Separate-network
PIN play needs relay/port-forwarding/VPN — separate decision, not
claimed. Acceptance: join succeeds and fails safely; state in sync;
no stuck connecting screen.

### 0.5 Speech, audio, settings, Windows

Audibility: speech, Test speech/sound/ping/music, bus controls,
boiling speedup, sonar, beacon, footsteps, proximity cues.
Persistence: speech, buses, text size, camera motion,
brightness/saturation/FOV, keybinds/profiles, announcement amount;
invalid values sanitize. Windows RAM, long-session stability, exit,
updater retry/cancel, integrity repair, Godot source skip/repair,
previous-version changelog. Acceptance: user Windows test plus
partner report; sandbox results never presented as Windows evidence.

### 0.6 Searchable navigation

Only after 0.1–0.5 pass: text-search inventory, settings, handbook,
help. Predictable linear results, selected-item speech, Escape
restores prior panel/entry, no all-results reading, works at 160%.
MINOR.

## Phase 1 — Shared camp foundation

Depends on Phase 0.

- Shared camp and shared inventory core loop; synced seasons/timers
  when seasons arrive.
- Building beyond wood/stone: floors, walls, roof, door/opening,
  storage, work surfaces; inventory-crafted, removable with return,
  collision/depenetration, faced-object speech and sonar names,
  keyboard placement with spoken cell/direction/refusals.
- Chat: history review entry by entry, announcements without
  flooding, typing never triggers game keys, Escape restores focus.
- Presence: beacon toggle, direction readout, sonar names players
  first, join/leave announcements, independent action while others
  are in menus; assumes eventual multiplayer counts.
- Save hardening: versioned format, migration, damaged-save recovery
  without softlock, host save/quit/rejoin/continue.
- Acceptance: all players build, store, chat, find each other,
  recover from mistakes; partner completes camp tasks blind. MINOR
  per feature; save breaks stated (MAJOR after 1.0.0 if incompatible).

## Phase 2 — Seasons and the yearly loop

Depends on Phase 1.

- Summer/Winter, synced for all players, spoken season/time,
  seasonal change not color-only. Summer: foraging, gardening,
  hunting. Winter: brewing, soups, pies; no foraging/gardening.
  Year-round: cooking, hunting, brewing. Winter feasts: shared
  moments, not a win condition, no score/fail. Scarcity gentle and
  recoverable; no hydration; no plant life besides pines.
- Acceptance: season syncs, availability announced before refusal,
  winter completable from stored goods, partner plans by
  speech/sonar/GPS alone. MINOR; season rules enter the public
  contract once shipped.

### Individual inventories + shared camp storage

Phase 1's shared pool splits into (a) personal inventory per player
and (b) shared camp storage; later "shared inventory" means shared
camp storage unless personal is named.

- Personal: carried, available away from camp, persistent across
  disconnect/rejoin/save/load, keyed by player identity (eventual
  multiplayer, not host/partner pair). Gathered/crafted items go to
  the actor's personal inventory by default.
- Shared camp storage: common stockpile for winter, feasts, building;
  accessed at camp storage, not remotely. Individual craftable
  chests are separate containers, each with its own contents, placed
  and named in the world; chest contents are shared data —
  host-authoritative and synced so every player sees and transacts
  the same contents, never per-player copies.
- Transfers at camp storage, any player, by one/stack/all of a type;
  item, amount, source, destination stated (confirmation where amount
  ≠ 1), result announced once, refusals exact and change nothing.
  Capacity from hotbar/bags below; no weight limit assumed; capacity
  refusals state remaining space. World drops, if added, state owner
  and pickup result.
- Crafting in inventory with labelled Personal/Shared sections;
  have/need spoken per source and combined. Personal ingredients
  first; shared used only when explicitly enabled, confirmation
  naming amounts per source. Output to actor's personal inventory.
- Host-authoritative atomic transactions with unique request IDs for
  gather/craft/deposit/withdraw/consume/place/remove: no duplication
  or loss on retry, disconnect mid-transfer leaves the item in
  exactly one place, simultaneous last-unit attempts have exactly
  one winner plus spoken refusal and refreshed counts, rejoin sends
  a full snapshot before play.
- Accessibility: separate linear sections, spoken headings and
  owner/location, selected-item speech only, focus kept on the same
  or nearest entry after transfer, Escape restores focus, 80–160%
  text. Search (0.6) filters personal/shared/both, results state
  location.
- Migration: save version increments; Phase 1 shared stock becomes
  shared camp storage unchanged, personal inventories start empty,
  nothing divided/duplicated/deleted. Tested from oldest, current,
  and damaged saves; failed migration leaves the original untouched
  with a stated recovery route.
- Acceptance: correct personal gathering; transfers both directions
  by one/stack/all; crafting source/output correct; last-unit race
  one winner; disconnect/rejoin lossless; migrated stock intact;
  each crafted chest keeps separate contents, shared and synced for
  all players; partner completes transfer/crafting blind. MINOR,
  save/protocol changes stated (MAJOR after 1.0.0 if incompatible).

### Hotbar and adjustable inventory scale

Adapted from Vintage Story (10-slot hotbar, keys 1–0, four bag slots,
capacity bags, GUI scale), not copied — no VS assets/text/recipes/
progression. Sources: [Starter Guide](https://wiki.vintagestory.at/Starter_Guide),
[Bag](https://wiki.vintagestory.at/Bag),
[Accessibility](https://wiki.vintagestory.at/Accessibility/it).
Ships with Phase 2 inventories; bag tiers deepen in Phase 4; UI
scale completed in Phase 8 settings.

- Structure: personal 10-slot hotbar (1–9, 0; rebindable as one
  group), off-hand slot only with a clear use (torch/lantern), four
  bag slots. Hotbar is personal; shared storage has none. Selected
  slot is the held item for place/eat/use/tool — explicit spoken
  selection, never implicit first-match.
- Operation: number keys select; prev/next cycle with wraparound;
  spoken review one slot at a time on request; inventory commands
  assign/swap/clear/equip with focus preserved and results announced
  once. Mouse drag-and-drop may exist, never as the only route.
- Speech: "Hotbar 3: wooden block, 12." / "Hotbar 4: empty." Bags
  announce name, slots added, contents count. Verbosity may shorten;
  slot identity never visual-only.
- Stacks: one per slot, per-type limits in help/handbook. Fill order:
  selected matching stack, other matching stacks, empty hotbar, bag
  slots, then spoken full refusal leaving the world item in place.
  Tools/bags/clothing/art do not stack unless stated. Split/merge by
  one/half/stack/all, keyboard-operable.
- Capacity scale: base 10 slots; crafted bags in four bag slots add
  tiers (woven basket → sack → leather backpack → sturdy backpack,
  possibly tag-restricted specialist bags). Non-empty bag removal
  keeps contents inside; only empty bags in ordinary slots; no
  bag-in-bag. Early play constrained, never softlocked: shared camp
  storage always available at camp.
- UI scale: "Inventory scale" slider for slot/icon/number size,
  independent of 80–160% text, combined-fit checked so max scale +
  160% text never clips or traps focus; spoken name/value, persisted
  per player, sanitized, resettable.
- Personal/shared: deposit frees the slot (announced); withdrawal
  fills by fill order and refuses atomically unless "take what fits"
  is explicitly chosen with fitted amount announced. Crafting counts
  hotbar+bags as personal; shared remains explicit opt-in.
- Sync/save: host-authoritative slot state for every player, atomic
  moves with request IDs, one-winner conflicts, partner-visible held
  item without announcement flooding, rejoin restores order/
  selection/bags. Migration: shared stock unchanged, personal items
  fill hotbar in stable order, overflow stays in shared storage,
  selection defaults slot 1, no invented bags, inventory scale
  defaults 100%, failed migration leaves original untouched.
- Acceptance: partner selects by number and cycling, hears
  item/amount/empty, assigns/swaps blind, equips each bag tier,
  full-refusal without loss, deposit/withdraw slot results, min/max
  scale at 160% text without clipping, rejoin preserves state, leak
  flat across equip/split/merge cycles. MINOR; slot/stack/fill-order
  changes after 1.0.0 are contract changes.
- Sighted players may get richer visual menus and layouts, but
  sighted accessibility is secondary to, or at most equal with,
  blind access: visual layouts never degrade, delay, or replace the
  keyboard/speech route, and no information or action is visual-only.

## Phase 3 — Food: foraging, gardening, hunting, cooking, brewing

Depends on Phase 2; builds on campfire/pot/jug.

- Foraging (Summer): plants, berries, mushrooms beyond puffball;
  faced-object speech, sonar categories, regrowth on request, safe
  gathering under rapid repeat/last-node.
- Gardening (Summer): plant, water by jug, spoken growth stages,
  harvest to inventory; beds are separate sonar-named assets.
- Hunting (year-round): quarry is audible (direction/distance/state)
  unless it leaves the chunk around the player. Exact capture
  mechanic is undecided and partner-gated; no Bop-it-style reflex
  prompt is implied. Any timed element is only the authorized
  hunting timed prompt, adjustable and recoverable, never
  reflex-only failure and never blocking food progress.
- Cooking (year-round): soups, pies, extensive menu in small verified
  batches; ingredient-tag recipe slots; sparse speech (start,
  halfway, ready); boiling audio speeds near completion, stops on
  complete/cancel; dry-pot/wrong-ingredient recovery, no softlocks.
  Oven-pie removal is the second authorized timed prompt; burned pie
  recoverable.
- Brewing (year-round, Winter emphasis): wines/ales, ferment timers,
  spoken readiness, camp storage.
- Acceptance: partner completes Summer gather/garden/hunt/cook and
  Winter brew/soup/pie routes; refusals state what is missing; no
  announcement loops. MINOR per batch.

## Phase 4 — Crafting, shaping, metallurgy, world, building

Depends on Phase 1 camp, Phase 3 materials. Order by operation:
inventory crafting, world supplying materials, shaping working them,
metallurgy completing them.

- Crafting in inventory, have/need counts, spoken refusals. New
  stations only with clear purpose and same focus rules.
- Tools/equipment widen gathering/building without reflex gates.
  Bag/backpack tiers and storage furniture (spoken slot counts,
  search/sonar names, repair never deletes contents).
- Building depth: materials, furniture, storage, lighting, named
  places/waypoints/object tracking describable by sonar/GPS/map.
- Acceptance: partner builds/navigates a multi-room camp or house, finds
  stored items by search/sonar, recovers from placement refusals;
  leak flat across build/remove. MINOR per feature; breaks stated.

### Procedural world, biomes, mining depth (non-negotiable)

Navigation aids before raw size; expansion beyond one clearing only
after the partner completes the full current route.

- Seeded procedural terrain, large world generation, named
  landmarks; chunk/streaming bounded by RAM/storage rules — world
  size never grows memory/save without bound.
- Biomes by temperature/rainfall (tundra, taiga, temperate forest,
  meadow, steppe, savanna, rainforest, semidesert, desert or
  equivalents) with matching flora/fauna/materials; biome spoken on
  status/inspect, announced on entry, never color-only. Four
  seasons/weather/temperature/wetness deepen Phase 2's loop; spoken
  on request, announced on change.
- Mining depth: underground ore veins (copper/tin/iron-style,
  LakeSong tuning), surface ore stones, lakebed clay, flint from
  stone, prospecting readout, spoken depth/direction home. Ore →
  metallurgy, clay → clayforming, flint → knapping.
- Acceptance: partner travels between named places, identifies
  biome/depth by speech/sonar, prospects and mines ore/clay/flint,
  returns to camp blind; RAM/leak flat across chunk cycles.

### Shaping framework: knapping, clayforming, chiseling, smithing

One shared voxel-grid framework, four materials. Depends on inventory
hub, inspect, gathered/mined materials.

- Eventual target is exact Vintage Story microvoxel-style shaping
  (2026-12-15): knapping flint tool heads with protected shape
  voxels; clayforming bowls/jugs/pots, then firing; chiseling blocks
  as microvoxels (remove/add/plane, brushes, rotate/flip, copy/paste
  designs, undo, saved named designs); smithing ingots on an anvil
  into heads/parts. Combined with Knapster ease: auto-knap/
  instant-completion assist, spoken and toggleable.
- Operation: blind and sighted accessible, **no menus, no
  complicated button combinations** — direct grid operation,
  single-purpose keys, spoken cursor/layer/material/remaining
  excess, row-by-row pattern reading on request, undo recovery.
  Visual mode edits the same grid; never a separate mouse-only route.
- Outputs feed the hub: hafted tools, pottery, chiseled building/art
  blocks, smithing parts. Host-validated; shaped state saved.
- Acceptance: partner knaps, clayforms, chisels, smiths chosen
  recipes blind with and without assist, inspects results, recovers
  from wrong removal; sighted route identical.

### Metallurgy: smelting/blacksmithing chain

Depends on mining, fire/charcoal, shaping. Ore → smelt to ingots
(campfire first, furnace/crucible later) → charcoal, alloying →
smith tool heads, armor pieces, hardware → haft/assemble in
inventory → repair/recycle without item loss. Heat stages spoken and
sounded; missed cooling window recoverable by reheating, never
reflex-only failure. Acceptance: partner runs ore-to-tool and
ore-to-armor chains blind with spoken fuel/ore/heat refusals; atomic
multiplayer transactions; leak flat.

## Phase 5 — Character, races, classes, clothing, armor, inspect

Depends on Phase 1, Phase 4 shaping/metallurgy; partner review of
identity/description wording. Armor, races, classes, gifts/burdens
non-negotiable.

- Customization: linear keyboard menu, spoken option descriptions,
  preview by description, synced appearance, saved per identity;
  creation on first world entry, reopenable later, persists on rejoin.
- Races: gift/drawback bundles with real effects (frame, senses,
  speed, mining, health or equivalents), fully described before
  choosing, effects announced where they change outcomes; no trap
  choices. Classes: trait + starting-gear bundles (wanderer, hunter,
  blacksmith, farmer, fisher, tailor, beastmaster, knight, essence
  mage or equivalents) plus elemental affinity for Phase 7 magic.
  Class list, traits, and starting gear are modifiable by the user
  and the partner; changes are documented and described before
  choosing.
  Class gates nothing basic. Gifts/burdens: described trait picks
  with real effects, documented change routes, burdens recoverable
  and never softlocking core loops.
- Clothing on the shaping framework: pattern cutting is the same
  grid operation as knapping/clayforming — cut cloth/leather into
  panels, offcuts return as scraps, sew in inventory crafting.
  Dressmaker-style options (necklines, sleeve/skirt/pant lengths,
  collars, cuffs, pockets) plus material, dye, trim, perk give
  extreme customization/personalization. No timed stitching, no
  reflex fail, no menus/complicated combos in cutting; steps spoken,
  undo available. Wardrobe: wear/remove per slot, repair, dye, outfit
  sets; synced appearance. Function: warmth/expression/decoration
  before stats; mechanical effects announced, never required to
  survive an unpreparable season.
- Armor: layered cloth gambeson, hide, hardened leather, metal from
  metallurgy; documented slots, pattern panels + smithed parts,
  protection and absorbed hits announced, wear/repair with warning
  and recovery, never silent deletion.
- Inspect: dedicated operation describing self, faced player/
  creature, garment, armor, chiseled block, item, structure —
  identity, material, pattern, condition, contents, state — at
  player-controlled verbosity. Inspect is how customization is
  perceived without sight; ships with clothing patterns at latest,
  and every later describable system adds inspect text in the same
  change.
- Material sources (no material comes from a menu alone; every
  recipe states its source in help/handbook): plant fiber, dyes, and
  herbs from Summer foraging and gardening/farming; hides, wool,
  bone, and antler from hunting and creature drops; wood and stone
  from gathering; clay from lakebeds and mining depth, worked by
  clayforming; flint from stone and mining, worked by knapping; ore
  from prospecting/mining, smelted and smithed through metallurgy;
  charcoal from wood and charcoal piles; gems, rare cloth, and
  out-of-biome goods from trading. Shaping and metallurgy transform
  gathered materials; they do not create them. Class starting gear
  is the stated exception. Seasonal scarcity applies: winter
  crafting draws on stored, hunted, mined, or traded stock.
- Acceptance: partner creates character (race/class/gifts/burdens),
  cuts/sews customized garment, equips clothing/armor, inspects
  self/player/garment correctly, persistence verified. MINOR;
  character/save changes stated.


## Phase 6 — Art, decoration, soundboard

Depends on Phase 1 building; Phase 5 optional. Sculptures/paintings
placeable in camp: step-based keyboard creation, every choice spoken,
named/described pieces with sonar presence and placement/removal.
Chiseling is linked to a soundboard, like wind chimes, so the blind
partner can make music from chiseled pieces; camp playback,
procedural/verified human-made audio only, spoken
recording/playback state, documented bus volumes, never overlapping
speech uncontrollably. Decor effects gentle and announced, never a
hidden progress requirement. No generated images. Acceptance:
partner creates, places, finds, plays, removes a piece; others
perceive the same result. MINOR.

## Phase 7 — Creatures, combat, magic, dragons, nomad life

Depends on Phase 4 world/metallurgy, Phase 5 character/armor/inspect,
Phase 2 seasons/inventory. Mobs/combat, magic, dragons
non-negotiable; nomad explicitly included. Order by operation:
creatures in biomes → combat with armor/weapons → magic from
world/creature sources → dragons needing biomes/bonding → nomad life
needing camp/storage and a world worth travelling.

### Creatures, mobs, combat

Biome creatures (prey, predators, megafauna or equivalents) with
sonar presence, directional audio, inspect text, spoken state (calm,
fleeing, hostile, wounded) before contact; Phase 3 hunting is the
gentle starting form. Hostile mobs/combat with crafted weapons/armor:
target identity/direction/distance/health spoken and sounded, hits
announce source and armor absorption, adjustable timing, retreat
always possible, defeat recoverable (faint/wake, documented inventory
consequences) — never hard fail or win/lose. Drops feed cooking,
clothing, shaping, magic. Acceptance: partner detects, inspects,
fights or avoids blind, hears absorption, recovers from defeat;
host-authoritative creature state.

### Magic

Essence from world sources (glowing plants, nexuses, defeated
creatures, rituals or equivalents); spell learning (cipher/grimoire/
spellbook); elemental affinities/gifts growing with use; spells for
movement, gathering, defense, combat. Spoken name/cost/target/result,
single-purpose keys, no complicated combinations, visuals never
carrying information speech/sound lack. Acceptance: partner gathers
essence, learns/casts blind, hears refusals; others perceive the
same effect.

### Dragons

Breeds nesting in home biomes, guarded eggs; hatching, feeding/
bonding, calling, saddling, riding/flight, hauling gear (barding,
pillion, packs, collars or equivalents). State (hunger, bond, health,
location) spoken/inspectable; flight navigation by sonar/GPS/beacon,
never visual-only steering; wild dragons are danger to respect, not
required kills. Acceptance: partner finds nest by sonar/GPS, hatches
and bonds, calls, rides, lands at a named place blind; ownership/
state sync verified.

### Nomad systems (explicitly included, 2026-12-15)

Pack the whole camp into a tentbag and move: tent kits pitched/struck
by keyboard with spoken placement/refusals, bedroll respawn, backpack
and hitchable cart hauling with spoken contents/capacity, companion
signalling (flute or equivalent, with direction), trail food
(pemmican, salt, preserved stores), charcoal piles, swidden farming
(burn rich, crop until fertility fades, fallow to recover, move on).
Nomad and settled play both first-class: rooms (house/cellar/
greenhouse scoring), storage, and camp systems keep working fixed;
nomad tradeoffs announced in inspect/help before choosing. Acceptance:
partner packs camp, travels to a new biome, pitches tent, sets
respawn, farms swidden, moves on blind; contents survive rejoin.

SemVer: MINOR per system; rules enter the public contract once shipped.

## Phase 8 — Handbook, tutorials, settings completion

Depends on features existing; searchable navigation (0.6). Handbook:
searchable, linear, selected-entry speech, grouped by system, opened
from help without losing panel/entry, text matching actual bindings/
rules, entries generated from game data where practical. Tutorials
inside relevant sections (cooking at campfire, sewing in clothing,
building in inventory/camp, settings in Options; free UX/UI settings
tutorials). Settings completion: per-bus sliders/mute, screen-reader
toggle only if 0.3 establishes one, captions for meaningful audio,
text size, inventory scale (combined-fit at 160%), hotbar keybinds,
rebinding with profiles, fullscreen/vsync, reduce motion, persisted
and restored; every setting speaks name/value. Keybind preset only as
partner-created/explicitly requested content. Acceptance: partner
finds setting/handbook entry by search and linear navigation,
completes a tutorial blind, settings persist across relaunch/update.
MINOR; documentation-only fixes may ride PATCH.

## Phase 9 — Stability, Mod Maker, 1.0.0 readiness

Depends on Phases 1–8. Long-session, disconnect/reconnect,
save-migration, update-path hardening; crash log action names only
(no chat, PINs, addresses). **Mod Maker** (eventual, 2026-12-15):
form-based creation of status effects, items, clothing, blocks,
crafting/cooking recipes, shaping patterns (knapping, clayforming,
smithing, pattern cutting), and mobs; spoken alt text, documented
formats, validation with specific spoken errors, no arbitrary code
execution, packs as files, host auto-transfer without overwriting
different same-name packs, partner content via review process.
Space test version parity: maintain or label divergence plainly,
never silent. 1.0.0 gate: stable public contract, partner playtest
passed, Windows/screen-reader verification recorded. Acceptance: two
consecutive feature releases without contract break, partner confirms
no accessibility regression, user visual-comfort confirmation.

## Phase 10 — Aesthetic polish (absolute last)

Depends on Phases 0–9 complete. Only then: polished cozy dark
academia/cottagecore/Vintage Story aesthetics across world, menus,
lighting, materials, decoration, and presentation. No aesthetic
polish is scheduled, substituted, or used to close earlier work
before functional, accessibility, and system requirements pass.
Visual comfort and readability remain gates in every earlier phase
and are rechecked here; polish must not reduce contrast, text fit,
focus visibility, speech/sonar clarity, RAM/storage bounds, or
partner-defined accessibility. Acceptance: partner route and user
visual-comfort/readability checks pass with polish enabled. MINOR
for new backward-compatible presentation capability; PATCH for
presentation repairs; MAJOR only for an incompatible public-contract
change after 1.0.0.

## Partner-created content: slots and review

Partner creations are not invented here. Slots: accessibility/ease
fixes (0.1, highest), keybind preset/control schemes, audio cues,
sonar/GPS/map, speech wording, menu/help/handbook/tutorial text,
gameplay systems/items/recipes/world content, code/scenes/assets/
docs the partner uploads — including this roadmap document itself,
whose partner edits enter through the same review process.

Review, every item: (1) conflict check, stop on conflict; (2) named
dated backup with evidence; (3) read as submitted, preserve intent,
never silently rewrite partner accessibility decisions; (4) integrate
on a branch from latest main, separate nodes; (5) import, script,
self-test, leak check, localhost multiplayer where state changes,
rendered screenshots where visual, extracted-source check; (6)
partner playtest for accessibility changes, user visual-comfort check
for visual changes; (7) plain What's New/changelog (Added/Improved/
Removed/Fixed/Restored), partner credited with agreement; (8) publish
only after all tests pass, SemVer by change type.

## Rules for every phase

- **Accessibility gate:** no feature ships if the blind partner
  cannot find, operate, and understand it without a mouse and without
  full screen text read aloud — or by whatever other parameters the
  partner includes (steps, key combinations, speech volume, timing,
  spatial load, any dimension the partner names). Partner parameters
  are binding, not advisory. Finicky vetoes are recorded with the
  partner's reason, never inferred from silence.
- **Speech:** selected item plus player-triggered/event announcements
  only; never all screen text. Repeat (L), announcement log (J),
  Speech On/Off, Stop speech (K, rebindable). Default system voice;
  Speech Voice/voice enumeration returns only after verified repair
  plus partner approval.
- **Keyboard:** predictable linear menus, visible focus, no
  skipping/dropping/resetting focus, rapid Enter never deselects.
  Escape closes one menu level (Save/Exit pause in game); H only
  toggles help; one purpose per key; help matches bindings. Text
  wraps/scrolls at 80–160% without horizontal runoff.
- **Every control/object:** AccessKit name/description, spoken
  name/value/state, redundant sound + text + visual feedback, spoken
  refusal reasons, help entry, save/sync behavior — in the same
  change, never later.
- **Audio/media:** Universal/Music/Ping/Effects sliders and toggles,
  Speech separate. Procedural coded tones exempt from the human-made
  rule; recorded audio/music and images must be verified human-made
  unless the user expressly says "generate". No generated media
  without express consent.
- **Timed reflex prompts only** where authorized: pies out of the
  oven, hunting. Hunting's exact mechanic is undecided/partner-gated
  (Phase 3); no Bop-it-style prompt is implied. No timed stitching
  or reflex-only failure elsewhere; timing pauseable/adjustable. No
  win conditions (winter feasts are shared moments); no hydration
  system.
- **Crafting** stays in the inventory screen; recipes define slots
  matching ingredient tags; recipes carry no tags.
- **Architecture:** separate Godot nodes/scripts/scenes for
  menus/assets/systems; no monolithic main. Shared-state design must
  not hard-code exactly two players.
- **Aesthetics last:** polished cozy dark academia/cottagecore/
  Vintage Story aesthetics enter only in Phase 10, after everything
  else. Functional clarity, visual comfort, and readability gate
  every phase and are never postponed as polish.
- **Collaboration:** partner/conflict check before editing or
  publishing; preserve partner fixes; stop on conflict. Branch + PR
  merge after all tests including leak check; direct commit to main
  for simple updates with no partner changes (2026-12-14). Tag and
  release from main, manually Latest, nine stable assets.
- **Verification honesty:** distinguish code presence, parsing,
  headless tests, rendered checks, exported build, Windows testing,
  partner playtest. Named dated backup before editing. RAM/storage
  protection is a top priority: bounded logs/backups, flat leak
  check, continued growth blocks publication. Visual comfort and
  readability are acceptance criteria in every phase.
- **SemVer 2.0.0** for new releases; calendar releases unchanged.
  0.y.z: MINOR features, PATCH fixes, breaks stated in description.
  1.0.0 only when the public contract (save/settings/keybind formats,
  network protocol/PIN, updater manifest/asset names, documented
  keyboard/accessibility behavior and game rules) is stable and
  depended on; then MAJOR/MINOR/PATCH by compatibility. Released
  contents never modified; deprecate in MINOR before removal.

## System interaction map

| System | Operates on | Feeds into | Depends on |
| --- | --- | --- | --- |
| Menus/focus/speech | Panels, controls | All actions, announcements | Stability, settings |
| Settings/keybinds | Speech, audio, text, keys | Menus, movement, help | Persistence format |
| Movement/camera/collision | World geometry | Gather, build, hunt, sonar targets | World, input |
| Sonar/GPS/map/beacon/inspect | Objects, players, creatures | Navigation, descriptions | World state, sync |
| Gathering/world nodes | Faced objects, tools | Personal inventory | Movement, capacity |
| Inventory (personal/shared/hotbar/bags) | Items | Crafting, cooking, building, storage | Host-authoritative transactions |
| Crafting (in inventory) | Ingredient tags, counts | Tools, blocks, clothing, bags, food | Inventory, recipe data |
| Cooking/brewing | Ingredients, water, fire | Food, feasts, trail stores | Inventory, timers, sparse speech |
| Seasons/weather/timers | Calendar, growth, ferment | Forage/garden gates, feasts | Sync, save format |
| World gen/biomes/mining | Seed, climate, depth | Terrain, ore, clay, flora/fauna | Navigation naming, save format |
| Shaping framework | Voxel/microvoxel grids | Tool heads, pottery, blocks, panels | Inventory, inspect, no-menu operation |
| Metallurgy | Ore, fuel, ingots | Metal tools, armor, hardware | Mining, fire, shaping |
| Character/races/classes/gifts | Creation choices | Gear, abilities, descriptions | Menus/speech, identity sync |
| Clothing/armor | Pattern panels, materials | Warmth, protection, appearance | Shaping, equip slots |
| Creatures/combat | Creature state, weapons/armor | Food, hides, essence, recovery | Biomes, movement, health rules |
| Magic | Essence, spells, affinity | Movement, gathering, combat | Character, world sources |
| Dragons | Eggs, bonding, flight | Travel, hauling, companionship | Biomes, creatures, sync |
| Nomad systems | Tentbag, tents, carts, trail food | Mobile camp, respawn, swidden | Camp/storage, seasons, world |
| Building/camp/rooms | Blocks, storage, decor | Shelter, shared storage, scoring | Inventory, collision, sonar names |
| Chat/presence | Player connections | Coordination everywhere | Multiplayer, focus rules |
| Save/load/migration | All persistent state | Continue, rejoin, update safety | Versioned format |
| Updater/release | Installed files, manifest | Safe delivery of fixes | Stable assets, retention |
| Handbook/help/tutorials | Bindings, rules, data | Learnability of all systems | Features first, search gate |
| Mod Maker/packs | Forms, JSON, validation | Items, blocks, recipes, patterns, mobs | Systems extended, host transfer |

Interaction rules: inventory is the hub (gather/craft/cook/build/
clothe/store transact through it, host-authoritative and atomic);
seasons gate inputs and outputs, so season sync/migration precede
seasonal content; navigation reaches every system, so new world
content adds sonar/inspect names in the same change; the shaping
framework is shared infrastructure proven once and reused by
knapping, clayforming, chiseling, smithing, and pattern cutting;
inspect is the description layer for everything those systems make.

## Voix du Lac intent: eventual systems

Sources: `~/memory/topics/voix-du-lac.md`, Voix README/EDITING\_GUIDE
in `~/workspace/project-review/voix-du-lac-copy-b/`, recorded user
intent. All systems below are eventual LakeSong systems (2026-12-15),
organized into phases by dependency; "excluded from the slice" is
never a final state. Only implementation approaches are rejected:
monolithic main, claim-first documentation, visual-only routes that
bypass blind operation (visual mode may add, never replace,
keyboard/speech).

| Eventual system | Phase |
| --- | --- |
| Blind-native play: speech, AccessKit, sonar, voiced GPS, spoken status/map, material sounds, faced-object + replayable announcements, inspect | 0, all |
| Keyboard menus, predictable focus, reopenable help, status on request | 0 |
| Host-authoritative multiplayer (eventually >2), LAN discovery, PIN, manual address, presence in sonar, join/leave announcements | 0.4, 1 |
| Survival loops: gather, inventory crafting, campfire cooking, seasons/weather, farming, forestry, building, storage, clothing | 1–5 |
| Exact VS microvoxel chiseling, knapping, smelting/blacksmithing, clayforming + Knapster ease; no menus, no complicated combos | 4 |
| Procedural terrain, biomes, large world, mining depth, ore/smithing chains (non-negotiable) | 4 |
| Clothing pattern cutting, extreme customization, inspect descriptions | 5 |
| Armor, races, classes, gifts/burdens (non-negotiable) | 5 |
| Magic, dragons, mobs/combat (non-negotiable) | 7 |
| Nomad: tentbag camp packing, tent kits, bedroll respawn, backpack/cart hauling, companion signalling, pemmican/salt trail food, charcoal piles, swidden farming | 7 |
| Gentle meters/body: hunger, health, stamina, breath, temperature/wetness, fall damage, fainting, spoilage, room scoring, trading, beds/sleep | 2–7 as systems land |
| Guided objectives, tutorials in relevant sections | 8 |
| Searchable handbook generated from game data | 8 |
| Mod Maker, mod-pack transfer | 9 |
| Procedural audio, self-test discipline with exact counts | all |

## Uncertain / ruled out

Committed eventual systems are not uncertain: procedural terrain,
biomes, large world, mining depth, ore/smithing, knapping,
clayforming, chiseling, smelting/blacksmithing, pattern cutting,
armor, races, classes, gifts/burdens, magic, dragons, mobs/combat,
nomad systems, Mod Maker (Phases 4, 5, 7, 9; finicky veto only).
Genuinely undecided or ruled out:

- Separate-network route (relay, port-forwarding guidance, VPN docs):
  multiplayer committed, route undecided, not claimed until built.
- Android/TalkBack (disregarded 2026-12-14). Screen-reader-first mode
  replacing built-in speech (revisit only with user and partner).
  Speech voice selection (verified repair + partner approval first).
- Hydration/thirst: not authorized, do not implement. Win condition,
  score, hard fail state: ruled out; defeat/burned pies/failed hunts
  stay recoverable.
- Phase dates: none. Order is dependency and gates, not calendar.

## Release checklist (every roadmap item)

1. Partner/conflict check; branch from latest main (direct-to-main
   exception for simple no-partner-change updates).
2. Named dated backup with contents evidence before editing.
3. Separate nodes for new/changed menus, assets, scripts.
4. Accessibility design first: spoken names/values, focus route,
   Escape/H scope, audio cues, text scaling, search/inspect/help/
   tutorial entries, partner parameters and finicky-veto check.
5. Import/script checks exit 0; self-test with first/second-action
   and refusal coverage, exact pass/fail counts.
6. Mandatory leak check: orphans, object counts, memory across
   rebuild cycles, limits stated.
7. Localhost multiplayer check where shared state changes; in-person
   LAN claims only from in-person tests.
8. Rendered screenshots inspected for visual comfort/text fit.
9. Windows export exit 0; exact updater payload in exe; packages and
   SHA256SUMS verified; extracted source imports and passes self-test.
10. Plain What's New/changelog; unknown previous version lists full
    changelog.
11. Publish only after all tests pass: PR merge or direct main per
    rule, tag/title `vMAJOR.MINOR.PATCH` / `LakeSong vMAJOR.MINOR.PATCH`,
    manually Latest, nine assets, digests verified, tabs closed.
12. Windows/partner verification recorded separately from sandbox
    evidence; unverified areas stated plainly.