class_name UI
extends Control

@export var game_controller: GameController
const DAMAGE_POP_UP = preload("res://damage_pop_up.tscn")

@onready var xp_label: Label = %XpLabel
@onready var dmg_label: Label = %DmgLabel
@onready var spd_label: Label = %SpdLabel
@onready var hp_label: Label = %HpLabel
@onready var defense_label: Label = %DefenseLabel
@onready var actual_hp_label: Label = %ActualHpLabel
@onready var spawn_anchor: Control = %SpawnAnchor
@onready var attack_button: Button = %AttackButton
@onready var enemy_info_label: Label = %EnemyInfoLabel
@onready var enemy_health_label: Label = %EnemyHealthLabel
@onready var health_increase_button: Button = %HealthIncreaseButton
@onready var avail_upgrades_container: VBoxContainer = %AvailUpgradesContainer
@onready var unlocked_skills_container: VBoxContainer = %UnlockedSkillsContainer

var skill_lookup_freq: float = 2.0
var skill_lookoup_time_elapsed: float = 2.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	attack_button.pressed.connect(_attack_button_pressed)
	health_increase_button.pressed.connect(_health_increase_button_pressed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if game_controller.action_queue.size() > 0:
		var action = game_controller.action_queue.pop_front()
		spawn_cascade_text(action[0], action[1])
	
	if game_controller.actual_enemy && game_controller.actual_enemy.health <= 0:
		enemy_info_label.text = "Enemy Incoming!!"
		enemy_health_label.text = ""
	else:
		enemy_info_label.text = "[Lv. %s] %s" % [str(game_controller.actual_enemy.level), game_controller.actual_enemy.enemy_name]
		enemy_health_label.text = "%.2f / %.2f" % [
			clamp(game_controller.actual_enemy.health, 0, game_controller.actual_enemy.total_health),
			game_controller.actual_enemy.total_health
		]
		
	xp_label.text = "XP: %.2f" % game_controller.player.xp
	actual_hp_label.text = "Health: %.2f" % game_controller.player.health
	dmg_label.text = "Total DMG: %.2f" % game_controller.player.total_damage
	spd_label.text = "Total Speed: %.2f" %  game_controller.player.total_speed
	hp_label.text = "Max Health: %.2f" % game_controller.player.health
	defense_label.text = "Total Defense: %.2f" % game_controller.player.total_defense
	
	skill_lookoup_time_elapsed += delta
	if skill_lookoup_time_elapsed >= skill_lookup_freq:
		skill_lookoup_time_elapsed = 0.0
		_update_skills()

func spawn_cascade_text(display_text: String, is_player: bool) -> void:
	var pop_up = DAMAGE_POP_UP.instantiate() as DamagePopUp
	pop_up.text = display_text
	spawn_anchor.add_child(pop_up)
	pop_up.position = Vector2.ZERO
	pop_up.spawn(is_player)

func _attack_button_pressed() -> void:
	game_controller.player_attack()

func _health_increase_button_pressed() -> void:
	game_controller.increase_health()

func _update_skills() -> void:
	
	for child in avail_upgrades_container.get_children():
		child.queue_free()
	
	for skill in game_controller.get_available_upgrades():
		var btn = Button.new()
		
		btn.text = "[Buy] %s - \n Cost: %.2f XP (+%.2f %s)" % [skill.skill_name, skill.xp_cost, skill.modifier_value, skill.modifier_type]
		
		btn.add_theme_font_size_override("font_size", 30)
		avail_upgrades_container.add_child(btn)
		btn.pressed.connect(_skill_btn_pressed.bind(skill.skill_name))
	
	for child in unlocked_skills_container.get_children():
		child.queue_free()
	
	for skill in game_controller.get_unlocked_upgrades():
		var label = Label.new()
		label.text = "%s (Unlocked)" % skill
		unlocked_skills_container.add_child(label)

func _skill_btn_pressed(skill_name: String) -> void:
	game_controller.unlock_skill(skill_name)
	_update_skills()
