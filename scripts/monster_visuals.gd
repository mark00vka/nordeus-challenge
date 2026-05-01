class_name MonsterVisuals

# Atlas regions in assets/32rogues/monsters.png (cells are 32×32).
# The server owns gameplay; the client owns sprite coordinates.
const REGIONS : Dictionary = {
	"Witch":          Rect2(128, 160, 32, 32),  # 6.e hag/witch
	"Goblin Warrior": Rect2(224, 0,   32, 32),  # 1.h goblin brute
	"Giant Spider":   Rect2(256, 192, 32, 32),  # 7.i giant spider
	"Goblin Mage":    Rect2(192, 0,   32, 32),  # 1.g goblin mage
	"Dragon":         Rect2(64,  256, 32, 32),  # 9.c dragon
}

const FALLBACK := Rect2(0, 0, 32, 32)

static func region_for(monster_id: String) -> Rect2:
	return REGIONS.get(monster_id, FALLBACK)
