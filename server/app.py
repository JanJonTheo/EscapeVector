from __future__ import annotations

import json
import os
import uuid
from typing import Any

from flask import Flask, jsonify
from flask_sock import Sock

try:
    from .relay_core import Peer, RelayError, RoomRegistry
except ImportError:
    from relay_core import Peer, RelayError, RoomRegistry


app = Flask(__name__)
sock = Sock(app)
registry = RoomRegistry()


@app.get("/health")
def health():
    return jsonify({"ok": True})


@sock.route("/ws")
def ws_route(ws):
    peer_id = uuid.uuid4().hex

    def send(message: dict[str, Any]) -> None:
        ws.send(json.dumps(message, separators=(",", ":")))

    peer = Peer(id=peer_id, send=send)
    try:
        while True:
            raw = ws.receive()
            if raw is None:
                break
            try:
                message = json.loads(raw)
                if not isinstance(message, dict):
                    raise RelayError("invalid_message", "Message must be a JSON object")
                _handle_message(peer, message)
            except RelayError as error:
                send({"type": "error", "code": error.code, "message": error.message})
            except Exception:
                send({"type": "error", "code": "invalid_message", "message": "Invalid JSON payload"})
    finally:
        registry.disconnect(peer_id)


def _handle_message(peer: Peer, message: dict[str, Any]) -> None:
    message_type = str(message.get("type", ""))
    if message_type == "create_room":
        response = registry.create_room(peer, str(message.get("role", "random")))
        peer.send(response)
        return
    if message_type == "join_room":
        host_message, guest_message = registry.join_room(peer, str(message.get("match_code", "")))
        registry.forward(peer.id, host_message)
        peer.send(guest_message)
        return
    if message_type in {"move", "ack", "desync"}:
        registry.forward(peer.id, message)
        return
    if message_type == "leave":
        registry.disconnect(peer.id)
        return
    raise RelayError("invalid_message", "Unknown message type")


if __name__ == "__main__":
    host = os.environ.get("HOST", "0.0.0.0")
    port = int(os.environ.get("PORT", "8787"))
    app.run(host=host, port=port)
