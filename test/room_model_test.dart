import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/src/pigeon/mocks.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrambitflutter2/models/game_model.dart';
import 'package:scrambitflutter2/models/room_model.dart';
import 'package:scrambitflutter2/models/user_model.dart';

// Minimal RTDB map for a Room (no game).
Map<String, dynamic> _roomMap({String variant = 'standard'}) => {
      'room_id': 'room-abc',
      'room_name': 'TestRoom',
      'owner': {'username': 'alice', 'uuid': 'uuid-alice'},
      'guest': null,
      'game': null,
      'game_variant': variant,
    };

// Minimal RTDB map for a Room that has a Game nested inside.
Map<String, dynamic> _roomWithGameMap({String variant = 'scrambit'}) => {
      'room_id': 'room-xyz',
      'room_name': 'GameRoom',
      'owner': {'username': 'alice', 'uuid': 'uuid-alice'},
      'guest': {'username': 'bob', 'uuid': 'uuid-bob'},
      'game_variant': variant,
      'game': {
        'players': {
          'player1': {
            'username': 'alice',
            'uuid': 'uuid-alice',
            'color': 'white'
          },
          'player2': {
            'username': 'bob',
            'uuid': 'uuid-bob',
            'color': 'black'
          },
        },
        'status': 'started',
        'current_move': 'white',
        'fen': 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
        'is_checkmate': false,
        'is_draw': false,
        'winner': null,
        'game_variant': variant,
      },
    };

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  // ─── Room.fromRTDB ───────────────────────────────────────────────────────

  test('Room.fromRTDB correctly parses gameVariant = standard', () {
    final room = Room.fromRTDB(_roomMap());
    expect(room.gameVariant, equals('standard'));
    expect(room.roomId, equals('room-abc'));
  });

  test('Room.fromRTDB correctly parses gameVariant = scrambit', () {
    final room = Room.fromRTDB(_roomMap(variant: 'scrambit'));
    expect(room.gameVariant, equals('scrambit'));
  });

  test('Room.fromRTDB defaults gameVariant to standard when key is absent', () {
    final map = Map<String, dynamic>.from(_roomMap())
      ..remove('game_variant');
    final room = Room.fromRTDB(map);
    expect(room.gameVariant, equals('standard'));
  });

  // ─── Room.toJson ─────────────────────────────────────────────────────────

  test('Room.toJson includes game_variant key', () {
    final owner = User('alice', 'uuid-alice');
    final room = Room(
      owner: owner,
      roomName: 'TestRoom',
      roomId: 'room-abc',
      gameVariant: 'chaos',
    );
    final json = room.toJson();
    expect(json.containsKey('game_variant'), isTrue);
    expect(json['game_variant'], equals('chaos'));
  });

  // ─── Room.copyWith ───────────────────────────────────────────────────────

  test('Room.copyWith updates gameVariant', () {
    final owner = User('alice', 'uuid-alice');
    final room = Room(
      owner: owner,
      roomName: 'TestRoom',
      roomId: 'room-abc',
      gameVariant: 'standard',
    );
    final updated = room.copyWith(gameVariant: 'superChaos');
    expect(updated.gameVariant, equals('superChaos'));
    expect(updated.roomId, equals('room-abc')); // unchanged
  });

  test('Room.copyWith without gameVariant preserves existing variant', () {
    final owner = User('alice', 'uuid-alice');
    final room = Room(
      owner: owner,
      roomName: 'TestRoom',
      roomId: 'room-abc',
      gameVariant: 'chaos',
    );
    final updated = room.copyWith(roomName: 'NewName');
    expect(updated.gameVariant, equals('chaos'));
  });

  // ─── Game.fromRTDB ───────────────────────────────────────────────────────

  test('Game.fromRTDB correctly parses gameVariant', () {
    final roomMap = _roomWithGameMap(variant: 'scrambit');
    final game = Game.fromRTDB(roomMap);
    expect(game.gameVariant, equals('scrambit'));
  });

  test('Game.fromRTDB defaults gameVariant to standard when key is absent', () {
    final roomMap = _roomWithGameMap();
    // Remove game_variant from the nested game map
    (roomMap['game'] as Map<String, dynamic>).remove('game_variant');
    final game = Game.fromRTDB(roomMap);
    expect(game.gameVariant, equals('standard'));
  });

  // ─── Game.toJson ─────────────────────────────────────────────────────────

  test('Game.toJson includes game_variant key', () {
    final owner = User('alice', 'uuid-alice');
    owner.color = 'white';
    final guest = User('bob', 'uuid-bob');
    guest.color = 'black';
    final game = Game(
      players: {'player1': owner, 'player2': guest},
      status: 'started',
      currentMove: 'white',
      fen: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
      gameVariant: 'superChaos',
    );
    final json = game.toJson();
    expect(json.containsKey('game_variant'), isTrue);
    expect(json['game_variant'], equals('superChaos'));
  });

  // ─── Game.copyWith ───────────────────────────────────────────────────────

  test('Game.copyWith updates gameVariant', () {
    final owner = User('alice', 'uuid-alice');
    owner.color = 'white';
    final guest = User('bob', 'uuid-bob');
    guest.color = 'black';
    final game = Game(
      players: {'player1': owner, 'player2': guest},
      status: 'started',
      currentMove: 'white',
      fen: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
      gameVariant: 'standard',
    );
    final updated = game.copyWith(gameVariant: 'chaos');
    expect(updated.gameVariant, equals('chaos'));
    expect(updated.fen, equals(game.fen)); // unchanged
  });

  test('Game.copyWith without gameVariant preserves existing variant', () {
    final owner = User('alice', 'uuid-alice');
    owner.color = 'white';
    final guest = User('bob', 'uuid-bob');
    guest.color = 'black';
    final game = Game(
      players: {'player1': owner, 'player2': guest},
      status: 'started',
      currentMove: 'white',
      fen: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
      gameVariant: 'scrambit',
    );
    final updated = game.copyWith(currentMove: 'black');
    expect(updated.gameVariant, equals('scrambit'));
  });
}
