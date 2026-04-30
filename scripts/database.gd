class_name DB

static var skills : Dictionary[String, Skill] = {
	"Slash": Skill.new("Slash", [
		Skill.SkillEffect.new(Effect.new(-2, Effect.Stat.HEALTH).set_scale(Effect.Stat.ATTACK), Skill.Target.ENEMY)
	], 671),
	"Shield Up": Skill.new("Shield Up", [
		Skill.SkillEffect.new(Effect.new(2, Effect.Stat.DEFENSE).set_temporary(2), Skill.Target.SELF)
	], 644),	
	"Battle Cry": Skill.new("Battle Cry", [
		Skill.SkillEffect.new(Effect.new(2, Effect.Stat.ATTACK).set_temporary(2), Skill.Target.SELF)
	], 695),
	"Second Wind": Skill.new("Second Wind", [
		Skill.SkillEffect.new(Effect.new(2, Effect.Stat.HEALTH).set_scale(Effect.Stat.MAGIC), Skill.Target.SELF)
	], 688),
	"Shadow Bolt": Skill.new("Shadow Bolt", [
		Skill.SkillEffect.new(Effect.new(-2, Effect.Stat.HEALTH).set_scale(Effect.Stat.MAGIC), Skill.Target.ENEMY)
	], 666),
	"Drain Life": Skill.new("Drain Life", [
		Skill.SkillEffect.new(Effect.new(-1, Effect.Stat.HEALTH).set_scale(Effect.Stat.MAGIC), Skill.Target.ENEMY),
		Skill.SkillEffect.new(Effect.new(1, Effect.Stat.HEALTH).set_scale(Effect.Stat.MAGIC), Skill.Target.SELF)
	], 1166),
	"Curse": Skill.new("Curse", [
		Skill.SkillEffect.new(Effect.new(-2, Effect.Stat.ATTACK).set_temporary(2), Skill.Target.ENEMY)
	], 1049),
	"Dark Pact": Skill.new("Dark Pact", [
		Skill.SkillEffect.new(Effect.new(-1, Effect.Stat.HEALTH), Skill.Target.SELF),
		Skill.SkillEffect.new(Effect.new(2, Effect.Stat.MAGIC).set_temporary(2), Skill.Target.SELF)
	], 308),
	"Bite": Skill.new("Bite", [
		Skill.SkillEffect.new(Effect.new(-2, Effect.Stat.HEALTH).set_scale(Effect.Stat.ATTACK), Skill.Target.ENEMY)
	], 827),
	"Web Throw": Skill.new("Web Throw", [
		Skill.SkillEffect.new(Effect.new(-1, Effect.Stat.HEALTH).set_scale(Effect.Stat.ATTACK), Skill.Target.ENEMY),
		Skill.SkillEffect.new(Effect.new(-1, Effect.Stat.DEFENSE).set_scale(Effect.Stat.ATTACK), Skill.Target.ENEMY)
	], 828),
	"Pounce": Skill.new("Pounce", [
		Skill.SkillEffect.new(Effect.new(-3, Effect.Stat.HEALTH).set_scale(Effect.Stat.ATTACK), Skill.Target.ENEMY)
	], 671),
	"Skitter": Skill.new("Skitter", [
		Skill.SkillEffect.new(Effect.new(3, Effect.Stat.DEFENSE).set_temporary(2), Skill.Target.SELF)
	], 857),
	"Flame Breath": Skill.new("Flame Breath", [
		Skill.SkillEffect.new(Effect.new(-3, Effect.Stat.HEALTH).set_scale(Effect.Stat.MAGIC), Skill.Target.ENEMY)
	], 666),
	"Claw Swipe": Skill.new("Claw Swipe", [
		Skill.SkillEffect.new(Effect.new(-2, Effect.Stat.HEALTH).set_scale(Effect.Stat.ATTACK), Skill.Target.ENEMY)
	], 963),
	"Intimidate": Skill.new("Intimidate", [
		Skill.SkillEffect.new(Effect.new(-3, Effect.Stat.ATTACK).set_temporary(2), Skill.Target.ENEMY)
	], 719),
	"Dragon Scales": Skill.new("Dragon Scales", [
		Skill.SkillEffect.new(Effect.new(4, Effect.Stat.DEFENSE).set_temporary(2), Skill.Target.SELF)
	], 213),
}

static var enemies : Dictionary[String, EnemyDef] = {
	"Witch" : EnemyDef.new("Witch", 10, 4, 3, 4,
		["Shadow Bolt", "Curse", "Drain Life", "Dark Pact"],
		Rect2(128, 160, 32, 32)),
	"Giant Spider": EnemyDef.new("Giant Spider", 14, 5, 4, 1,
		["Bite", "Web Throw", "Pounce", "Skitter"],
		Rect2(256, 192, 32, 32)),
	"Dragon" : EnemyDef.new("Dragon", 25, 6, 2, 3,
		["Flame Breath", "Claw Swipe", "Intimidate", "Dragon Scales"],
		Rect2(64, 256, 32, 32)),
}
