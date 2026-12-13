shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

uniform vec2 radii;
uniform float pulse;

void fragment() {
	vec2 p = UV - 0.5;
	float r = length(p);
	float aa = max(fwidth(r), 0.002);
	float a = atan(p.y, p.x + 0.00001);
	vec3 ink = vec3(0.025, 0.13, 0.19);
	vec3 gold = vec3(1.0, 0.73, 0.12);
	vec3 paper = vec3(1.0, 0.98, 0.83);
	vec3 sea = mix(vec3(0.03, 0.66, 0.62), vec3(0.24, 0.95, 0.80), pulse);
	// Large corner ticks read as a target even when the camera is shallow.
	float edge = radii.y;
	float ticks = smoothstep(0.89, 0.96, cos(4.0*a));
	float rim = edge + 0.016 + 0.047*ticks;
	vec3 col = mix(paper, ink, smoothstep(edge-aa, edge+aa, r));
	col = mix(col, sea, 1.0-smoothstep(edge-0.034-aa, edge-0.034+aa, r));
	col = mix(col, ink, 1.0-smoothstep(radii.x-aa, radii.x+aa, r));
	col = mix(col, gold, 1.0-smoothstep(radii.x-0.023-aa, radii.x-0.023+aa, r));
	float sector = abs(mod(a+1.5708+0.62832, 1.25664)-0.62832);
	float star = r*cos(1.08-sector);
	col = mix(col, ink, 1.0-smoothstep(0.062-aa,0.062+aa,star));
	ALBEDO = col;
	ALPHA = 1.0-smoothstep(rim-aa, rim+aa, r);
}
