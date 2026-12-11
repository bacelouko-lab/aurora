class_name AprendizProcedural
extends Node2D
## Aprendiz vetorial — desenho procedural 2D, sem sprites ou texturas.
## Godot 4.x. Anexe este script a um Node2D.
## VIEW: "ALL", "FRONT", "SIDE" ou "BACK".

@export_enum("ALL", "FRONT", "SIDE", "BACK") var view: String = "ALL"
@export_range(0.25, 2.0, 0.05) var character_scale: float = 0.78
@export var line_width: float = 4.0

const INK := Color("#39231e")
const HAIR := Color("#984b2b")
const HAIR_LIGHT := Color("#bd7045")
const HAIR_DARK := Color("#68331f")
const SKIN := Color("#f4bd91")
const SKIN_LIGHT := Color("#ffdab4")
const SKIN_SHADOW := Color("#d88e68")
const SHIRT := Color("#f2d5ad")
const SHIRT_LIGHT := Color("#ffe6c5")
const SHIRT_SHADOW := Color("#d6ad82")
const LEATHER := Color("#75402b")
const LEATHER_LIGHT := Color("#a76542")
const LEATHER_DARK := Color("#4c2b23")
const METAL := Color("#d9a64d")
const SHORTS := Color("#854b31")
const SHORTS_LIGHT := Color("#a96643")
const BOOT := Color("#75412d")

func _draw() -> void:
	var s := character_scale
	if view == "ALL":
		draw_set_transform(Vector2(0, 0), 0.0, Vector2(s * 0.68, s * 0.68))
		_draw_side(Vector2(0, 0))
		_draw_front(Vector2(520, 0))
		_draw_back(Vector2(1040, 0))
	else:
		draw_set_transform(Vector2(0, 0), 0.0, Vector2(s, s))
		match view:
			"FRONT": _draw_front(Vector2.ZERO)
			"SIDE": _draw_side(Vector2.ZERO)
			"BACK": _draw_back(Vector2.ZERO)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _poly(points: Array, color: Color, off: Vector2) -> void:
	var pts := PackedVector2Array()
	for point: Vector2 in points:
		pts.append(point + off)
	draw_colored_polygon(pts, color)
	if line_width > 0:
		pts.append(pts[0])
		draw_polyline(pts, INK, line_width, true)

func _line(points: Array, color: Color, width: float, off: Vector2) -> void:
	var pts := PackedVector2Array()
	for point: Vector2 in points:
		pts.append(point + off)
	draw_polyline(pts, color, width, true)

func _ellipse(center: Vector2, radius: Vector2, color: Color, off: Vector2) -> void:
	if is_equal_approx(radius.x, radius.y):
		draw_circle(center + off, radius.x, color)
	else:
		_oval(center + off, radius, color)

