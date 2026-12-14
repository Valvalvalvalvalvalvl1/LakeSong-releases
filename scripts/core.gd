class_name LakeCore
extends RefCounted
## Pure game logic for LakeSong: shared inventory and the campfire cooking
## state machine. No scene dependencies, so the self-test can exercise this
## directly. Vintage Story-style cooking: build campfire from dry grass and
## firewood, light it, place a pot, insert ingredients, cook on a timer, eat.

const ITEM_NAMES := {
	"dry_grass": "dry grass",
	"firewood": "firewood",
	"stone": "stone",
	"puffball": "puffball mushroom",
	"berries": "berries",
	"water": "water",
	"jug": "empty jug",
	"jug_water": "full jug of water",
	"pot_water": "cooking pot full of water",
	"pot": "cooking pot",
	"firestarter": "firestarter",
	"torch": "torch",
	"plank_block": "wooden block",
	"stone_block": "stone block",
}

const COOK_SECONDS := 60.0
const SOUP_SERVINGS := 4
const SOUP_PUFFBALLS := 2


class Inventory:
	var items: Dictionary = {}

	func count(item: String) -> int:
		return int(items.get(item, 0))

	func add(item: String, n: int = 1) -> void:
		items[item] = count(item) + n
		if items[item] <= 0:
			items.erase(item)

	func has(item: String, n: int = 1) -> bool:
		return count(item) >= n

	## Remove n of item. Returns false and changes nothing if not enough.
	func take(item: String, n: int = 1) -> bool:
		if not has(item, n):
			return false
		add(item, -n)
		return true

	func describe() -> String:
		if items.is_empty():
			return "Shared inventory is empty."
		var parts: Array[String] = []
		var keys := items.keys()
		keys.sort()
		for k in keys:
			parts.append("%s: %d" % [LakeCore.ITEM_NAMES.get(k, k), int(items[k])])
		return "Shared inventory. " + ". ".join(parts) + "."

	func to_dict() -> Dictionary:
		return items.duplicate()

	func from_dict(d: Dictionary) -> void:
		items = d.duplicate()


## Campfire states: "none" -> "built" -> "lit" -> "pot" -> "cooking" -> "done"
## After eating all servings the pot is empty and state returns to "pot"
## (fire still lit) so another meal can be cooked. Fire burns down over
## FIRE_SECONDS of lit time and then returns to "none" (ash), pot recoverable.
const FIRE_SECONDS := 600.0


