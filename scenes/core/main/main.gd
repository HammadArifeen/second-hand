extends Node2D

const SCREEN_SHADER = """
shader_type canvas_item;

uniform float slow = 0.0;
uniform float hurt = 0.0;
uniform float wipe = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 d = UV - vec2(0.5);
	float len = length(d);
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
	c = mix(c, vec3(0.9, 0.1, 0.15), v * hurt * 0.7);
	c = mix(c, vec3(0.75, 1.0, 0.97), wipe);
	COLOR = vec4(c, 1.0);
}
"""

var slow = 0.0
var hurt = 0.0
var wipe = 0.0
var slow_target = 0.0
var mat: ShaderMaterial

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

func on_hurt():
	hurt = 1.0

func on_env_changed():
	wipe = 1.0

func _process(delta):
	var rdelta = Globals.real(delta)
	slow = move_toward(slow, slow_target, rdelta * 5.0)
	hurt = max(0.0, hurt - rdelta * 2.2)
	wipe = max(0.0, wipe - rdelta * 2.5)
	mat.set_shader_param("slow", slow)
	mat.set_shader_param("hurt", hurt)
	mat.set_shader_param("wipe", wipe * wipe)
