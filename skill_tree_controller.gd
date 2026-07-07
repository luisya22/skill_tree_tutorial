class_name SkillTreeController
extends Node2D

## TODO: API so player calculates the actual skill
@onready var player = get_parent()
var unlocked_skills: Array[String] = []
var skill_lookup: Dictionary[String, SkillNode] = {}
var prereq_lookup: Dictionary[String, Array] = {}

@export var skill_tree: SkillTree

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if skill_tree:
		initialize_skill_tree(skill_tree)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func initialize_skill_tree(tree: SkillTree) -> void:
	skill_lookup.clear()
	prereq_lookup.clear()
	
	for skill in tree.skills:
		skill_lookup[skill.skill_name] = skill
		prereq_lookup[skill.skill_name] = []
	
	for skill in tree.skills:
		for transition in skill.transitions:
			if transition.target_skill != "" and transition.target_skill in prereq_lookup:
				prereq_lookup[transition.target_skill].append(skill.skill_name)
	recalculate_stats()

func recalculate_stats() -> void:
	player.total_damage = player.base_damage
	player.total_speed = player.base_speed
	player.total_health = player.total_health
	player.total_defense = player.total_defense
	
	for skill_name in unlocked_skills:
		if skill_lookup.has(skill_name):
			var skill = skill_lookup[skill_name] as SkillNode
			match skill.modifier_type:
				SkillNode.ModifierType.DAMAGE:
					player.total_damage += skill.modifier_value
				SkillNode.ModifierType.SPEED:
					player.total_speed += skill.modifier_value
				SkillNode.ModifierType.HEALTH:
					player.total_health += skill.modifier_value
				SkillNode.ModifierType.DEFENSE:
					player.total_defense += skill.modifier_value
	
func is_skill_available(skill_name: String) -> bool:
	if skill_name in unlocked_skills:
		return false
		
	if !prereq_lookup.has(skill_name):
		return false
	
	var requirements: Array = prereq_lookup[skill_name]
	for req in requirements:
		if !(req in unlocked_skills):
			return false
	
	return true

func unlock_skill(skill_name: String) -> bool:
	if !is_skill_available(skill_name):
		return false
	
	unlocked_skills.append(skill_name)
	
	recalculate_stats()
	return true
	
func is_skill_unlocked(skill_name: String) -> bool:
	return skill_name in unlocked_skills
