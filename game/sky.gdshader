shader_type sky;

// All shapes use direction rather than screen position. The same clouds and
// headlands stay on the horizon as the player climbs and turns.
float ridge(vec2 p) {
	return .036*sin(p.x*8.+p.y*6.) + .014*sin(p.y*18.-p.x*11.)
		+ .006*sin(47.*p.x+22.*p.y) + .002*sin(p.y*103.-79.*p.x);
}

void sky() {
	vec3 ray = EYEDIR;
	float h = ray.y;
	vec3 sun = normalize(vec3(-.36,.207,-.91));
	float dist = distance(ray, sun);
	vec3 apricot = vec3(1.,.56,.42);
	vec3 colour = mix(apricot,vec3(1.,.79,.56),smoothstep(.02,.17,h));
	colour = mix(colour,vec3(.25,.65,.82),smoothstep(.12,.47,h));
	colour = mix(colour,vec3(.095,.31,.59),smoothstep(.39,.83,h));
	// Broken, sunlit trails of cirrus. Broad shapes stay legible at small sizes.
	vec2 p = ray.xz;
	float gust = .019*sin(p.x*9.+p.y*4.)+.006*sin(p.y*21.-p.x*17.);
	float band = h + gust;
	float streak = sin(band*104.+p.x*6.)*.52 + sin(band*217.-p.y*8.)*.24
		+ sin(p.x*15.+p.y*9.+band*33.)*.45;
	float cloud = smoothstep(.45,.72,streak)*smoothstep(.12,.26,h)*(1.-smoothstep(.37,.64,h));
	colour = mix(colour,mix(vec3(1.,.83,.71),vec3(1.,.94,.8),smoothstep(.61,1.,streak)),cloud*.74);
	colour += vec3(.4,.21,.03)*exp(-4.9*dist) + vec3(.6,.32,.15)*exp(-14.*dist);
	colour = mix(colour,vec3(1.25,1.12,.87),1.-smoothstep(.057,.060,dist));
	// Three successive silhouettes. Keep a notch below the sunset.
	float cove = 1.-smoothstep(.08,.59,dist);
	float far_peak = .123+ridge(p)-cove*.055;
	float mid_peak = .065+ridge(p.yx+vec2(.4,1.1))-cove*.035;
	float near_peak = .003+ridge(-p.yx)-cove*.04;
	colour = mix(colour,vec3(.77,.51,.56)+vec3(.17,.12,.05)*cove,1.-smoothstep(far_peak,far_peak+.004,h));
	colour = mix(colour,vec3(.47,.44,.61)+vec3(.22,.13,.06)*cove,1.-smoothstep(mid_peak,mid_peak+.004,h));
	colour = mix(colour,vec3(.24,.36,.51),1.-smoothstep(near_peak,near_peak+.004,h));
	COLOR = colour;
}
