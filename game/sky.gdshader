shader_type sky;
uniform bool night = false;
// Baked scattering on a spherical shell. R = cloud coverage, G = direct
// sunlight, B = high-altitude bounce. All three are premultiplied.
uniform sampler2D atmosphere : repeat_enable, filter_linear_mipmap;

float ridge(vec2 p) {
	return .036*sin(p.x*8.+p.y*6.) + .014*sin(p.y*18.-p.x*11.)
		+ .006*sin(47.*p.x+22.*p.y) + .002*sin(p.y*103.-79.*p.x)
		+ .0014*sin(219.*p.x+281.*p.y);
}

void sky() {
	vec3 ray = EYEDIR;
	float h = ray.y;
	float azimuth = atan(ray.x,-ray.z)/TAU+.5;
	vec2 uv = vec2(azimuth,asin(clamp(h,0.,1.))/1.14);
	vec3 clouds = textureLod(atmosphere,uv,0.).rgb*(1.-smoothstep(.65,1.,uv.y));
	vec3 sun = normalize(vec3(-.36,.207,-.91));
	float dist = distance(ray, sun);
	float aureole = exp(-4.2*dist);
	float rim = exp(-15.*dist);
	float disk = 1.-smoothstep(.043,.046,dist);
	vec3 colour = mix(vec3(1.,.40,.21),vec3(1.,.77,.48),smoothstep(.03,.22,h));
	colour = mix(colour,vec3(.066,.47,.64),smoothstep(.15,.57,h));
	colour = mix(colour,vec3(.025,.12,.34),smoothstep(.42,.99,h));
	colour += vec3(.58,.34,.15)*aureole+vec3(.91,.65,.40)*rim;
	// Cool cloud bases, copper edges and a hot lining closest to the sun.
	vec3 base = mix(vec3(.25,.24,.39),vec3(.85,.40,.26),aureole);
	vec3 scatter = base*clouds.r+vec3(.23,.22,.24)*clouds.b
		+ (vec3(.61,.46,.28)+aureole*vec3(.87,.72,.38))*clouds.g;
	colour = colour*(1.-clouds.r)+scatter+vec3(.36,.20,.07)*aureole;
	colour += vec3(.68,.58,.45)*rim;
	colour = mix(colour,vec3(1.4,1.28,.97),disk*(1.-clouds.r*.76));
	if (night) {
		vec2 chart = ray.xz/(1.+max(h,0.))*94.;
		vec2 cell = floor(chart);
		float seed = fract(sin(dot(cell,vec2(41.31,17.28)))*3147.);
		vec2 star = fract(chart)-.25-.5*fract(seed*vec2(37.,139.));
		float stars = smoothstep(.88,1.,seed)*(1.-smoothstep(.018,.135,length(star)));
		vec3 blue = mix(vec3(.74,.305,.36),vec3(.047,.185,.36),smoothstep(.0,.27,h));
		blue=mix(blue,vec3(.012,.035,.10),smoothstep(.2,.76,h));
		blue+=stars*vec3(.65,.84,1.)*smoothstep(.13,.38,h);
		blue+=vec3(.15,.49,.69)*exp(-6.5*dist);
		colour=blue*(1.-clouds.r*.86)+vec3(.042,.051,.145)*clouds.r
			+(vec3(.13,.15,.25)+vec3(.28,.52,.73)*aureole)*clouds.g+vec3(.29,.48,.59)*rim;
		// Let the moon light the thinner parts of the cloud layer.
		colour=mix(colour,vec3(1.,.97,.84),disk*(1.-.48*clouds.r));
		colour+=vec3(.12,.21,.22)*exp(-32.*dist)*clouds.r;
	}
	// Island ridges catch progressively less scattered light towards shore.
	vec2 p = ray.xz;
	float cove = 1.-smoothstep(.08,.59,dist);
	float far_peak = .087+ridge(p)-cove*.046;
	float mid_peak = .046+ridge(p.yx+vec2(.4,1.1))-cove*.032;
	float near_peak = -.007+ridge(-p.yx)-cove*.04;
	vec3 haze = night ? vec3(.38,.22,.40) : vec3(1.,.56,.37)+vec3(.10,.20,.12)*cove;
	colour = mix(colour,haze,(1.-smoothstep(.035,.19,h))*.72);
	vec3 rock = night ? vec3(.034,.11,.19) : vec3(.15,.24,.34);
	float hill = 1.-smoothstep(far_peak,far_peak+.006,h);
	colour = mix(colour,mix(rock,haze,.55+.25*cove),hill*.78);
	colour = mix(colour,mix(rock,haze,.30+.30*cove),1.-smoothstep(mid_peak,mid_peak+.005,h));
	vec3 inlet = night ? vec3(.044,.109,.215) : vec3(.11,.255,.345)+vec3(.34,.12,.056)*cove;
	colour = mix(colour,inlet,1.-smoothstep(near_peak,near_peak+.004,h));
	COLOR = mix(colour,haze,.26*exp(-abs(h+.018)*20.));
}
