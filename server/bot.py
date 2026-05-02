"""Per-monster move selection.

Every move in the monster's moveset is scored by simulating its
expected impact on the battle (damage dealt, healing, lethality,
buff/debuff value, self-harm cost, redundancy with active effects),
then a move is sampled via softmax over the scores.

The result is "smart" (good moves win most of the time, lethal hits
are nearly always taken) but "unpredictable" (the bot will mix in a
strong alternative often enough to keep fights interesting).

Per-monster personality biases nudge thematic picks (witch loves
curses, dragon loves fire) without locking the AI into a script.
Tweak _TEMPERATURE for more/less chaos and _PERSONALITY for flavor.
"""

from __future__ import annotations

import json
import math
import random
from pathlib import Path

_MOVES: dict = json.loads((Path(__file__).parent / "data" / "moves.json").read_text())

# Softmax temperature. Lower = more deterministic, higher = more chaotic.
# At ~1.5 the top move wins most of the time but a close second still has
# a real shot, which is the sweet spot for "unpredictable but smart".
_TEMPERATURE = 1.5

# Multiplier on a move that can KO the hero this turn. Big enough that
# lethal hits dominate the softmax and the bot won't whiff a finisher.
_LETHAL_BONUS = 8.0

# Estimated remaining-turn horizon for valuing DOTs and buffs.
_HORIZON_TURNS = 3

# Per-monster, per-move score bonus added before softmax. Keeps each
# enemy's identity without making them predictable.
_PERSONALITY: dict[str, dict[str, float]] = {
    "Witch":          {"Shadow Bolt": 1.0, "Curse": 1.5, "Drain Life": 1.0, "Dark Pact": 1.0},
    "Goblin Warrior": {"Rusty Blade": 0.5, "Frenzy": 1.5, "Dirty Kick": 1.0, "Headbutt": 0.5},
    "Giant Spider":   {"Bite": 0.5, "Web Throw": 1.5, "Pounce": 1.0, "Skitter": 1.0},
    "Goblin Mage":    {"Firebolt": 0.5, "Arcane Surge": 1.5, "Mana Drain": 1.5, "Hex Shield": 1.0},
    "Dragon":         {"Flame Breath": 1.5, "Claw Swipe": 1.0, "Intimidate": 1.0, "Dragon Scales": 1.0},
}


def _hp_ratio(side: dict) -> float:
    return side.get("hp", 0) / max(1, side.get("max_hp", 1))


def _active_for(effects: list, stat: str, *, sign: str | None = None) -> list:
    out = []
    for e in effects or []:
        if e.get("stat") != stat:
            continue
        v = e.get("value", 0)
        if sign == "buff" and v <= 0:
            continue
        if sign == "debuff" and v >= 0:
            continue
        out.append(e)
    return out


def _direct_damage(eff: dict, attacker: dict, defender: dict) -> int:
    """Mirror of Effect._compute_effective_value for negative-health hits."""
    val = eff.get("value", 0)
    if val >= 0:
        return 0
    scale = eff.get("scale")
    if scale == "attack":
        raw = -val * attacker.get("attack", 0) - defender.get("defense", 0)
        return max(0, int(raw))
    if scale == "magic":
        return max(0, int(-val * attacker.get("magic", 0)))
    return max(0, int(-val))


def _heal_amount(eff: dict, healer: dict, hp_missing: int) -> int:
    val = eff.get("value", 0)
    if val <= 0:
        return 0
    scale = eff.get("scale")
    amount = int(val * healer.get(scale, 1)) if scale else int(val)
    return max(0, min(amount, hp_missing))


def _score_move(name: str, monster: dict, hero: dict, turn: int) -> float:
    move = _MOVES.get(name)
    if not move:
        return 0.0

    score = 0.0
    burst_to_hero = 0
    hp_missing = max(0, monster.get("max_hp", 0) - monster.get("hp", 0))

    for eff in move.get("effects", []):
        stat = eff.get("stat")
        target = eff.get("target", "enemy")
        val = eff.get("value", 0)
        special = eff.get("special")

        if stat == "health":
            if target == "enemy":
                if special in ("bleed", "burn"):
                    per = _direct_damage(eff, monster, hero) or max(1, int(-val))
                    projected = min(per * _HORIZON_TURNS, hero.get("hp", 0))
                    score += projected * 0.6
                else:
                    dmg = _direct_damage(eff, monster, hero)
                    burst_to_hero += dmg
                    score += dmg
            else:
                if val < 0:
                    recoil = _direct_damage(eff, monster, monster)
                    score -= recoil * 1.3
                    if monster.get("hp", 0) - recoil <= 0:
                        score -= 50  # don't suicide
                else:
                    heal = _heal_amount(eff, monster, hp_missing)
                    score += heal * (0.5 + (1 - _hp_ratio(monster)))

        elif stat in ("attack", "defense", "magic"):
            if target == "self":
                existing = _active_for(monster.get("active_effects", []), stat, sign="buff")
                if existing and max(e.get("turns_left", 0) for e in existing) >= 1:
                    continue
                score += abs(val) * 1.6
            else:
                existing = _active_for(hero.get("active_effects", []), stat, sign="debuff")
                if existing and max(e.get("turns_left", 0) for e in existing) >= 1:
                    continue
                hero_stat = hero.get(stat, 0)
                if stat == "attack":
                    score += min(abs(val), hero_stat) * 1.7
                elif stat == "magic":
                    score += min(abs(val), hero_stat) * 1.4
                elif stat == "defense":
                    # Lowering hero defense amplifies our attack-scaled hits.
                    score += min(abs(val), 5) * monster.get("attack", 0) * 0.4

    if burst_to_hero > 0 and burst_to_hero >= hero.get("hp", 0):
        score += burst_to_hero * _LETHAL_BONUS

    if turn == 1:
        for eff in move.get("effects", []):
            if eff.get("target") == "self" and eff.get("stat") in ("attack", "defense", "magic") and eff.get("value", 0) > 0:
                score *= 1.25
                break

    # Tiny jitter so identical scores don't always resolve the same way.
    return score + random.uniform(-0.05, 0.05)


def _softmax_pick(weights: list[float], temperature: float) -> int:
    m = max(weights)
    tau = max(1e-3, temperature)
    exps = [math.exp((w - m) / tau) for w in weights]
    total = sum(exps)
    if total <= 0:
        return random.randrange(len(weights))
    r = random.random() * total
    acc = 0.0
    for i, e in enumerate(exps):
        acc += e
        if r <= acc:
            return i
    return len(weights) - 1


def choose_move(state: dict) -> str:
    monster = state.get("monster", {}) or {}
    hero = state.get("hero", {}) or {}
    turn = int(state.get("turn", 1))
    moveset = monster.get("moveset", []) or []
    if not moveset:
        raise ValueError("monster has no moveset")

    bias = _PERSONALITY.get(state.get("monster_id", ""), {})
    scores = [_score_move(name, monster, hero, turn) + bias.get(name, 0.0) for name in moveset]
    return moveset[_softmax_pick(scores, _TEMPERATURE)]
