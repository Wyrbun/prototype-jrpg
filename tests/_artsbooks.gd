extends SceneTree
# The Boss Rush's Arts and the Prologue's are kept apart (Thiago, 23 Nov):
# one found in the Boss Rush isn't known in the Prologue, and a new
# Prologue game starts its book empty (the Boss Rush's is kept).
var fails := 0
func check(c, l):
	print(("OK   " if c else "FAIL ") + l)
	if not c: fails += 1
func _initialize():
	ArtsBook.reset()
	ArtsBook.book = ""
	ArtsBook.discover("knight", "Double Slash")
	ArtsBook.book = "prologue."
	check(not ArtsBook.known("knight", "Double Slash"), "found in the Boss Rush: still hidden in the Prologue")
	ArtsBook.discover("knight", "Lunge")
	check(ArtsBook.known("knight", "Lunge"), "found in the Prologue: known there")
	ArtsBook.book = ""
	check(ArtsBook.known("knight", "Double Slash") and not ArtsBook.known("knight", "Lunge"), "the Boss Rush has its own")
	check(ArtsBook.count() == 1, "the title's count is the Boss Rush's (%d)" % ArtsBook.count())
	FieldState.new_game(FieldScene.PROLOGUE_PARTY, FieldScene.OUTSKIRTS, FieldScene.OUTSKIRTS_ENTRY)
	ArtsBook.book = "prologue."
	check(not ArtsBook.known("knight", "Lunge"), "a new Prologue game: its book's empty again")
	ArtsBook.book = ""
	check(ArtsBook.known("knight", "Double Slash"), "the Boss Rush's book is kept")
	ArtsBook.reset()
	print("FAILS: ", fails)
	quit()