class Campfire:
	var state: String = "none"
	var puffballs_in_pot: int = 0
	var water_in_pot: bool = false
	var cook_left: float = 0.0
	var servings: int = 0
	var fire_left: float = 0.0

	func build(inv: Inventory) -> String:
		if state != "none":
			return "A campfire already exists here."
		if not inv.has("dry_grass"):
			return "Building a campfire needs dry grass."
		if not inv.has("firewood", 2):
			return "Building a campfire needs two firewood."
		inv.take("dry_grass")
		inv.take("firewood", 2)
		state = "built"
		return "Campfire built from dry grass and firewood. It is not lit."

	func light(inv: Inventory, method: String) -> String:
		if state != "built":
			return "There is no unlit campfire to light."
		if method == "torch":
			if not inv.has("torch"):
				return "Lighting with a torch needs a torch."
			inv.take("torch")
		else:
			if not inv.has("firestarter"):
				return "Lighting needs a firestarter or a torch."
			# Firestarter is a tool: kept, not consumed.
		state = "lit"
		fire_left = FIRE_SECONDS
		return "The campfire is lit."

	func place_pot(inv: Inventory) -> String:
		if state != "lit":
			return "A pot can only be placed on a lit campfire."
		var filled := inv.take("pot_water")
		if not filled and not inv.take("pot"):
			return "Placing a pot needs the cooking pot from camp."
		state = "pot"
		puffballs_in_pot = 0
		water_in_pot = filled
		if filled:
			return "Pot full of water placed on the campfire. Puffball mushrooms can now be added."
		return "Pot placed on the campfire. Water and puffballs can be added in any order."

	func add_puffball(inv: Inventory) -> String:
		if state != "pot":
			return "Ingredients go in the pot on the lit campfire."
		if puffballs_in_pot >= SOUP_PUFFBALLS:
			return "The pot already has enough puffball mushrooms."
		if not inv.take("puffball"):
			return "No puffball mushrooms in the shared inventory."
		puffballs_in_pot += 1
		return "Puffball mushroom added. %d of %d." % [puffballs_in_pot, SOUP_PUFFBALLS]

	func add_water(inv: Inventory) -> String:
		if state != "pot":
			return "Water goes in the pot on the lit campfire."
		if water_in_pot:
			return "The pot already has water."
		if inv.take("jug_water"):
			inv.add("jug")
			water_in_pot = true
			return "Water added to the pot from the jug. The jug is empty."
		if not inv.take("water"):
			return "No water carried. Fill the jug or the pot at the lake."
		water_in_pot = true
		return "Water added to the pot."

	## Recovery: take the pot off the fire in any pot state. Contents are
	## discarded; the pot returns to the shared inventory and the fire
	## stays lit, so no pot state can trap the player.
	func remove_pot(inv: Inventory) -> String:
		if state not in ["pot", "cooking", "done"]:
			return "There is no pot on the campfire to remove."
		var had_contents := puffballs_in_pot > 0 or water_in_pot or servings > 0
		state = "lit"
		puffballs_in_pot = 0
		water_in_pot = false
		cook_left = 0.0
		servings = 0
		inv.add("pot")
		return "Pot removed from the campfire and returned to the shared inventory." + (" Its contents were discarded." if had_contents else "")

	## Recovery: empty the pot without removing it. Uncooked ingredients
	## return to the shared inventory; cooking is cancelled and finished
	## soup is discarded.
	func empty_pot(inv: Inventory) -> String:
		if state not in ["pot", "cooking", "done"]:
			return "There is no pot on the campfire to empty."
		if state == "pot":
			if puffballs_in_pot == 0 and not water_in_pot:
				return "The pot is already empty. Water and puffballs can be added in any order."
			if puffballs_in_pot > 0:
				inv.add("puffball", puffballs_in_pot)
			if water_in_pot:
				if inv.take("jug"):
					inv.add("jug_water")
				else:
					inv.add("water")
			puffballs_in_pot = 0
			water_in_pot = false
			return "Pot emptied. Ingredients returned to the shared inventory."
		state = "pot"
		puffballs_in_pot = 0
		water_in_pot = false
		cook_left = 0.0
		servings = 0
		return "Pot emptied. Cooking cancelled and contents discarded."

	func can_cook() -> bool:
		return state == "pot" and water_in_pot and puffballs_in_pot >= SOUP_PUFFBALLS

	func start_cooking() -> String:
		if state != "pot":
			return "Cooking needs a pot on the lit campfire."
		if not water_in_pot:
			return "The pot needs water before cooking."
		if puffballs_in_pot < SOUP_PUFFBALLS:
			return "The pot needs %d puffball mushrooms." % SOUP_PUFFBALLS
		state = "cooking"
		cook_left = COOK_SECONDS
		return "Puffball mushroom soup is cooking. About %d seconds." % int(COOK_SECONDS)

	## Advance timers. Returns an event string when something finishes.
	func tick(dt: float, inv: Inventory = null) -> String:
		if state in ["lit", "pot", "cooking", "done"]:
			fire_left -= dt
			if fire_left <= 0.0:
				var had_pot := state != "lit"
				state = "none"
				puffballs_in_pot = 0
				water_in_pot = false
				servings = 0
				if had_pot and inv != null:
					inv.add("pot")
				return "The campfire burned down to ash." + (" The pot was returned to the shared inventory." if had_pot else "")
		if state == "cooking":
			cook_left -= dt
			if cook_left <= 0.0:
				state = "done"
				servings = SOUP_SERVINGS
				return "The puffball mushroom soup is ready. %d servings." % servings
		return ""

	func eat() -> String:
		if state != "done" or servings <= 0:
			return "There is no finished soup to eat."
		servings -= 1
		if servings <= 0:
			state = "pot"
			puffballs_in_pot = 0
			water_in_pot = false
			return "Ate a serving of puffball mushroom soup. The pot is empty."
		return "Ate a serving of puffball mushroom soup. %d servings left." % servings

	func describe() -> String:
		match state:
			"none":
				return "No campfire. Build one from dry grass and two firewood."
			"built":
				return "Unlit campfire. Light it with a firestarter or torch."
			"lit":
				return "Lit campfire. A pot can be placed on it."
			"pot":
				return "Pot on lit campfire. Puffballs %d of %d. Water: %s. Water and puffballs can be added in any order; fill water at the lake if none is carried. The pot can also be emptied or removed." % [
					puffballs_in_pot, SOUP_PUFFBALLS, "yes" if water_in_pot else "no"]
			"cooking":
				return "Soup cooking. About %d seconds left." % int(ceil(cook_left))
			"done":
				return "Puffball mushroom soup ready. %d servings." % servings
		return state

	func to_dict() -> Dictionary:
		return {
			"state": state, "puffballs": puffballs_in_pot, "water": water_in_pot,
			"cook_left": cook_left, "servings": servings, "fire_left": fire_left,
		}

	func from_dict(d: Dictionary) -> void:
		state = str(d.get("state", "none"))
		puffballs_in_pot = int(d.get("puffballs", 0))
		water_in_pot = bool(d.get("water", false))
		cook_left = float(d.get("cook_left", 0.0))
		servings = int(d.get("servings", 0))
		fire_left = float(d.get("fire_left", 0.0))
