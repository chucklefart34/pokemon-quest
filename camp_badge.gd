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
	for y in range(9):
		for x in range(9):
			var bit = ART[kind][y][x]
			if bit!=".":
				draw_rect(Rect2(x*5,y*5,5,5),Color("#72f0ce") if bit=="a" else Color("#ffda70"))
