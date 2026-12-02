extends "res://tests/route.gd"

func open_ascent() -> void:
	game=Game.new()
	game.record_path=course_test_save
	root.add_child(game)
	game.muted=true

func stand_by_item(index: int) -> bool:
	var collection := game.art.lost_property
	game.player.reset_at(collection.markers[index].global_position+Vector3.UP*.25)
	await frames(22)
	return check(game.player.is_on_floor() and game.player.grounded_ledge==collection.ITEMS[index][2],
		"the item is reachable on its branch: "+collection.ITEMS[index][0])

func run() -> void:
	open_ascent()
	var collection := game.art.lost_property
	if not check(collection.cards().size()==3 and collection.collected==0,"first visit has three missing objects"): return
	var first := collection.markers[0].global_position
	if not check(collection.collect(0,first).is_empty(),"proximity without standing on the branch does not collect"): return

	game.practice_unlocks |= 1<<6
	game.start_run(6)
	if not check(game.practice_start==6,"practice fixture is active"): return
	if not await stand_by_item(0): return
	if not check(collection.collected==0 and collection.markers[0].visible,"practice does not change the collection"): return

	game.start_run()
	for index in 2:
		if not await stand_by_item(index): return
		if not check(collection.collected==(1<<(index+1))-1 and not collection.markers[index].visible
			and game.notice.contains(collection.ITEMS[index][0]),"collect each item once with its own notice"): return
	if not check(game.art.pickups.count==0 and game.player.ability.is_empty(),"souvenirs grant no temporary powers"): return

	game.free()
	open_ascent()
	collection=game.art.lost_property
	var cards := collection.cards()
	if not check(collection.collected==3 and cards[0][2] and cards[1][2] and not cards[2][2]
		and not collection.markers[0].visible and not collection.markers[1].visible and collection.markers[2].visible,
		"save restores the same objects and keeps the third discoverable"): return
	game.start_run()
	if not await stand_by_item(0): return
	if not check(collection.collected==3 and not game.notice.contains(collection.ITEMS[0][0]),"revisiting a find does not award it again"): return
	if not await stand_by_item(2): return
	if not check(collection.collected==7 and not collection.markers[2].visible,"last item completes the collection"): return

	game.free()
	DirAccess.remove_absolute(course_test_save)
	print("PASS lost property placements, practice isolation and persistent collection")
	quit()
