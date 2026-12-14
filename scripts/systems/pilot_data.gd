extends Node

var credits: int = 10000
var weapon_tier: int = 0
var lives: int = 3
var bombs: int = 3
var return_to_hangar: bool = false
var last_mission_score: int = 0
var difficulty: String = "ROOKIE"
var difficulty_factor: float = 0.9
var sector: String = "BRAVO"
var loaded: bool = false

func load_pilot() -> void:
	if loaded:
		return
	loaded = true
	var config := ConfigFile.new()
	if config.load("user://raven_pilot.cfg") != OK:
		return
	credits = int(config.get_value("pilot", "credits", credits))
	weapon_tier = int(config.get_value("pilot", "weapon_tier", weapon_tier))
	bombs = int(config.get_value("pilot", "bombs", bombs))
	difficulty = str(config.get_value("pilot", "difficulty", difficulty))
	difficulty_factor = float(config.get_value("pilot", "difficulty_factor", difficulty_factor))
	sector = str(config.get_value("pilot", "sector", sector))
	last_mission_score = int(config.get_value("pilot", "last_mission_score", last_mission_score))

func save_pilot() -> Error:
	var config := ConfigFile.new()
	config.set_value("pilot", "credits", credits)
	config.set_value("pilot", "weapon_tier", weapon_tier)
	config.set_value("pilot", "bombs", bombs)
	config.set_value("pilot", "difficulty", difficulty)
	config.set_value("pilot", "difficulty_factor", difficulty_factor)
	config.set_value("pilot", "sector", sector)
	config.set_value("pilot", "last_mission_score", last_mission_score)
	return config.save("user://raven_pilot.cfg")

func can_buy(price: int) -> bool:
	return credits >= price

func buy(price: int) -> bool:
	if credits < price:
		return false
	credits -= price
	return true
