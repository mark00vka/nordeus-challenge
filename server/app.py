"""
Endpoints:
  GET /run            — full run config (5 monsters, moves, hero defaults)
  GET /battle/move    — monster's next move; battle state passed as
                        urlsafe-base64-encoded JSON in `?state=...`
  GET /healthz        — liveness probe
"""

from __future__ import annotations

import base64
import binascii
import json
from pathlib import Path

from flask import Flask, jsonify, request
from flask_cors import CORS

from bot import choose_move

DATA_DIR = Path(__file__).parent / "data"

app = Flask(__name__)
CORS(app)


def _load_run_config() -> dict:
    moves = json.loads((DATA_DIR / "moves.json").read_text())
    monsters = json.loads((DATA_DIR / "monsters.json").read_text())
    run = json.loads((DATA_DIR / "run.json").read_text())

    needed: set[str] = set(run["hero"]["starting_moves"])
    for mid in run["encounters"]:
        needed.update(monsters[mid]["moves"])

    referenced_monsters = {mid: monsters[mid] for mid in run["encounters"]}
    referenced_moves = {name: moves[name] for name in sorted(needed)}

    return {
        "hero": run["hero"],
        "encounters": run["encounters"],
        "monsters": referenced_monsters,
        "moves": referenced_moves,
    }


@app.get("/run")
def get_run():
    return jsonify(_load_run_config())


@app.get("/battle/move")
def get_move():
    raw = request.args.get("state")
    if not raw:
        return jsonify({"error": "missing 'state' query parameter"}), 400
    try:
        # Accept padding-less urlsafe base64 (Godot strips '=')
        padded = raw + "=" * (-len(raw) % 4)
        decoded = base64.urlsafe_b64decode(padded.encode("ascii"))
        state = json.loads(decoded)
    except (binascii.Error, UnicodeDecodeError, json.JSONDecodeError) as e:
        return jsonify({"error": f"bad state encoding: {e}"}), 400

    try:
        move = choose_move(state)
    except (KeyError, ValueError) as e:
        return jsonify({"error": str(e)}), 400

    return jsonify({"move": move})


@app.get("/healthz")
def healthz():
    return jsonify({"ok": True})


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=8765, debug=True)
