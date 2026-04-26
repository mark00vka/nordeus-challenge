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
	], 7),
}
