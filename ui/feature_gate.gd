## Which features the player can reach (SD-02, 2026-12-17). One table decides; every entry point asks here
## instead of keeping its own open flag. Rule from docs/design/art-gunny-mobi.md:
## - OPEN: the feature works.
## - SOON: an entry point (lobby building, dock tile, right-column button, tab, button) stays visible,
##   grey, padlocked and disabled, and says "Sắp có" on hover or focus. Pressing it does nothing.
## - HIDDEN: placeholder content inside a window (dash fields, preview benches, design-only cards) is not shown.
extends RefCounted

enum State { OPEN, SOON, HIDDEN }

const FEATURES := {
	"duel": State.OPEN,
	"practice": State.OPEN,
	"forge": State.OPEN,
	"shop": State.OPEN,
	"online": State.SOON,
	"ranking": State.SOON,
	"quest": State.SOON,
	"team": State.SOON,
	"adventure": State.SOON,
	"event": State.SOON,
	"friends": State.SOON,
	"title": State.SOON,
	"inlay": State.SOON,
	"gild": State.SOON,
	# Bag name band: rank, guild, post and merit have no system behind them yet.
	"profile_fields": State.HIDDEN,
	# SD-11 MB-23 D3 (Q5): battle fighters drawn as the chibi v2 dummy instead of the Model B rig.
	# Hidden until the user switches the default at D5; captures and tests open it per arena.
	"battle_dummy": State.HIDDEN,
}

## Lobby building id (ui/lobby_map.json) to the feature it opens.
const BUILDINGS := {
	"arena": "duel",
	"practice": "practice",
	"forge": "forge",
	"market": "shop",
	"airship_dock": "online",
	"hall_of_fame": "ranking",
	"wind_academy": "quest",
	"team_arena": "team",
	"wind_cave": "adventure",
}


## Unknown ids count as hidden so a typo never opens a door.
static func state(feature: String) -> State:
	return FEATURES.get(feature, State.HIDDEN)


static func is_open(feature: String) -> bool:
	return state(feature) == State.OPEN


static func building_open(building_id: String) -> bool:
	return is_open(BUILDINGS.get(building_id, ""))


## Disable a SOON entry point: no press, forbidden cursor, "Sắp có" in the tooltip and the screen-reader name.
## The owner greys or padlocks it in its own art style.
static func lock(button: BaseButton, title: String) -> void:
	button.disabled = true
	button.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN
	button.tooltip_text = "Sắp có · %s" % title
	button.set("accessibility_name", "%s · Sắp có" % title)
