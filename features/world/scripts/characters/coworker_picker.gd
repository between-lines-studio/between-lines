@tool
class_name CoworkerPicker
extends RefCounted

## Casts background coworkers: fills in everything their hand-made picks leave open. It is
## pure logic, so the same catalogue, requests and bystanders always give the same looks.
##
## Each person ranks the options for every trait from their own roll_seed. Changing one
## hand-made pick therefore leaves their other traits alone unless a rule gets in the way.

const REPEAT_ATTEMPTS := 40
## Accessories come after the clothes they depend on. The face and the accent come after the
## accessories, so someone with glasses gets a face that suits them, not the other way round.
const FILL_ORDER: Array[String] = [
	"base",
	"shirt",
	"trousers",
	"shoes",
	"skin_colour",
	"hair_colour",
	"eye_colour",
	"trousers_colour",
	"shoes_colour",
	"accessory_1",
	"accessory_2",
	"face",
	"accent_colour",
]


## Returns a finished look for each request, in the same order. Picks already in a request
## always stay. The bystanders are other people on screen: finished looks, or only the
## hand-made picks of people who haven't been cast yet. They are never changed.
static func cast(
	catalogue: CoworkerCatalogue, requests: Array[CoworkerLook], bystanders: Array[CoworkerLook]
) -> Array[CoworkerLook]:
	var looks: Array[CoworkerLook] = []
	for request: CoworkerLook in requests:
		looks.append(request.copy())
	_balance_genders(catalogue, looks, bystanders)
	_spread(catalogue, "hair", looks, bystanders)
	_spread(catalogue, "shirt_colour", looks, bystanders)
	var seen: Dictionary[String, bool] = {}
	for look: CoworkerLook in bystanders:
		seen[look.signature()] = true
	for i: int in looks.size():
		var finished := looks[i]
		for attempt: int in REPEAT_ATTEMPTS:
			finished = looks[i].copy()
			_fill(catalogue, finished, attempt)
			if not seen.has(finished.signature()):
				break
		seen[finished.signature()] = true
		looks[i] = finished
	return looks


## Hand-picked genders, and those implied by a hand-picked part, are counted first. Everyone
## else then joins whichever side is smaller.
static func _balance_genders(
	catalogue: CoworkerCatalogue, looks: Array[CoworkerLook], bystanders: Array[CoworkerLook]
) -> void:
	var lead := 0  # Women minus men.
	for look: CoworkerLook in bystanders:
		lead += _gender_score(_known_gender(catalogue, look))
	for look: CoworkerLook in looks:
		look.gender = _known_gender(catalogue, look)
		lead += _gender_score(look.gender)
	for look: CoworkerLook in looks:
		if look.gender != CoworkerLook.Gender.ANY:
			continue
		var wants_woman := _dice(look, "gender").randf() < 0.5 if lead == 0 else lead < 0
		look.gender = CoworkerLook.Gender.WOMAN if wants_woman else CoworkerLook.Gender.MAN
		lead += _gender_score(look.gender)


static func _gender_score(gender: CoworkerLook.Gender) -> int:
	match gender:
		CoworkerLook.Gender.WOMAN:
			return 1
		CoworkerLook.Gender.MAN:
			return -1
	return 0


static func _known_gender(catalogue: CoworkerCatalogue, look: CoworkerLook) -> CoworkerLook.Gender:
	if look.gender != CoworkerLook.Gender.ANY:
		return look.gender
	var suits_women := true
	var suits_men := true
	for style: CoworkerStyle in look.styles(catalogue):
		suits_women = suits_women and style.for_women
		suits_men = suits_men and style.for_men
	if suits_women == suits_men:
		return CoworkerLook.Gender.ANY
	return CoworkerLook.Gender.WOMAN if suits_women else CoworkerLook.Gender.MAN


## Gives everyone a different value for one trait while enough remain. People swap with each
## other when the last free value doesn't suit the person still waiting. When there aren't
## enough, the least used value is shared.
static func _spread(
	catalogue: CoworkerCatalogue,
	key: String,
	looks: Array[CoworkerLook],
	bystanders: Array[CoworkerLook]
) -> void:
	var uses: Dictionary[String, int] = {}
	for look: CoworkerLook in bystanders + looks:
		if look.picks.has(key):
			uses[look.picks[key]] = uses.get(look.picks[key], 0) + 1
	var waiting: Array[CoworkerLook] = []
	var wishes: Array[PackedStringArray] = []
	for look: CoworkerLook in looks:
		if not look.picks.has(key):
			waiting.append(look)
			wishes.append(_ranked_options(catalogue, look, key, 0))
	# Plan for people who may still arrive, so that the last free value will suit them too.
	var arrivals: Array[CoworkerLook] = []
	for i: int in catalogue.options_for(key).size() - uses.size() - waiting.size():
		arrivals.append(CoworkerLook.new())
	_balance_genders(catalogue, arrivals, bystanders + looks)
	for look: CoworkerLook in arrivals:
		wishes.append(_ranked_options(catalogue, look, key, 0))
	var holders: Dictionary[String, int] = {}
	for person: int in wishes.size():
		_claim(person, wishes, uses, holders, {})
	for value: String in holders:
		if holders[value] < waiting.size():
			waiting[holders[value]].picks[key] = value
			uses[value] = 1
	for person: int in waiting.size():
		if waiting[person].picks.has(key) or wishes[person].is_empty():
			continue
		var least_used := wishes[person][0]
		for value: String in wishes[person]:
			if uses.get(value, 0) < uses.get(least_used, 0):
				least_used = value
		waiting[person].picks[key] = least_used
		uses[least_used] = uses.get(least_used, 0) + 1


