extends Node
## Run headless in a copied project with an isolated QA user directory.
const Fixtures = preload("res://tests/combat/cards/noren_cards_tests.gd")
var fixtures := Fixtures.new()

func _enter_tree() -> void:
	Game.save_enabled = false

func _ready() -> void:
	if not "qa" in OS.get_user_data_dir().to_lower():
		push_error("Noren expansion requires an isolated QA directory")
		fixtures.free()
		get_tree().quit(2)
		return
	for number in range(46, 52):
		fixtures.check(Game.card_catalog.has("noren_%02d" % number), "Missing card %d" % number)
	if fixtures.failures.is_empty():
		test_transactions()
		test_stance_and_reload()
		test_attacks()
		test_parry_and_bleed()
		test_counter_limits()
	var failures := fixtures.failures.size()
	print("NOREN EXPANSION: %d checks, %d failures" % [fixtures.checks, failures])
	fixtures.free()
	get_tree().quit(0 if failures == 0 else 1)

func test_transactions() -> void:
	for number in range(46, 52):
		for form in ["melee", "ranged"]:
			var model := fixtures.fixture([number], form, 2)
			var label := "%d %s" % [number, form]
			var target := 1 if number in [46, 48, 50] else -1
			var before := model.snapshot()
			var preview := model.card_preview("card_000", target)
			fixtures.check(not preview.text.is_empty() and before == model.snapshot(), label + ": preview is read-only")
			if target >= 0:
				fixtures.check(model.play_card("card_000", -1).is_empty() and before == model.snapshot(), label + ": target required")
			var result := model.play_card("card_000", target)
			fixtures.check(not result.is_empty() and model.energy == (1 if number == 49 else 2), label + ": cost paid once")
			fixtures.check(("card_000" in model.exhaust_pile if number == 51 else "card_000" in model.discard_pile), label + ": correct final zone")
			var saved := model.snapshot()
			fixtures.check(model.play_card("card_000", target).is_empty() and saved == model.snapshot(), label + ": no duplicate action")
			var json: Dictionary = JSON.parse_string(JSON.stringify(saved))
			var restored := CombatModel.new()
			restored.restore(json)
			fixtures.check(Game.valid_combat(json) and JSON.parse_string(JSON.stringify(restored.snapshot())) == json, label + ": valid JSON round trip")
	for number in [46, 48, 49]:
		var model := fixtures.fixture([number], "ranged")
		model.ammo = 0
		var before := model.snapshot()
		fixtures.check(fixtures.play(model).is_empty() and before == model.snapshot(), "%d: no ranged attack at zero ammo" % number)

func test_stance_and_reload() -> void:
	var model := fixtures.fixture([46, 13])
	var result := fixtures.play(model)
	fixtures.check(result.damage == 6 and model.stance == "ranged" and model.ammo == 3 and model.card_cost("card_001") == 0, "46: melee hit before switch and discount")
	model = fixtures.fixture([46, 13], "ranged")
	result = fixtures.play(model)
	fixtures.check(result.damage == 9 and model.ammo == 1 and model.card_cost("card_001") == 1, "46: remaining ranged never grants another discount")
	for ammo in [0, 1, 10]:
		model = fixtures.fixture([47], "ranged")
		model.ammo = ammo
		var preview := model.card_preview("card_000")
		fixtures.check(("获得2弹药" in preview.text) == (ammo == 0) and ("抽1张牌" in preview.text) == (ammo == 0), "47: preview checks starting ammo %d" % ammo)
		result = fixtures.play(model)
		fixtures.check(model.block == 9 and model.ammo == (2 if ammo == 0 else ammo) and result.drawn.size() == (1 if ammo == 0 else 0), "47: both effects check starting ammo %d" % ammo)
	model = fixtures.fixture([47])
	model.card_catalog.noren_47.effects[1].requiresEmptyAmmo = "yes"
	var before := model.snapshot()
	fixtures.check(not Game.valid_combat(before) and fixtures.play(model).is_empty() and before == model.snapshot(), "47: invalid condition rejected before payment")

