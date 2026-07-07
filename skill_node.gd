class_name SkillNode
extends Resource

const ModifierType = { 
	"HEALTH": "Health", 
	"DAMAGE": "Damage",
	"SPEED": "Speed",
	"DEFENSE": "Defense" 
}

@export var skill_name: String = ""
@export var xp_cost: int = 10
@export var icon: Texture2D
@export var graph_pos: Vector2 = Vector2.ZERO
@export var transitions: Array[SkillPort] = []

@export_group("Gameplay Effects")
@export var modifier_type = ModifierType.DAMAGE
@export var modifier_value: float = 5.0
