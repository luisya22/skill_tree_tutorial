class_name GameController
extends Node2D

# TODO: Upgrades and Game Over

@export var player: Player
const ENEMY = preload("res://enemy.tscn")

var actual_enemy: Enemy
var enemy_attack_interval = 2.0
var time_elapsed: float = 0.0
var action_queue: Array[Array] = [] # [pop up text, is_player]
var skill_tree_controller: SkillTreeController

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	actual_enemy = ENEMY.instantiate()
	spawn_new_enemy()
	call_deferred("_set_skill_tree_controller")


func _set_skill_tree_controller() -> void:
	skill_tree_controller = player.get_node("SkillTreeController") as SkillTreeController
	if !skill_tree_controller || skill_tree_controller is not SkillTreeController:
		assert("The player should start with Skill Tree")
	

func _physics_process(delta: float) -> void:
	time_elapsed += delta
	
	if actual_enemy && actual_enemy.health > 0 && time_elapsed >= actual_enemy.attack_speed:
		time_elapsed = 0.0
		enemy_attack()

func player_attack() -> void:
	if actual_enemy.health <= 0:
		return

	var damage_dealt = _calculate_damage_dealt(player.total_damage)
	
	actual_enemy.health -= damage_dealt
	action_queue.push_back(["Player Attack! " + str(damage_dealt), true])
	if actual_enemy.health <= 0:
		spawn_new_enemy()
		player.xp += 50

func enemy_attack() -> void:
	if player.health <= 0:
		return
	
	var damage_dealt = _calculate_damage_dealt(actual_enemy.total_damage)
	player.health -= damage_dealt
	action_queue.push_back(["Enemy Attack! " + str(damage_dealt), false])

func _calculate_damage_dealt(total_damage: float) -> float:
	var raw_modifier: float = randf_range(0.25, 1.0)
	var stepped_modifier: float = snapped(raw_modifier, 0.05)
	return total_damage * stepped_modifier

func player_upgrade(skill: String) -> void:
	pass

func get_available_upgrades() -> Array[SkillNode]:
	if !skill_tree_controller:
		return []
	
	return skill_tree_controller.skill_tree.skills.filter(
		func(skill): return skill_tree_controller.is_skill_available(skill.skill_name)
	)

func get_unlocked_upgrades() -> Array[String]:
	if !skill_tree_controller:
		return []
	
	return skill_tree_controller.unlocked_skills

func get_skill(skill_name: String) -> SkillNode:
	return skill_tree_controller.skill_lookup[skill_name]
	
func unlock_skill(skill_name: String) -> void:
	var skill_cost = get_skill(skill_name).xp_cost
	if player.xp >= skill_cost:
		skill_tree_controller.unlock_skill(skill_name)
		player.xp -= skill_cost

func spawn_new_enemy() -> void:
	time_elapsed = 0
	enemy_attack_interval = 1000
	await get_tree().create_timer(2).timeout
	var enemy_map = _get_new_enemy_map()
	actual_enemy.spawn(
		enemy_map["level"], 
		randi_range(enemy_map["min_health"], enemy_map["max_health"]),
		randi_range(enemy_map["min_damage"], enemy_map["max_damage"]),
		randf_range(enemy_map["min_attack_speed"], enemy_map["max_attack_speed"])
	)
	enemy_attack_interval = actual_enemy.attack_speed

func _get_new_enemy_map() -> Dictionary:
	if player.total_damage < 10:
		return {"level": 1, "min_health": 10, "max_health": 40, "min_damage": 1, "max_damage": 5, "min_attack_speed": 7, "max_attack_speed": 10}
	elif player.total_damage >= 10 && player.total_damage < 20:
		return {"level": 2, "min_health": 30, "max_health": 60, "min_damage": 5, "max_damage": 10, "min_attack_speed": 6, "max_attack_speed": 9}
	elif player.total_damage >= 20 && player.total_damage < 30:
		return {"level": 3, "min_health": 40, "max_health": 80, "min_damage": 10, "max_damage": 20, "min_attack_speed": 5, "max_attack_speed": 8}
	elif player.total_damage >= 30 && player.total_damage < 40:
		return {"level": 4, "min_health": 60, "max_health": 120, "min_damage": 20, "max_damage": 60, "min_attack_speed": 4, "max_attack_speed": 7}
	elif player.total_damage >= 40 && player.total_damage < 50:
		return {"level": 5, "min_health": 70, "max_health": 140, "min_damage": 30, "max_damage": 100, "min_attack_speed": 3, "max_attack_speed": 6}
	elif player.total_damage >= 50 && player.total_damage < 60:
		return {"level": 6, "min_health": 120, "max_health": 200, "min_damage": 70, "max_damage": 150, "min_attack_speed": 3, "max_attack_speed": 5}
	elif player.total_damage >= 60 && player.total_damage < 70:
		return {"level": 7, "min_health": 200, "max_health": 300, "min_damage": 200, "max_damage": 500, "min_attack_speed": 3, "max_attack_speed": 4}
	elif player.total_damage >= 70 && player.total_damage < 80:
		return {"level": 8, "min_health": 300, "max_health": 1000, "min_damage": 400, "max_damage": 1000, "min_attack_speed": 2, "max_attack_speed": 4}
	elif player.total_damage >= 80 && player.total_damage < 90:
		return {"level": 9, "min_health": 1000, "max_health": 2000, "min_damage": 700, "max_damage": 1250, "min_attack_speed": 2, "max_attack_speed": 3}
	elif player.total_damage >= 90 && player.total_damage < 100:
		return {"level": 10, "min_health": 1500, "max_health": 2500, "min_damage": 800, "max_damage": 2454, "min_attack_speed": 1, "max_attack_speed": 3}
	else:
		return {"level": 11, "min_health": 2500, "max_health": 10000, "min_damage": 1000, "max_damage": 5000, "min_attack_speed": 0.5, "max_attack_speed": 2}

func increase_health() -> void:
	if player.xp >= 50:
		player.xp -= 50
		var new_health = (player.total_health * 0.5) + player.health
		player.health = min(new_health, player.total_health)
