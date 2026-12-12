shader_type spatial;
render_mode cull_disabled;
uniform sampler2D linen : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 dye : source_color;
varying vec3 cloth;
void vertex(){cloth=VERTEX;}
void fragment(){
	vec2 p=cloth.xz;
	float radius=length(p);
	float pixel=max(.003,fwidth(radius));
	float fibre=texture(linen,p*.83).r;
	float angle=atan(p.y,p.x);
	float seam=abs(sin(angle*4.))*radius*.25;
	float rib=1.-smoothstep(.012-pixel,.012+pixel,seam);
	float stripe=1.-smoothstep(.048-pixel,.048+pixel,abs(radius-1.91));
	float piping=1.-smoothstep(.012-pixel,.012+pixel,abs(radius-1.78));
	float crown=1.-smoothstep(.18-pixel,.18+pixel,radius);
	vec3 canvas=mix(dye.rgb,vec3(.99,.68,.26),.73*stripe+.8*piping);
	canvas*=1.-.14*rib-.06*cos(angle*8.);
	canvas=mix(canvas,vec3(.55,.31,.14),crown*.9);
	ALBEDO=canvas*(.76+.40*fibre);
	ROUGHNESS=.88;
	SPECULAR=.18;
}
