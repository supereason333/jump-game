shader_type canvas_item;

render_mode unshaded;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

// Damage buildup, driven from code
uniform float damage : hint_range(0.0, 1.0) = 0.0;

uniform vec4 damage_color : source_color = vec4(0.65, 0.0, 0.02, 1.0);

// Vignette
uniform float vignette_softness : hint_range(0.05, 1.0) = 0.5;
uniform float vignette_darken : hint_range(0.0, 1.0) = 0.5;

// Noise / fractal
uniform float noise_scale : hint_range(0.5, 12.0) = 3.0;
uniform float noise_speed : hint_range(0.0, 2.0) = 0.25;
uniform float edge_noise : hint_range(0.0, 1.0) = 0.4;
uniform float crack_strength : hint_range(0.0, 1.0) = 0.5;

// Screen effects
uniform float distortion : hint_range(0.0, 0.1) = 0.02;
uniform float desaturation : hint_range(0.0, 1.0) = 0.6;
uniform float pulse_speed : hint_range(0.0, 10.0) = 3.0;
uniform float pulse_strength : hint_range(0.0, 0.5) = 0.15;

float hash(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float value_noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  float a = hash(i);
  float b = hash(i + vec2(1.0, 0.0));
  float c = hash(i + vec2(0.0, 1.0));
  float d = hash(i + vec2(1.0, 1.0));
  return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Fractal Brownian motion: summed octaves of noise
float fbm(vec2 p) {
  float v = 0.0;
  float a = 0.5;
  for (int i = 0; i < 5; i++) {
	v += a * value_noise(p);
	p = p * 2.0 + vec2(17.3, 9.1);
	a *= 0.5;
  }
  return v;
}

// Ridged fbm: sharp creases, gives vein / crack patterns
float ridged(vec2 p) {
  float v = 0.0;
  float a = 0.5;
  for (int i = 0; i < 5; i++) {
	float n = 1.0 - abs(value_noise(p) * 2.0 - 1.0);
	v += a * n * n;
	p = p * 2.0 + vec2(5.7, 13.2);
	a *= 0.5;
  }
  return v;
}

void fragment() {
  vec2 uv = SCREEN_UV;
  float t = TIME * noise_speed;

  vec2 p = (uv - 0.5) * 2.0;
  float dist = length(p);

  float n = fbm(uv * noise_scale + vec2(0.0, t));
  float r = ridged(uv * noise_scale * 0.7 - vec2(t * 0.5, 0.0));

  // Vignette inner radius shrinks as damage rises; noise roughens the edge
  float inner = mix(1.3, 0.2, damage);
  float edge = dist + (n - 0.5) * edge_noise;
  float vig = smoothstep(inner, inner + vignette_softness, edge);

  float pulse = 1.0 + sin(TIME * pulse_speed) * pulse_strength * damage;
  vig = clamp(vig * pulse, 0.0, 1.0);

  // Cracks / veins only appear inside the vignette region
  float cracks = smoothstep(0.55, 0.9, r) * vig * crack_strength;

  // Warp the screen near the edges
  vec2 warp = vec2(n, fbm(uv * noise_scale + 17.3 + vec2(t, 0.0))) - 0.5;
  vec2 suv = uv + warp * distortion * vig * damage;

  vec3 col = texture(screen_tex, suv).rgb;

  float gray = dot(col, vec3(0.299, 0.587, 0.114));
  col = mix(col, vec3(gray), desaturation * damage * vig);

  col *= 1.0 - vig * vignette_darken * damage;

  float overlay = clamp(vig + cracks, 0.0, 1.0);
  overlay *= smoothstep(0.0, 0.05, damage);  // fully invisible at 0 damage
  col = mix(col, damage_color.rgb, overlay * damage_color.a);

  COLOR = vec4(col, 1.0);
}
