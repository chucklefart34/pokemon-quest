extends Control

# Two-tone pixel badges for the camp destinations.
const ART = [
	["...aaa...","..aaaaa..","...aaa...",".bb...bb.",".bb.a.bb.","...aaa...","bb.aaa.bb","bb.aaa.bb","...aaa..."],
	[".aaaaaaa.","aa.....aa","a..bbb..a","a..bbb..a","a...b...a","a..bbb..a","a.bbbbb.a","aa.....aa",".aaaaaaa."],
	["....b....","...bbb...","..bbbbb..",".bb.b.bb.","....b....","a...b...a","aa..b..aa","..aaaaa..","....a...."],
	["..aaaaa..",".aabbbba.","aabbbbbaa","abbbbaaba",".abbaaab.","..abaaa..","...aba...","....a....","........."],
	["...b.b...","..b.b....","...b.b...","aaaaaaaaa",".abbbbba.",".aaaaaaa.","..aaaaa..","..b.b.b..",".bbbbbbb."],
	["......aaa","....aaaa.","....a....",".bbb.bbb.","bbbbbbbbb","bbabbbbbb","babbbbbbb",".bbbbbbb.","..bb.bb.."],
	[".aaaaa...","aa...aa..","a.....a..","a..b..a..","a.....a..","aa...aa..",".aaaaaaa.","......abb",".......ba"],
	["..aa.aa..","..aaaaa..","aaa...aaa",".a.bbb.a.",".a.bbb.a.",".a.bbb.a.","aaa...aaa","..aaaaa..","..aa.aa.."]
]
var kind = 0

func _draw():
	# Outline pass first so each badge reads like a little pixel sticker.
	for pass_index in range(2):
		for y in range(9):
			for x in range(9):
				var bit = ART[kind][y][x]
				if bit == ".":
					continue
				if pass_index == 0:
					draw_rect(Rect2(x*5-2,y*5-2,9,9),Color("#6b4a31"))
				else:
					draw_rect(Rect2(x*5,y*5,5,5),Color("#5cbf4e") if bit=="a" else Color("#ffad3b"))
