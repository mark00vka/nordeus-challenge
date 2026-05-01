"""Per-monster move selection.

Each function takes the decoded battle state and returns the chosen move name.
The Game Designer can tune thresholds and conditions here without touching
the route or the data files. If a heuristic doesn't fire a rule, it falls
back to a random pick from the monster's moveset.
"""

from __future__ import annotations

import random
from typing import Callable


def _has_active(effects, stat, *, sign=None):
    """True iff the entity has an active effect on `stat`. Optionally filter by sign."""
    for e in effects:
        if e.get("stat") != stat:
            continue
        if sign == "buff" and e.get("value", 0) > 0:
            return True
        if sign == "debuff" and e.get("value", 0) < 0:
            return True
        if sign is None:
            return True
    return False


def _hp_ratio(side):
    mx = max(1, side.get("max_hp", 1))
    return side.get("hp", 0) / mx


def witch(state) -> str:
    me, hero, turn = state["monster"], state["hero"], state["turn"]
    if _hp_ratio(me) < 0.5:
        return "Drain Life"
    if turn == 1 and not _has_active(me["active_effects"], "magic", sign="buff"):
        return "Dark Pact"
    if hero.get("attack", 0) >= 5 and not _has_active(hero["active_effects"], "attack", sign="debuff"):
        return "Curse"
    return "Shadow Bolt"


def goblin_warrior(state) -> str:
    me, hero, turn = state["monster"], state["hero"], state["turn"]
    has_frenzy = _has_active(me["active_effects"], "attack", sign="buff")
    if turn == 1 and not has_frenzy:
        return "Frenzy"
    if has_frenzy and _hp_ratio(hero) < 0.4:
        return "Headbutt"
    if not _has_active(hero["active_effects"], "defense", sign="debuff"):
        return "Dirty Kick"
    return "Rusty Blade"


def giant_spider(state) -> str:
    me, hero, turn = state["monster"], state["hero"], state["turn"]
    if turn == 1 and not _has_active(me["active_effects"], "defense", sign="buff"):
        return "Skitter"
    if _hp_ratio(hero) < 0.4:
        return "Pounce"
    if not _has_active(hero["active_effects"], "defense", sign="debuff"):
        return "Web Throw"
    return "Bite"


def goblin_mage(state) -> str:
    me, hero, turn = state["monster"], state["hero"], state["turn"]
    if turn == 1 and not _has_active(me["active_effects"], "defense", sign="buff"):
        return "Hex Shield"
    if not _has_active(me["active_effects"], "magic", sign="buff"):
        return "Arcane Surge"
    if hero.get("magic", 0) >= 5 and not _has_active(hero["active_effects"], "magic", sign="debuff"):
        return "Mana Drain"
    return "Firebolt"


def dragon(state) -> str:
    me, hero, turn = state["monster"], state["hero"], state["turn"]
    if turn == 1 and not _has_active(me["active_effects"], "defense", sign="buff"):
        return "Dragon Scales"
    if hero.get("attack", 0) >= 5 and not _has_active(hero["active_effects"], "attack", sign="debuff"):
        return "Intimidate"
    if _hp_ratio(hero) < 0.5:
        return "Flame Breath"
    return "Claw Swipe"


_DISPATCH: dict[str, Callable[[dict], str]] = {
    "Witch": witch,
    "Goblin Warrior": goblin_warrior,
    "Giant Spider": giant_spider,
    "Goblin Mage": goblin_mage,
    "Dragon": dragon,
}


def choose_move(state: dict) -> str:
    monster_id = state.get("monster_id")
    moveset = state.get("monster", {}).get("moveset", [])
    fn = _DISPATCH.get(monster_id)
    if fn is not None:
        pick = fn(state)
        if pick in moveset:
            return pick
    if moveset:
        return random.choice(moveset)
    raise ValueError("monster has no moveset")
