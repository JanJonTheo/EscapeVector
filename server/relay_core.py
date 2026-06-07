from __future__ import annotations

import random
import string
import threading
import time
from dataclasses import dataclass, field
from typing import Any, Callable


CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
RULES_VERSION = 1
ROOM_TIMEOUT_SECONDS = 60 * 30


class RelayError(Exception):
    def __init__(self, code: str, message: str = "") -> None:
        super().__init__(message or code)
        self.code = code
        self.message = message or code


@dataclass
class Peer:
    id: str
    send: Callable[[dict[str, Any]], None]
    role: str = ""
    is_host: bool = False


@dataclass
class Room:
    code: str
    host: Peer
    host_role: str
    guest: Peer | None = None
    guest_role: str = ""
    created_at: float = field(default_factory=time.time)
    last_seen: float = field(default_factory=time.time)

    def touch(self) -> None:
        self.last_seen = time.time()

    def peer_for(self, peer_id: str) -> Peer | None:
        if self.host.id == peer_id:
            return self.host
        if self.guest is not None and self.guest.id == peer_id:
            return self.guest
        return None

    def other_peer(self, peer_id: str) -> Peer | None:
        if self.host.id == peer_id:
            return self.guest
        if self.guest is not None and self.guest.id == peer_id:
            return self.host
        return None


class RoomRegistry:
    def __init__(self, rng: random.Random | None = None) -> None:
        self.rooms: dict[str, Room] = {}
        self.peer_rooms: dict[str, str] = {}
        self.rng = rng or random.Random()
        self._lock = threading.RLock()

    def create_room(self, peer: Peer, requested_role: str) -> dict[str, Any]:
        with self._lock:
            self.cleanup_expired()
            role = self._normalize_role(requested_role)
            if role == "random":
                role = self.rng.choice(["escape", "blockade"])
            code = self._new_code()
            peer.role = role
            peer.is_host = True
            self.rooms[code] = Room(code=code, host=peer, host_role=role)
            self.peer_rooms[peer.id] = code
            return {
                "type": "room_created",
                "match_code": code,
                "assigned_role": role,
                "rules_version": RULES_VERSION,
            }

    def join_room(self, peer: Peer, match_code: str) -> tuple[dict[str, Any], dict[str, Any]]:
        with self._lock:
            self.cleanup_expired()
            code = self._normalize_code(match_code)
            room = self.rooms.get(code)
            if room is None:
                raise RelayError("room_not_found", "Match code not found")
            if room.guest is not None:
                raise RelayError("room_full", "Match already has two players")

            guest_role = self._other_role(room.host_role)
            peer.role = guest_role
            peer.is_host = False
            room.guest = peer
            room.guest_role = guest_role
            room.touch()
            self.peer_rooms[peer.id] = code

            host_ready = self._match_ready(room, room.host)
            guest_ready = self._match_ready(room, peer)
            return host_ready, guest_ready

    def forward(self, peer_id: str, message: dict[str, Any]) -> None:
        with self._lock:
            room = self._room_for_peer(peer_id)
            room.touch()
            target = room.other_peer(peer_id)
            if target is None:
                raise RelayError("peer_not_ready", "Opponent is not connected")
            target.send(message)

    def disconnect(self, peer_id: str) -> None:
        with self._lock:
            code = self.peer_rooms.pop(peer_id, "")
            if not code:
                return
            room = self.rooms.get(code)
            if room is None:
                return
            target = room.other_peer(peer_id)
            if target is not None:
                target.send({"type": "peer_left", "match_code": code})
                self.peer_rooms.pop(target.id, None)
            self.rooms.pop(code, None)

    def cleanup_expired(self) -> None:
        now = time.time()
        expired_codes = [
            code for code, room in self.rooms.items()
            if now - room.last_seen > ROOM_TIMEOUT_SECONDS
        ]
        for code in expired_codes:
            room = self.rooms.pop(code)
            self.peer_rooms.pop(room.host.id, None)
            if room.guest is not None:
                self.peer_rooms.pop(room.guest.id, None)

    def _room_for_peer(self, peer_id: str) -> Room:
        code = self.peer_rooms.get(peer_id)
        if code is None:
            raise RelayError("room_not_found", "Peer is not in a room")
        room = self.rooms.get(code)
        if room is None:
            self.peer_rooms.pop(peer_id, None)
            raise RelayError("room_not_found", "Room expired")
        return room

    def _new_code(self) -> str:
        while True:
            code = "".join(self.rng.choice(CODE_ALPHABET) for _ in range(6))
            if code not in self.rooms:
                return code

    @staticmethod
    def _normalize_role(role: str) -> str:
        normalized = str(role or "random").strip().lower()
        if normalized not in {"escape", "blockade", "random"}:
            raise RelayError("invalid_message", "Invalid requested role")
        return normalized

    @staticmethod
    def _normalize_code(code: str) -> str:
        return str(code or "").strip().upper()

    @staticmethod
    def _other_role(role: str) -> str:
        if role == "escape":
            return "blockade"
        return "escape"

    @staticmethod
    def _match_ready(room: Room, peer: Peer) -> dict[str, Any]:
        return {
            "type": "match_ready",
            "match_code": room.code,
            "assigned_role": peer.role,
            "opponent_role": RoomRegistry._other_role(peer.role),
            "is_host": peer.is_host,
            "rules_version": RULES_VERSION,
            "start_level": "default",
        }
