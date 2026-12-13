class_name Bestiary extends RefCounted
## Which creatures the player has seen. Pure: works on the Profile. A creature is discovered the
## first time it is in the jar, dropped or made by a merge, in silence: nothing in the round says
## so, only the album shows it. The album shows UNKNOWN for the ones not yet discovered, and
## count() of the chain's 8 found.

const UNKNOWN := "???"


## True (and the profile changed) if id had not been discovered.
static func discover(profile: Profile, id: String) -> bool:
	if profile.discovered.has(id):
		return false
	profile.discovered.append(id)
	return true


static func is_discovered(profile: Profile, id: String) -> bool:
	return profile.discovered.has(id)


## How many links of the chain are discovered (an id outside the chain does not count, nor one
## listed twice).
static func count(profile: Profile) -> int:
	var found := 0
	for level in range(1, Chain.MAX_LEVEL + 1):
		if is_discovered(profile, Chain.data(level).id):
			found += 1
	return found
