extends Node
## The ordered list of pages (levels). The title screen, level select and
## victory screen all read this list, so add new pages here.
## Each page is unlocked once the page before it has been cleared.

const LIST := [
	{"site": "BargainBin", "title": "Shopping: Daily Deals", "path": "res://levels/page1_shopping.tscn"},
	{"site": "Chirpr", "title": "Social: Your Feed", "path": "res://levels/page2_social.tscn"},
	{"site": "The Daily Scroll", "title": "News: Breaking", "path": "res://levels/page3_news.tscn"},
	{"site": "FolioWiki", "title": "Wiki: Citation Needed", "path": "res://levels/page4_wiki.tscn"},
	{"site": "SoundShelf", "title": "Music: Side B Sessions", "path": "res://levels/page5_music.tscn"},
]

const TITLE_SCREEN := "res://ui/title_screen.tscn"
const LEVEL_SELECT := "res://ui/level_select.tscn"


func index_of(path: String) -> int:
	for i in LIST.size():
		if LIST[i]["path"] == path:
			return i
	return -1


## Path of the page after `path`, or "" if it is the last one (or not in the list).
func next_path(path: String) -> String:
	var i := index_of(path)
	if i < 0 or i + 1 >= LIST.size():
		return ""
	return LIST[i + 1]["path"]


func is_unlocked(i: int) -> bool:
	return i == 0 or SaveData.get_best_time(LIST[i - 1]["path"]) >= 0.0


## The first page the player has not cleared yet (or the last page).
func first_uncleared() -> String:
	for entry in LIST:
		if SaveData.get_best_time(entry["path"]) < 0.0:
			return entry["path"]
	return LIST[-1]["path"]
