shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform float pulse = 0.0;
void fragment() {
 vec2 p = (floor(UV * vec2(64.0,96.0)) / vec2(64.0,96.0) - 0.5) * 2.0;
 float r = length(p);
 float a = atan(p.y,p.x);
 float wave = sin(r*28.0-a*3.0-TIME*3.0);
 float rim = smoothstep(0.72,0.85,r)*(1.0-smoothstep(0.88,1.0,r));
 float swirls = step(0.35,wave) * 0.18;
 ALBEDO = mix(vec3(0.025,0.07,0.12),vec3(0.15,0.46,0.48),swirls+rim*0.9);
 ALBEDO += vec3(0.45,0.75,0.70)*rim*(0.3+0.15*sin(TIME*2.0)+pulse);
 ALPHA = (1.0-smoothstep(0.94,1.0,r))*0.96;
}
