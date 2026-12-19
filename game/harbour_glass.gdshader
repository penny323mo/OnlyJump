shader_type spatial;
uniform sampler2D reflection : source_color, repeat_disable, filter_linear_mipmap;

void fragment() {
	// Opaque smoked glass keeps the original silhouette and depth. Use
	// the same hemispherical map as the visor, without another scene pass.
	vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
	vec2 probe=ray.xz/(1.+abs(ray.y))*.5+.5;
	vec3 harbour=textureLod(reflection,probe,1.65).rgb;
	float grazing=1.-clamp(dot(VIEW,NORMAL),0.,1.);
	float sky=smoothstep(-.36,.19,ray.y);
	ALBEDO=vec3(.026,.102,.116);
	EMISSION=harbour*(.32+.48*grazing*grazing)*sky+vec3(.025,.091,.12)*grazing;
	SPECULAR=.12;
	ROUGHNESS=.32;
}