func test_attacks() -> void:
	for form in ["melee", "ranged"]:
		var model := fixtures.fixture([48], form)
		model.enemies[0].block = 18
		model.enemies[0].bleed = 3
		var preview := model.card_preview("card_000", 0)
		var result := fixtures.play(model)
		fixtures.check(("无视格挡" in preview.text) == (form == "ranged"), "48: bypass preview " + form)
		if form == "ranged":
			fixtures.check(result.damage == 12 and model.enemies[0].block == 15 and model.enemies[0].bleed == 2, "48: only attack damage bypasses block")
		else:
			fixtures.check(result.damage == 0 and model.enemies[0].block == 10 and model.enemies[0].bleed == 3, "48: normal melee block")
	for row in [["melee",1,false,8], ["ranged",2,false,12], ["ranged",1,false,21], ["ranged",1,true,28]]:
		var model := fixtures.fixture([49], row[0], 3)
		model.ammo = row[1]
		if row[2]: model.buffs.apply(model, "ranged_mastery")
		var preview := model.card_preview("card_000")
		var result := model.play_card("card_000")
		fixtures.check(("造成%d点伤害" % row[3]) in preview.text and result.hits.size() == 3 and result.hits.all(func(hit): return hit.damage == row[3]), "49: per-target preview and actual damage " + str(row))
		fixtures.check(model.ammo == row[1] + (1 if row[0] == "melee" else -1), "49: one ammo change across targets " + str(row))

func test_parry_and_bleed() -> void:
	for form in ["melee", "ranged"]:
		var model := fixtures.fixture([50], form, 2)
		model.ammo = 0
		var expected := 3 if form == "melee" else 2
		var preview := model.card_preview("card_000", 1)
		fixtures.play(model, 0, 1)
		fixtures.check(("施加%d层裂伤" % expected) in preview.text and model.enemies[0].bleed == 0 and model.enemies[1].bleed == expected, "50: selected target and stance " + form)
		fixtures.check(model.parry == 1 and model.ammo == 0 and model.block == 0, "50: parry goes to player " + form)
	var model := fixtures.fixture([51, 51])
	fixtures.play(model)
	var preview := model.card_preview("card_001")
	fixtures.check(preview.text.count("获得1层弹反") == 1 and "不叠加" in preview.text, "51: preview distinguishes immediate parry from unique power")
	fixtures.play(model, 1)
	fixtures.check(model.parry == 2 and model.powers == ["parry_bleed"], "51: repeated cast grants parry but does not stack power")
	fixtures.check(model.buffs.player_badges(model).any(func(b): return b.buffId == "parry_bleed" and b.count == 1), "51: unique power badge")
	var restored := CombatModel.new()
	restored.restore(JSON.parse_string(JSON.stringify(model.snapshot())))
	restored.enemies[0].bleed = 8
	restored.enemies[0].intent = {"type":"attack","amount":8,"hits":2}
	restored.block = 15
	var result := restored.end_turn()
	var counter: Dictionary = result.attacks[0].counters[0]
	fixtures.check(restored.player_hp == 99 and restored.parry == 1 and restored.ammo == 3 and result.attacks[0].counters.size() == 1, "51: one parry for entire multi-hit attack")
	fixtures.check(counter.damage == 16 and counter.bleedDamage == 8 and counter.bleedAfter == 7 and counter.hpAfter == 984 and restored.enemies[0].hp == 984, "51: one bleed tick after counter survives restoration")

func test_counter_limits() -> void:
	var model := fixtures.fixture([51, 36])
	fixtures.play(model)
	fixtures.play(model, 1)
	model.enemies[0].bleed = 8
	model.enemies[0].block = 10
	var counter: Dictionary = model.buffs.after_enemy_attack(model, 0, 16)[0]
	fixtures.check(counter.blocked == 10 and counter.damage == 6 and counter.bleedAfter == 8, "51: bleed respects remaining block and persistent bleed")
	fixtures.check(model.buffs.after_enemy_attack(model, 0, 16).is_empty() and model.enemies[0].hp == 994, "51: no extra damage without a parry")
	for hp in [4, 10]:
		model = fixtures.fixture([51])
		fixtures.play(model)
		model.enemies[0].hp = hp
		model.enemies[0].deathPollution = 3
		model.enemies[0].bleed = 8
		var result := model.end_turn()
		counter = result.attacks[0].counters[0]
		fixtures.check(model.outcome == "win" and counter.killed and counter.deathPollution == 3 and model.buffs.count(model, "pollution") == 3, "51: one death event for %d HP" % hp)
		fixtures.check(counter.bleedAfter == (8 if hp == 4 else 7) and counter.bleedDamage == (0 if hp == 4 else 5), "51: skip bleed on dead enemy, cap damage to remaining HP")
