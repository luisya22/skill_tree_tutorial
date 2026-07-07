class_name Enemy
extends Node2D

var enemy_name: String = ""
var level: int = 1
var total_health: float = 10.0
var total_damage: float = 10.0
var attack_speed: float = 5.0

var health: float = 0

var enemy_prefixes: Array[String] = [
	"Savage", "Ironclad", "Enraged", "Gloom", "Corrupted", 
	"Vile", "Dread", "Blood", "Frost", "Shadow", 
	"Cursed", "Rabid", "Bone", "Ashen", "Wild"
]

var enemy_suffixes: Array[String] = [
	"Brawler", "Grunt", "Sentry", "Sneak", "Thug", 
	"Berserker", "Mauler", "Skirmisher", "Shaman", "Chieftain", 
	"Scavenger", "Breaker", "Gladiator", "Stalker", "Vanguard"
]

func spawn(starting_level: int, starting_total_health: float, starting_total_damage: float, starting_attack_speed: float) -> void:
	level = starting_level
	total_health = starting_total_health
	health = starting_total_health
	total_damage = starting_total_damage
	attack_speed = starting_attack_speed
	
	enemy_name = enemy_prefixes.pick_random() + " " + enemy_suffixes.pick_random()
