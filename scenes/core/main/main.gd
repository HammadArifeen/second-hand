extends Node2D

const SCREEN_SHADER = """
shader_type canvas_item;

uniform float slow = 0.0;
uniform float hurt = 0.0;
uniform float wipe = 0.0;
uniform float low = 0.0;
uniform vec2 wave_center = vec2(0.5);
uniform float wave = 1.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 d = UV - vec2(0.5);
	float len = length(d);
	// ring that bends the picture as it spreads out from the player when time stalls or resumes
	vec2 w = (UV - wave_center) * vec2(1.5, 1.0);
	float wl = length(w);
	float band = smoothstep(0.13, 0.0, abs(wl - wave * 1.3)) * (1.0 - wave);
	vec2 push = w / max(wl, 0.001) * band * 0.009;
	uv -= vec2(push.x, -push.y);
	vec2 ca = d * (0.006 * slow + 0.01 * hurt);
	vec3 c;
	c.r = texture(SCREEN_TEXTURE, uv + ca * SCREEN_PIXEL_SIZE.x * 300.0).r;
	c.g = texture(SCREEN_TEXTURE, uv).g;
	c.b = texture(SCREEN_TEXTURE, uv - ca * SCREEN_PIXEL_SIZE.x * 300.0).b;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 cool = mix(vec3(l), c, 0.78) * vec3(0.84, 1.0, 1.1);
	c = mix(c, cool, slow);
	float v = smoothstep(0.3, 0.75, len);
	c *= 1.0 - v * 0.45 * slow;
	c += vec3(0.05, 0.16, 0.15) * band;
	c = mix(c, vec3(0.9, 0.1, 0.15), v * max(hurt * 0.7, low * 0.3));
	c = mix(c, vec3(0.75, 1.0, 0.97), wipe);
	COLOR = vec4(c, 1.0);
}
"""

var slow = 0.0
var hurt = 0.0
var wipe = 0.0
var slow_target = 0.0
var mat: ShaderMaterial
var wave = 1.0
var low = 0.0
var t = 0.0

func _ready():
	var shader = Shader.new()
	shader.code = SCREEN_SHADER
	mat = ShaderMaterial.new()
	mat.shader = shader
	$FX / Screen.material = mat
	Signals.connect("slowdown_started", self, "on_slow", [1.0])
	Signals.connect("slowdown_over", self, "on_slow", [0.0])
	Signals.connect("game_over", self, "on_slow", [0.0])
	Signals.connect("player_hurt", self, "on_hurt")
	Signals.connect("env_changed", self, "on_env_changed")

func on_slow(value):
	slow_target = value
	if Globals.world and not Globals.world.dead:
		wave = 0.0
		mat.set_shader_param("wave_center", Globals.player_gpos / Globals.window_size)

func on_hurt():
	hurt = 1.0

func on_env_changed():
	wipe = 1.0

func _process(delta):
	var rdelta = Globals.real(delta)
	slow = move_toward(slow, slow_target, rdelta * 5.0)
	hurt = max(0.0, hurt - rdelta * 2.2)
	wipe = max(0.0, wipe - rdelta * 2.5)
	t += rdelta
	wave = min(1.0, wave + rdelta * 2.2)
	# a slow red pulse at the edges on the last life
	var p = Globals.player
	var danger = p and is_instance_valid(p) and not p.dead and p.hp == 1 and p.max_hp > 1
	low = move_toward(low, 1.0 if danger else 0.0, rdelta * 3.0)
	mat.set_shader_param("low", low * (0.65 + 0.35 * sin(t * 5.0)))
	mat.set_shader_param("wave", 1.0 - pow(1.0 - wave, 2.0))
	mat.set_shader_param("slow", slow)
	mat.set_shader_param("hurt", hurt)
	mat.set_shader_param("wipe", wipe * wipe)