func _oval(center: Vector2, radius: Vector2, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(33):
		var a := TAU * float(i) / 32.0
		pts.append(center + Vector2(cos(a) * radius.x, sin(a) * radius.y))
	draw_colored_polygon(pts, color)
	pts.append(pts[0])
	draw_polyline(pts, INK, line_width, true)

func _draw_front(o: Vector2) -> void:
	# Pernas e botas
	_poly([Vector2(190, 545), Vector2(245, 545), Vector2(240, 690), Vector2(224, 735), Vector2(171, 735), Vector2(178, 682)], SKIN, o)
	_poly([Vector2(275, 545), Vector2(330, 545), Vector2(345, 682), Vector2(354, 735), Vector2(299, 735), Vector2(283, 685)], SKIN, o)
	_poly([Vector2(176, 690), Vector2(233, 690), Vector2(244, 747), Vector2(257, 770), Vector2(255, 807), Vector2(154, 807), Vector2(151, 777)], BOOT, o)
	_poly([Vector2(292, 690), Vector2(348, 690), Vector2(374, 777), Vector2(372, 807), Vector2(270, 807), Vector2(270, 770), Vector2(285, 744)], BOOT, o)
	_poly([Vector2(151, 785), Vector2(255, 785), Vector2(259, 812), Vector2(143, 812)], LEATHER_DARK, o)
	_poly([Vector2(270, 785), Vector2(374, 785), Vector2(381, 812), Vector2(266, 812)], LEATHER_DARK, o)
	_poly([Vector2(158, 710), Vector2(232, 710), Vector2(237, 755), Vector2(159, 755)], LEATHER_LIGHT, o)
	_poly([Vector2(289, 710), Vector2(361, 710), Vector2(366, 755), Vector2(294, 755)], LEATHER_LIGHT, o)
	_line([Vector2(184, 755), Vector2(174, 778), Vector2(188, 795)], LEATHER_DARK, 5, o)
	_line([Vector2(337, 755), Vector2(349, 780), Vector2(336, 795)], LEATHER_DARK, 5, o)
	_oval(o + Vector2(202, 784), Vector2(42, 16), LEATHER_LIGHT)
	_oval(o + Vector2(321, 784), Vector2(42, 16), LEATHER_LIGHT)

	# Shorts
	_poly([Vector2(173, 430), Vector2(327, 430), Vector2(343, 568), Vector2(265, 581), Vector2(250, 550), Vector2(235, 581), Vector2(157, 568)], SHORTS, o)
	_poly([Vector2(173, 430), Vector2(250, 441), Vector2(250, 555), Vector2(235, 578), Vector2(157, 568)], SHORTS_LIGHT, o)
	_poly([Vector2(250, 441), Vector2(327, 430), Vector2(343, 568), Vector2(265, 581), Vector2(250, 555)], SHORTS, o)
	_poly([Vector2(158, 548), Vector2(240, 559), Vector2(236, 590), Vector2(154, 578)], LEATHER_LIGHT, o)
	_poly([Vector2(260, 559), Vector2(342, 548), Vector2(346, 578), Vector2(264, 590)], LEATHER_LIGHT, o)
	_line([Vector2(250, 442), Vector2(250, 555)], INK, 3, o)
	_line([Vector2(190, 465), Vector2(184, 535)], LEATHER_DARK, 2, o)
	_line([Vector2(307, 465), Vector2(316, 535)], LEATHER_DARK, 2, o)

	# Braços atrás do tronco
	_poly([Vector2(165, 270), Vector2(205, 283), Vector2(190, 390), Vector2(176, 474), Vector2(155, 493), Vector2(133, 475), Vector2(143, 390)], SKIN, o)
	_poly([Vector2(295, 283), Vector2(335, 270), Vector2(357, 390), Vector2(367, 475), Vector2(345, 493), Vector2(324, 474), Vector2(310, 390)], SKIN, o)
	_line([Vector2(147, 402), Vector2(155, 438), Vector2(151, 463)], SKIN_SHADOW, 4, o)
	_line([Vector2(353, 402), Vector2(345, 438), Vector2(349, 463)], SKIN_SHADOW, 4, o)
	# Mãos
	_ellipse(Vector2(151, 477), Vector2(20, 24), SKIN, o)
	_ellipse(Vector2(350, 477), Vector2(20, 24), SKIN, o)
	_line([Vector2(143, 468), Vector2(153, 483), Vector2(163, 477)], INK, 2.5, o)
	_line([Vector2(342, 477), Vector2(352, 483), Vector2(361, 468)], INK, 2.5, o)

	# Pescoço
	_poly([Vector2(220, 208), Vector2(280, 208), Vector2(282, 276), Vector2(250, 300), Vector2(218, 276)], SKIN, o)
	_poly([Vector2(220, 252), Vector2(250, 270), Vector2(280, 252), Vector2(280, 277), Vector2(250, 300), Vector2(220, 277)], SKIN_SHADOW, o)

	# Camisa
	_poly([Vector2(211, 253), Vector2(235, 263), Vector2(250, 285), Vector2(265, 263), Vector2(289, 253), Vector2(329, 278), Vector2(354, 356), Vector2(321, 379), Vector2(316, 442), Vector2(184, 442), Vector2(179, 379), Vector2(146, 356), Vector2(171, 278)], SHIRT, o)
	_poly([Vector2(211, 253), Vector2(235, 263), Vector2(250, 285), Vector2(265, 263), Vector2(289, 253), Vector2(270, 329), Vector2(250, 346), Vector2(230, 329)], SHIRT_LIGHT, o)
	_poly([Vector2(171, 278), Vector2(205, 292), Vector2(187, 376), Vector2(146, 356)], SHIRT_SHADOW, o)
	_poly([Vector2(329, 278), Vector2(295, 292), Vector2(313, 376), Vector2(354, 356)], SHIRT_SHADOW, o)
	_poly([Vector2(235, 263), Vector2(250, 285), Vector2(265, 263), Vector2(278, 270), Vector2(266, 342), Vector2(250, 358), Vector2(234, 342), Vector2(222, 270)], LEATHER, o)
	_poly([Vector2(240, 271), Vector2(250, 291), Vector2(260, 271), Vector2(265, 326), Vector2(250, 338), Vector2(235, 326)], SHIRT, o)
	_line([Vector2(179, 379), Vector2(202, 391), Vector2(218, 385)], LEATHER, 6, o)
	_line([Vector2(321, 379), Vector2(298, 391), Vector2(282, 385)], LEATHER, 6, o)
	_line([Vector2(184, 433), Vector2(316, 433)], SHIRT_SHADOW, 3, o)

	# Cinto e fivela
	_poly([Vector2(178, 418), Vector2(322, 418), Vector2(326, 462), Vector2(174, 462)], LEATHER_DARK, o)
	_poly([Vector2(178, 421), Vector2(322, 421), Vector2(322, 450), Vector2(178, 450)], LEATHER, o)
	_poly([Vector2(230, 414), Vector2(272, 414), Vector2(277, 461), Vector2(225, 461)], METAL, o)
	_poly([Vector2(237, 421), Vector2(266, 421), Vector2(268, 454), Vector2(234, 454)], LEATHER_DARK, o)
	_poly([Vector2(241, 426), Vector2(263, 426), Vector2(263, 449), Vector2(241, 449)], LEATHER, o)
	_line([Vector2(285, 430), Vector2(312, 430)], LEATHER_LIGHT, 3, o)

	# Cabeça, orelhas e rosto
	_ellipse(Vector2(178, 143), Vector2(22, 30), SKIN, o)
	_ellipse(Vector2(322, 143), Vector2(22, 30), SKIN, o)
	_oval(o + Vector2(250, 145), Vector2(77, 91), SKIN)
	_poly([Vector2(190, 160), Vector2(205, 195), Vector2(250, 220), Vector2(295, 195), Vector2(310, 160), Vector2(295, 215), Vector2(250, 239), Vector2(205, 215)], SKIN_SHADOW, o)
	# Franja e cabelo em camadas
	_poly([Vector2(171, 139), Vector2(145, 113), Vector2(119, 88), Vector2(145, 91), Vector2(110, 60), Vector2(158, 73), Vector2(139, 34), Vector2(193, 54), Vector2(177, 15), Vector2(224, 42), Vector2(226, 5), Vector2(267, 39), Vector2(286, 12), Vector2(298, 53), Vector2(344, 35), Vector2(328, 73), Vector2(372, 69), Vector2(342, 102), Vector2(365, 122), Vector2(333, 137), Vector2(317, 164), Vector2(304, 119), Vector2(283, 88), Vector2(267, 143), Vector2(250, 104), Vector2(229, 153), Vector2(214, 111), Vector2(190, 160)], HAIR, o)
	_poly([Vector2(145, 91), Vector2(193, 54), Vector2(224, 42), Vector2(267, 39), Vector2(298, 53), Vector2(344, 35), Vector2(316, 78), Vector2(277, 69), Vector2(242, 84), Vector2(205, 110), Vector2(171, 139)], HAIR_LIGHT, o)
	_poly([Vector2(190, 160), Vector2(214, 111), Vector2(229, 153), Vector2(250, 104), Vector2(267, 143), Vector2(283, 88), Vector2(304, 119), Vector2(317, 164), Vector2(296, 140), Vector2(278, 169), Vector2(260, 145), Vector2(244, 183), Vector2(222, 151), Vector2(204, 180)], HAIR_LIGHT, o)
	_poly([Vector2(145, 113), Vector2(119, 88), Vector2(158, 73), Vector2(193, 54), Vector2(177, 15), Vector2(224, 42), Vector2(204, 86)], HAIR_DARK, o)
	_line([Vector2(163, 88), Vector2(208, 66), Vector2(246, 58)], Color("#d88b5a"), 4, o)
	_line([Vector2(277, 69), Vector2(311, 58), Vector2(335, 49)], Color("#d88b5a"), 4, o)
	# Olhos e expressão
	_oval(o + Vector2(218, 151), Vector2(15, 22), Color("#fff4df"))
	_oval(o + Vector2(282, 151), Vector2(15, 22), Color("#fff4df"))
	_oval(o + Vector2(220, 154), Vector2(9, 16), Color("#8a4829"))
	_oval(o + Vector2(280, 154), Vector2(9, 16), Color("#8a4829"))
	_ellipse(Vector2(222, 150), Vector2(3, 5), Color("#2c1c18"), o)
	_ellipse(Vector2(282, 150), Vector2(3, 5), Color("#2c1c18"), o)
	_ellipse(Vector2(216, 145), Vector2(4, 4), Color.WHITE, o)
	_ellipse(Vector2(276, 145), Vector2(4, 4), Color.WHITE, o)
	_line([Vector2(198, 127), Vector2(215, 120), Vector2(234, 126)], INK, 5, o)
	_line([Vector2(266, 126), Vector2(285, 120), Vector2(302, 127)], INK, 5, o)
	_line([Vector2(247, 174), Vector2(252, 176)], SKIN_SHADOW, 2, o)
	_line([Vector2(236, 193), Vector2(250, 198), Vector2(264, 193)], INK, 2.5, o)
	_line([Vector2(174, 144), Vector2(182, 155)], SKIN_SHADOW, 3, o)
	_line([Vector2(326, 144), Vector2(318, 155)], SKIN_SHADOW, 3, o)

func _draw_side(o: Vector2) -> void:
	# Perfil voltado para a direita
	_poly([Vector2(210, 540), Vector2(270, 545), Vector2(253, 705), Vector2(220, 744), Vector2(177, 735), Vector2(193, 670)], SKIN, o)
	_poly([Vector2(170, 700), Vector2(236, 700), Vector2(244, 753), Vector2(275, 787), Vector2(270, 810), Vector2(151, 810), Vector2(157, 780)], BOOT, o)
	_poly([Vector2(190, 430), Vector2(304, 435), Vector2(300, 572), Vector2(184, 574)], SHORTS, o)
	_poly([Vector2(180, 550), Vector2(300, 550), Vector2(301, 580), Vector2(178, 580)], LEATHER_LIGHT, o)
	_poly([Vector2(183, 270), Vector2(220, 276), Vector2(214, 395), Vector2(202, 477), Vector2(180, 490), Vector2(162, 469), Vector2(174, 380)], SKIN, o)
	_ellipse(Vector2(180, 477), Vector2(19, 23), SKIN, o)
	_poly([Vector2(214, 220), Vector2(270, 220), Vector2(271, 279), Vector2(225, 294), Vector2(204, 270)], SKIN, o)
	_poly([Vector2(212, 258), Vector2(269, 258), Vector2(316, 286), Vector2(334, 357), Vector2(302, 382), Vector2(305, 442), Vector2(185, 442), Vector2(176, 355), Vector2(190, 290)], SHIRT, o)
	_poly([Vector2(190, 290), Vector2(214, 278), Vector2(205, 377), Vector2(176, 355)], SHIRT_SHADOW, o)
	_poly([Vector2(185, 418), Vector2(306, 418), Vector2(311, 461), Vector2(183, 461)], LEATHER, o)
	_poly([Vector2(229, 415), Vector2(268, 415), Vector2(272, 460), Vector2(226, 460)], METAL, o)
	_poly([Vector2(237, 422), Vector2(263, 422), Vector2(265, 452), Vector2(235, 452)], LEATHER_DARK, o)
	# Face profile
	_oval(o + Vector2(250, 146), Vector2(70, 88), SKIN)
	_poly([Vector2(283, 146), Vector2(322, 160), Vector2(302, 178), Vector2(279, 177)], SKIN, o)
	_ellipse(Vector2(194, 147), Vector2(21, 29), SKIN, o)
	_poly([Vector2(183, 137), Vector2(148, 112), Vector2(118, 82), Vector2(153, 91), Vector2(132, 53), Vector2(185, 67), Vector2(175, 20), Vector2(229, 48), Vector2(240, 8), Vector2(278, 42), Vector2(311, 24), Vector2(301, 67), Vector2(344, 55), Vector2(323, 94), Vector2(353, 113), Vector2(316, 132), Vector2(300, 166), Vector2(280, 117), Vector2(251, 93), Vector2(231, 139), Vector2(207, 111)], HAIR, o)
	_poly([Vector2(148, 83), Vector2(185, 67), Vector2(229, 48), Vector2(278, 42), Vector2(311, 24), Vector2(301, 67), Vector2(270, 74), Vector2(235, 88), Vector2(205, 119), Vector2(183, 137)], HAIR_LIGHT, o)
	_poly([Vector2(207, 111), Vector2(231, 139), Vector2(251, 93), Vector2(280, 117), Vector2(300, 166), Vector2(276, 145), Vector2(258, 169), Vector2(240, 140), Vector2(220, 169)], HAIR_LIGHT, o)
	_oval(o + Vector2(286, 148), Vector2(10, 18), Color("#fff1db"))
	_oval(o + Vector2(291, 151), Vector2(6, 13), Color("#824328"))
	_line([Vector2(275, 126), Vector2(291, 121), Vector2(305, 128)], INK, 4, o)
	_line([Vector2(305, 179), Vector2(319, 181), Vector2(325, 176)], INK, 2, o)
	_line([Vector2(288, 196), Vector2(303, 199), Vector2(313, 194)], INK, 2, o)

func _draw_back(o: Vector2) -> void:
	# Pernas e botas
	_poly([Vector2(185, 545), Vector2(245, 545), Vector2(235, 714), Vector2(215, 742), Vector2(170, 735), Vector2(177, 680)], SKIN, o)
	_poly([Vector2(255, 545), Vector2(315, 545), Vector2(333, 680), Vector2(340, 735), Vector2(295, 742), Vector2(275, 714)], SKIN, o)
	_poly([Vector2(165, 700), Vector2(230, 700), Vector2(242, 757), Vector2(252, 785), Vector2(250, 810), Vector2(145, 810), Vector2(147, 780)], BOOT, o)
	_poly([Vector2(270, 700), Vector2(335, 700), Vector2(353, 780), Vector2(355, 810), Vector2(250, 810), Vector2(250, 785), Vector2(263, 757)], BOOT, o)
	_poly([Vector2(145, 785), Vector2(250, 785), Vector2(253, 812), Vector2(140, 812)], LEATHER_DARK, o)
	_poly([Vector2(250, 785), Vector2(355, 785), Vector2(360, 812), Vector2(247, 812)], LEATHER_DARK, o)
	_poly([Vector2(156, 710), Vector2(229, 710), Vector2(235, 755), Vector2(158, 755)], LEATHER_LIGHT, o)
	_poly([Vector2(272, 710), Vector2(345, 710), Vector2(350, 755), Vector2(275, 755)], LEATHER_LIGHT, o)
	# Shorts
	_poly([Vector2(175, 430), Vector2(325, 430), Vector2(343, 570), Vector2(265, 581), Vector2(250, 552), Vector2(235, 581), Vector2(157, 570)], SHORTS, o)
	_poly([Vector2(175, 430), Vector2(250, 442), Vector2(250, 555), Vector2(235, 578), Vector2(157, 570)], SHORTS_LIGHT, o)
	_poly([Vector2(250, 442), Vector2(325, 430), Vector2(343, 570), Vector2(265, 581), Vector2(250, 555)], SHORTS, o)
	_poly([Vector2(157, 548), Vector2(240, 559), Vector2(236, 590), Vector2(153, 579)], LEATHER_LIGHT, o)
	_poly([Vector2(260, 559), Vector2(343, 548), Vector2(347, 579), Vector2(264, 590)], LEATHER_LIGHT, o)
	_line([Vector2(250, 444), Vector2(250, 555)], INK, 3, o)
	# Braços
	_poly([Vector2(163, 278), Vector2(204, 286), Vector2(190, 400), Vector2(176, 477), Vector2(154, 492), Vector2(133, 475), Vector2(143, 390)], SKIN, o)
	_poly([Vector2(296, 286), Vector2(337, 278), Vector2(357, 390), Vector2(367, 475), Vector2(345, 492), Vector2(324, 477), Vector2(310, 400)], SKIN, o)
	_ellipse(Vector2(151, 477), Vector2(20, 24), SKIN, o)
	_ellipse(Vector2(350, 477), Vector2(20, 24), SKIN, o)
	# Pescoço e camisa vista de trás
	_poly([Vector2(218, 220), Vector2(282, 220), Vector2(282, 281), Vector2(250, 300), Vector2(218, 281)], SKIN, o)
	_poly([Vector2(211, 253), Vector2(289, 253), Vector2(329, 278), Vector2(354, 356), Vector2(321, 379), Vector2(316, 442), Vector2(184, 442), Vector2(179, 379), Vector2(146, 356), Vector2(171, 278)], SHIRT, o)
	_poly([Vector2(171, 278), Vector2(205, 292), Vector2(187, 376), Vector2(146, 356)], SHIRT_SHADOW, o)
	_poly([Vector2(329, 278), Vector2(295, 292), Vector2(313, 376), Vector2(354, 356)], SHIRT_SHADOW, o)
	_line([Vector2(184, 433), Vector2(316, 433)], SHIRT_SHADOW, 3, o)
	# Cinto traseiro
	_poly([Vector2(178, 418), Vector2(322, 418), Vector2(326, 462), Vector2(174, 462)], LEATHER_DARK, o)
	_poly([Vector2(178, 421), Vector2(322, 421), Vector2(322, 450), Vector2(178, 450)], LEATHER, o)
	_line([Vector2(205, 430), Vector2(295, 430)], LEATHER_LIGHT, 3, o)
	# Cabeça e cabelo vistos de trás
	_ellipse(Vector2(250, 147), Vector2(77, 91), SKIN, o)
	_poly([Vector2(171, 139), Vector2(145, 113), Vector2(119, 88), Vector2(145, 91), Vector2(110, 60), Vector2(158, 73), Vector2(139, 34), Vector2(193, 54), Vector2(177, 15), Vector2(224, 42), Vector2(226, 5), Vector2(267, 39), Vector2(286, 12), Vector2(298, 53), Vector2(344, 35), Vector2(328, 73), Vector2(372, 69), Vector2(342, 102), Vector2(365, 122), Vector2(333, 137), Vector2(317, 164), Vector2(300, 202), Vector2(250, 225), Vector2(200, 202), Vector2(183, 164)], HAIR, o)
	_poly([Vector2(145, 91), Vector2(193, 54), Vector2(224, 42), Vector2(267, 39), Vector2(298, 53), Vector2(344, 35), Vector2(316, 78), Vector2(277, 69), Vector2(242, 84), Vector2(205, 110), Vector2(171, 139)], HAIR_LIGHT, o)
	_poly([Vector2(183, 164), Vector2(214, 111), Vector2(229, 153), Vector2(250, 104), Vector2(267, 143), Vector2(283, 88), Vector2(304, 119), Vector2(317, 164), Vector2(300, 202), Vector2(250, 225), Vector2(200, 202)], HAIR_DARK, o)
	_line([Vector2(163, 88), Vector2(208, 66), Vector2(246, 58)], Color("#d88b5a"), 4, o)
	_line([Vector2(277, 69), Vector2(311, 58), Vector2(335, 49)], Color("#d88b5a"), 4, o)
