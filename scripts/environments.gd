extends Node

# Cover rectangles (must match tools/gen_env_flat*.py) are in world units.
const LIST = [
	{"key": "office", "title": "THE OFFICE", "texture": "res://assets/env/office.png", "accent": Color("7fd0ff"), "cover": [Rect2(92, 58, 58, 24), Rect2(250, 50, 26, 32), Rect2(226, 152, 58, 24), Rect2(108, 164, 22, 22)]},
	{"key": "rooftop", "title": "THE ROOFTOP", "texture": "res://assets/env/rooftop.png", "accent": Color("ffd27a"), "cover": [Rect2(92, 52, 44, 30), Rect2(248, 166, 44, 30), Rect2(238, 50, 48, 32), Rect2(100, 170, 24, 26)]},
	{"key": "garage", "title": "THE GARAGE", "texture": "res://assets/env/garage.png", "accent": Color("e8b72e"), "cover": [Rect2(98, 22, 28, 54), Rect2(220, 174, 58, 28), Rect2(144, 96, 16, 16), Rect2(224, 96, 16, 16), Rect2(262, 26, 28, 52)]},
	{"key": "club", "title": "THE CLUB", "texture": "res://assets/env/club.png", "accent": Color("ff3fa4"), "cover": [Rect2(160, 24, 64, 24), Rect2(96, 28, 24, 24), Rect2(264, 28, 24, 24), Rect2(74, 122, 24, 70), Rect2(286, 122, 24, 66)]},
	{"key": "subway", "title": "THE SUBWAY", "texture": "res://assets/env/subway.png", "accent": Color("ffd23f"), "cover": [Rect2(112, 60, 16, 16), Rect2(256, 60, 16, 16), Rect2(112, 184, 16, 16), Rect2(176, 28, 40, 26), Rect2(270, 170, 24, 34), Rect2(180, 186, 52, 18)]},
	{"key": "kitchen", "title": "THE KITCHEN", "texture": "res://assets/env/kitchen.png", "accent": Color("ff9a2e"), "cover": [Rect2(80, 24, 60, 24), Rect2(280, 30, 26, 36), Rect2(152, 104, 80, 26), Rect2(100, 170, 44, 24), Rect2(250, 176, 30, 30)]},
	{"key": "casino", "title": "THE CASINO", "texture": "res://assets/env/casino.png", "accent": Color("ffd23f"), "cover": [Rect2(148, 22, 88, 20), Rect2(96, 62, 56, 34), Rect2(232, 62, 56, 34), Rect2(90, 160, 44, 30), Rect2(250, 160, 44, 30)]},
	{"key": "docks", "title": "THE DOCKS", "texture": "res://assets/env/docks.png", "accent": Color("7fd8ff"), "cover": [Rect2(84, 30, 70, 28), Rect2(230, 40, 28, 70), Rect2(96, 150, 28, 62), Rect2(220, 170, 70, 28), Rect2(184, 100, 18, 18)]},
	{"key": "museum", "title": "THE MUSEUM", "texture": "res://assets/env/museum.png", "accent": Color("ffcf4a"), "cover": [Rect2(90, 48, 44, 26), Rect2(250, 48, 44, 26), Rect2(150, 112, 84, 30), Rect2(98, 176, 24, 28), Rect2(262, 176, 24, 28)]},
	{"key": "tower", "title": "THE CLOCK TOWER", "texture": "res://assets/env/tower.png", "accent": Color("ffe27a"), "cover": [Rect2(82, 28, 42, 38), Rect2(260, 28, 42, 38), Rect2(174, 24, 36, 24), Rect2(90, 176, 22, 40), Rect2(272, 176, 22, 40)]},
	{"key": "lab", "title": "THE LAB", "texture": "res://assets/env/lab.png", "accent": Color("6fe0f0"), "cover": [Rect2(92, 44, 26, 34), Rect2(266, 44, 26, 34), Rect2(160, 22, 64, 22), Rect2(84, 178, 62, 24), Rect2(238, 178, 62, 24)]},
	{"key": "theatre", "title": "THE THEATRE", "texture": "res://assets/env/theatre.png", "accent": Color("ff7a8a"), "cover": [Rect2(88, 40, 56, 34), Rect2(236, 42, 58, 30), Rect2(86, 160, 28, 28), Rect2(270, 160, 28, 28), Rect2(170, 184, 44, 22)]},
	{"key": "carnival", "title": "THE CARNIVAL", "texture": "res://assets/env/carnival.png", "accent": Color("ffd23f"), "cover": [Rect2(84, 38, 40, 32), Rect2(262, 42, 36, 28), Rect2(82, 184, 54, 24), Rect2(254, 180, 46, 28)]},
	{"key": "rink", "title": "THE ICE RINK", "texture": "res://assets/env/rink.png", "accent": Color("9fdcff"), "cover": [Rect2(72, 110, 18, 36), Rect2(294, 110, 18, 36), Rect2(160, 36, 64, 30), Rect2(96, 196, 56, 18), Rect2(232, 196, 56, 18)]},
]
