shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D ground_texture : source_color, filter_nearest, repeat_enable;
uniform float reveal_x = -100.0;
varying vec3 local_position;
void vertex() { local_position = VERTEX; }
void fragment() {
 float edge = reveal_x-local_position.x;
 float visible_area = smoothstep(0.0,3.0,edge);
 vec2 uv = floor(UV*512.0)/512.0;
 ALBEDO = texture(ground_texture,uv*8.0).rgb*vec3(0.24,0.34,0.40)*visible_area;
}
