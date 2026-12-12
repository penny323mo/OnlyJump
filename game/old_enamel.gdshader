shader_type spatial;
render_mode unshaded;
uniform sampler2D sign_face : source_color, filter_linear_mipmap;
uniform sampler2D plaster : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec3 paint=texture(sign_face,UV).rgb;
	float grain=texture(plaster,UV*2.6).r;
	float rim=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
	float rust=(1.-smoothstep(.01,.14,rim))*(1.-smoothstep(.32,.58,grain));
	paint=mix(paint,vec3(.45,.20,.105),rust*.84);
	ALBEDO=paint*(.79+.37*grain)+vec3(.15,.066,.018)*smoothstep(.25,.77,paint.r);
}
