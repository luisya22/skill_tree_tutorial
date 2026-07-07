class_name Player
extends Node2D

var base_damage: float = 1.0
var base_speed: float = 1.0
var base_health: float = 10.0
var base_defense: float = 1.0

var total_damage: float = 1.0
var total_speed: float = 1.0
var total_health: float = 10.0
var total_defense: float = 1.0

var xp: float
var health: float

func _ready() -> void:
	health = total_health
