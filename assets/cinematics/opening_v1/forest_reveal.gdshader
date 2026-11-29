shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D sprite_texture : source_color, filter_nearest;
uniform vec4 tint : source_color = vec4(0.5,0.65,0.68,1.0);
uniform float reveal = 0.0;
uniform float phase = 0.0;
uniform float wind = 0.055;
void vertex() {
 VERTEX.x += sin(TIME*1.3+phase+UV.y*2.0)*wind*pow(1.0-UV.y,2.0);
}
void fragment() {
 vec4 tex = texture(sprite_texture,UV);
 vec2 cell = floor(UV*96.0);
 float threshold = fract(sin(dot(cell,vec2(12.9898,78.233)))*43758.5453);
 if(tex.a<0.5 || reveal<threshold+0.001) discard;
 ALBEDO = tex.rgb*tint.rgb;
}