## Takes the person's favourite free value, or asks a holder to move to another one.
static func _claim(
	person: int,
	wishes: Array[PackedStringArray],
	uses: Dictionary[String, int],
	holders: Dictionary[String, int],
	asked: Dictionary[String, bool]
) -> bool:
	for value: String in wishes[person]:
		if not uses.has(value) and not holders.has(value):
			holders[value] = person
			return true
	for value: String in wishes[person]:
		if uses.has(value) or asked.has(value):
			continue
		asked[value] = true
		if _claim(holders[value], wishes, uses, holders, asked):
			holders[value] = person
			return true
	return false


static func _fill(catalogue: CoworkerCatalogue, look: CoworkerLook, attempt: int) -> void:
	for key: String in FILL_ORDER:
		if look.picks.has(key):
			continue
		if _dice(look, key + " chance", attempt).randf() >= catalogue.chance_of(key):
			look.picks[key] = CoworkerCatalogue.NONE
			continue
		var options := _ranked_options(catalogue, look, key, attempt)
		if not options.is_empty():
			look.picks[key] = options[0]
		elif key in CoworkerLook.ACCESSORY_KEYS:
			look.picks[key] = CoworkerCatalogue.NONE


## The options that suit this person, favourite first. Only an accessory can have none.
static func _ranked_options(
	catalogue: CoworkerCatalogue, look: CoworkerLook, key: String, attempt: int
) -> PackedStringArray:
	var all := catalogue.options_for(key)
	var dice := _dice(look, key, attempt)
	var scores: Dictionary[String, float] = {}
	for option: String in all:
		# Weighted shuffle. Every option draws, so one option's rules never shift another's luck.
		scores[option] = pow(dice.randf(), 1.0 / _weight(catalogue, key, option))
	var fitting: Array[String] = []
	var best := 0
	for option: String in all:
		if option == CoworkerCatalogue.NONE:
			continue
		# The option passes the first few checks. Only those passing the most are kept, so
		# when hand-made picks conflict with the rules, the least important rule gives way.
		var passed := 0
		if _suits_gender(catalogue, look, key, option):
			passed = 1
			if _goes_with_the_rest(catalogue, look, key, option):
				passed = 3 if not _is_avoided(catalogue, look, key, option) else 2
		if key in CoworkerLook.ACCESSORY_KEYS and passed < 3:
			continue  # An accessory can simply be left off.
		if passed > best:
			best = passed
			fitting.clear()
		if passed == best:
			fitting.append(option)
	fitting.sort_custom(func(a: String, b: String) -> bool: return scores[a] > scores[b])
	return PackedStringArray(fitting)


static func _weight(catalogue: CoworkerCatalogue, key: String, option: String) -> float:
	if CoworkerLook.is_colour(key):
		return 1.0
	var style := catalogue.find_style(CoworkerLook.slot_of(key), option)
	return maxf(style.weight, 0.01) if style != null else 1.0


static func _suits_gender(
	catalogue: CoworkerCatalogue, look: CoworkerLook, key: String, option: String
) -> bool:
	if CoworkerLook.is_colour(key):
		return true
	var style := catalogue.find_style(CoworkerLook.slot_of(key), option)
	match look.gender:
		CoworkerLook.Gender.WOMAN:
			return style.for_women
		CoworkerLook.Gender.MAN:
			return style.for_men
	return true


static func _goes_with_the_rest(
	catalogue: CoworkerCatalogue, look: CoworkerLook, key: String, option: String
) -> bool:
	if CoworkerLook.is_colour(key):
		return true
	var style := catalogue.find_style(CoworkerLook.slot_of(key), option)
	for other: CoworkerStyle in look.styles(catalogue):
		# The same style twice means the other accessory slot already has it.
		if style == other or not (style.goes_with(other) and other.goes_with(style)):
			return false
	return true


static func _is_avoided(
	catalogue: CoworkerCatalogue, look: CoworkerLook, key: String, option: String
) -> bool:
	var picks := look.picks.duplicate()
	picks[key] = option
	return catalogue.avoided_looks.any(
		func(avoided: CoworkerAvoidedLook) -> bool:
			return avoided.involves(key) and avoided.matches(picks)
	)


## A separate dice for each trait, so traits don't influence each other.
static func _dice(look: CoworkerLook, trait_name: String, attempt := 0) -> RandomNumberGenerator:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash("%d/%s/%d" % [look.roll_seed, trait_name, attempt])
	return dice
