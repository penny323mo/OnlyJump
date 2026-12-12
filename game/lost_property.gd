extends RefCounted

const Props = preload("res://game/props.gd")
const Branches = preload("res://game/branch_routes.gd")
const TRAM_TICKET := 0
const BRASS_KEY := 1
const POSTCARD := 2
# These permanent IDs are appended to the display rows, and never inferred from order.
const ITEMS := [
	["舊電車票","士多布篷 · 睇雨篷右側",Branches.AWNING,Vector3(.75,0.,-.40),TRAM_TICKET],
	["黃銅鎖匙","吊貨網 · 留意網邊嘅黃色織帶",Branches.CARGO_NET,Vector3(1.07,0.,.40),BRASS_KEY],
	["褪色明信片","接人被單 · 被角近晾衫架",Branches.SHEET,Vector3(-.82,0.,.56),POSTCARD],
]
const REACH := .48
var collected := 0
var markers: Array[Node3D] = []

func build(art: Props, bodies: Dictionary) -> void:
	for id in ITEMS.size():
		var item: Array = ITEMS[id]
		var marker := Node3D.new()
		bodies[item[2]].add_child(marker)
		marker.position=item[3]
		markers.append(marker)
		art.cone(marker,Vector3.UP*.005,.018,.24,.24,"45382b",24)
		art.rim(marker,Vector3.UP*.022,.209,.043,"ffcf6d")
		match item[4]:
			TRAM_TICKET:
				var ticket := art.box(marker,Vector3.UP*.115,Vector3(.27,.031,.43),"ffe7a4",.020)
				ticket.rotation.x=.39
				art.box(ticket,Vector3(.017,.019,-.09),Vector3(.23,.005,.07),"b54235",.006)
				for line: float in [.015,.07,.125]:
					art.box(ticket,Vector3(-.002,.018,line),Vector3(.15,.005,.011),"755f47",.002)
			BRASS_KEY:
				var bow := art.rim(marker,Vector3(-.08,.103,0),.102,.046,"efba59")
				bow.rotation.x=.28
				art.box(marker,Vector3(.085,.103,0),Vector3(.25,.033,.047),"ebb354",.010)
				for x: float in [.126,.177]:
					art.box(marker,Vector3(x,.103,.044),Vector3(.031,.032,.060),"ebb354",.006)
			POSTCARD:
				var card := art.box(marker,Vector3.UP*.105,Vector3(.37,.027,.26),"f7e5c6",.014)
				card.rotation.z=.22
				art.box(card,Vector3(-.080,.017,0),Vector3(.19,.006,.207),"639e9a",.006)
				art.box(card,Vector3(.112,.017,-.064),Vector3(.063,.007,.064),"b94c42",.004)
				for z: float in [.025,.065,.096]:
					art.box(card,Vector3(.093,.017,z),Vector3(.106,.005,.011),"9a7760",.002)
		for part: MeshInstance3D in marker.find_children("*","MeshInstance3D",true,false):
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func load_collected(value: Variant) -> void:
	collected=value if value is int and value>=0 else 0
	for i in markers.size(): markers[i].visible=not has_item(ITEMS[i][4])

func collect(ledge: int, foot: Vector3) -> String:
	for i in markers.size():
		var marker := markers[i]
		if not marker.visible or ITEMS[i][2]!=ledge: continue
		if marker.global_position.distance_squared_to(foot)>REACH*REACH: continue
		collected |= 1<<int(ITEMS[i][4])
		marker.hide()
		return ITEMS[i][0]
	return ""

func has_item(id: int) -> bool:
	return (collected & (1<<id))!=0

func cards(items := ITEMS) -> Array:
	var entries := []
	for item: Array in items:
		entries.append([item[0],item[1],has_item(item[4])])
	return entries
