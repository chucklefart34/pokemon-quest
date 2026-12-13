extends RefCounted

const CAP = 100

# Only first clears matter. Replaying an early dungeon never reduces the floor.
static func minimum_level(cleared: int) -> int:
	return 1 + floori(mini(cleared,25)*0.64+maxi(0,cleared-25)*0.27)

static func catch_up(member: Dictionary, minimum: int) -> bool:
	if int(member.get("level",1)) >= minimum:
		return false
	member.level = minimum
	# Retain progress toward the next level, including duplicate training.
	return true

static func grant(member: Dictionary, amount: int) -> int:
	var previous = int(member.level)
	member.xp = int(member.get("xp",0)) + maxi(0,amount)
	while member.level < CAP and member.xp >= member.level*30:
		member.xp -= member.level*30
		member.level += 1
	if member.level >= CAP:
		member.xp = 0
	return int(member.level)-previous

static func progress(member: Dictionary) -> String:
	var level = int(member.get("level",1))
	if level >= CAP:
		return "MAX"
	return "%d/%d XP" % [int(member.get("xp",0)),level*30]
