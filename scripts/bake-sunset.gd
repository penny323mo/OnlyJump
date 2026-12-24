extends SceneTree

# Offline environment-map packing for the Compatibility renderer.
# Input: Greg Zaal / Poly Haven, Qwantani Sunset, 4K Radiance HDR, CC0.
# https://dl.polyhaven.org/file/ph-assets/HDRIs/hdr/4k/qwantani_sunset_4k.hdr
# godot --headless --script scripts/bake-sunset.gd -- /path/to/qwantani.hdr
# No HDR decoder, exposure calculation or image generation in the Web client.
const SOURCE_SHA := "99ec5c2e3e7447128c09a9d74b76999907ed243aea664c3d32eb62ef7ecc3dba"

func _initialize() -> void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or FileAccess.get_sha256(args[0])!=SOURCE_SHA:
		printerr("Expected Qwantani Sunset 4K HDR. See scripts/bake-sunset.gd.")
		quit(2)
		return
	var sky:=Image.load_from_file(args[0]).get_region(Rect2i(0,0,4096,1024))
	sky.resize(3072,768,Image.INTERPOLATE_BILINEAR)
	var packed:=Image.create_empty(3072,768,false,Image.FORMAT_RGB8)
	for row in 768:
		for col in 3072:
			# Preserve differences between clouds near the sun. Roll off
			# the spectral channels separately only at the bright end.
			var v:=sky.get_pixel(col,row)
			var c:=Vector3(v.r,v.g,v.b)*Vector3(.56,.53,.51)
			var film:=c*(c*1.38+Vector3.ONE*.17)/(c*(c*1.38+Vector3.ONE*.63)+Vector3.ONE*.55)
			packed.set_pixel(col,row,Color(film.x,film.y,film.z).linear_to_srgb())
	quit(packed.save_webp("res://assets/city/sunset.webp",true,.96))
