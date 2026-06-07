import random
import unittest

try:
    from .relay_core import Peer, RelayError, RoomRegistry
except ImportError:
    from relay_core import Peer, RelayError, RoomRegistry


class RelayCoreTests(unittest.TestCase):
    def _peer(self, peer_id):
        inbox = []
        return Peer(id=peer_id, send=inbox.append), inbox

    def test_create_room_returns_code_and_role(self):
        registry = RoomRegistry(random.Random(1))
        host, _host_inbox = self._peer("host")

        response = registry.create_room(host, "escape")

        self.assertEqual(response["type"], "room_created")
        self.assertEqual(response["assigned_role"], "escape")
        self.assertEqual(len(response["match_code"]), 6)
        self.assertIn(response["match_code"], registry.rooms)

    def test_join_room_notifies_both_players(self):
        registry = RoomRegistry(random.Random(2))
        host, host_inbox = self._peer("host")
        guest, guest_inbox = self._peer("guest")
        room = registry.create_room(host, "blockade")

        host_ready, guest_ready = registry.join_room(guest, room["match_code"])
        host.send(host_ready)
        guest.send(guest_ready)

        self.assertEqual(host_inbox[-1]["type"], "match_ready")
        self.assertEqual(host_inbox[-1]["assigned_role"], "blockade")
        self.assertEqual(guest_inbox[-1]["assigned_role"], "escape")

    def test_third_player_is_rejected(self):
        registry = RoomRegistry(random.Random(3))
        host, _ = self._peer("host")
        guest, _ = self._peer("guest")
        third, _ = self._peer("third")
        room = registry.create_room(host, "escape")
        registry.join_room(guest, room["match_code"])

        with self.assertRaises(RelayError) as error:
            registry.join_room(third, room["match_code"])

        self.assertEqual(error.exception.code, "room_full")

    def test_move_and_ack_forward_to_opponent(self):
        registry = RoomRegistry(random.Random(4))
        host, host_inbox = self._peer("host")
        guest, guest_inbox = self._peer("guest")
        room = registry.create_room(host, "escape")
        registry.join_room(guest, room["match_code"])

        move_message = {"type": "move", "packet": {"turn_index": 0}}
        registry.forward("host", move_message)
        self.assertEqual(guest_inbox[-1], move_message)

        ack_message = {"type": "ack", "resulting_state_hash": "abc"}
        registry.forward("guest", ack_message)
        self.assertEqual(host_inbox[-1], ack_message)

    def test_disconnect_notifies_peer_and_cleans_room(self):
        registry = RoomRegistry(random.Random(5))
        host, host_inbox = self._peer("host")
        guest, _guest_inbox = self._peer("guest")
        room = registry.create_room(host, "escape")
        registry.join_room(guest, room["match_code"])

        registry.disconnect("guest")

        self.assertEqual(host_inbox[-1]["type"], "peer_left")
        self.assertNotIn(room["match_code"], registry.rooms)


if __name__ == "__main__":
    unittest.main()
