shader_type spatial;
uniform sampler2D turf : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stones : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D stones_n : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec2 ground;
void vertex(){
	ground=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	vec2 uv=ground/14.7;
	vec3 lawn=texture(turf,uv).rgb;
	vec3 grit=texture(stones,ground/3.2).rgb;
	float patch=texture(turf,vec2(-uv.y,uv.x)*.41).g;
	float noise=(grit.r-.64)*.33+(lawn.g-.32)*.57;
	float spread=smoothstep(38.,42.,ground.y);
	float x=abs(ground.x-1.+sin(ground.y*.39)*.08);
	float shoulder=1.-smoothstep(1.43,2.41,x+noise-spread*1.3);
	float tracks=1.-smoothstep(.14,.52,abs(x-.84)+noise*.45);
	float worn=mix(.48,.96,tracks)+noise+spread*.24;
	float drive=shoulder*smoothstep(6.8,7.4,ground.y)*(1.-smoothstep(42.,42.3,ground.y));
	float weight=clamp(drive*worn,0.,1.);
	vec3 grass=lawn*vec3(.57,.78,.6)*(.58+.81*patch);
	vec3 road=grit*vec3(.71,.63,.51)*(1.-tracks*.21);
	ALBEDO=mix(grass,road,weight);
	NORMAL_MAP=mix(texture(turf_n,uv).rgb,texture(stones_n,ground/3.2).rgb,weight);
	NORMAL_MAP_DEPTH=.86;
	ROUGHNESS=.89;
}
