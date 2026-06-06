import 'package:chess/chess.dart' as chesslib;
import 'package:equatable/equatable.dart';
import 'package:scrambitflutter2/models/user_model.dart';

class Game extends Equatable {
  final Map<String, User> players;
  final String status;
  final String currentMove;
  final String fen;
  final bool isCheckmate;
  final bool isDraw;
  final User? winner;
  final String gameVariant;

  const Game({
    required this.players,
    required this.status,
    required this.currentMove,
    required this.fen,
    this.isCheckmate = false,
    this.isDraw = false,
    this.winner,
    this.gameVariant = 'standard',
  });

  factory Game.fromRTDB(Map<String, dynamic> data) {
    Map<String, User> players = {};

    //print('from Game.fromRTDB: ${data['game'].toString()}');

    data['game']['players'].forEach((key, value) {
      players[key] = User.fromRTDB(Map<String, dynamic>.from({
        'username': value['username'],
        'color': value['color'],
        'uuid': value['uuid'],
      }));
    });

    User? winner;
    if (data['game']['winner'] != null) {
      winner = User.fromRTDB(Map<String, dynamic>.from(data['game']['winner']));
    }

    return Game(
      players: players,
      status: data['game']['status'],
      currentMove: data['game']['current_move'],
      fen: data['game']['fen'],
      isCheckmate: data['game']['is_checkmate'],
      isDraw: data['game']['is_draw'],
      winner: winner,
      gameVariant: data['game']['game_variant'] as String? ?? 'standard',
    );

    //data[roomId]['game']
  }

  Game copyWith({
    Map<String, User>? players,
    String? status,
    String? currentMove,
    String? fen,
    bool? isCheckmate,
    bool? isDraw,
    User? winner,
    String? gameVariant,
  }) {
    return Game(
      players: players ?? this.players,
      status: status ?? this.status,
      currentMove: currentMove ?? this.currentMove,
      fen: fen ?? this.fen,
      isCheckmate: isCheckmate ?? this.isCheckmate,
      isDraw: isDraw ?? this.isDraw,
      winner: winner ?? this.winner,
      gameVariant: gameVariant ?? this.gameVariant,
    );
  }

  Map<String, dynamic> toJson() {
    try {
      return {
        'players': players.map((key, user) => MapEntry(key, user.toJson())),
        'status': status,
        'current_move': currentMove,
        'fen': fen,
        'is_checkmate': isCheckmate,
        'is_draw': isDraw,
        'winner': winner?.toJson(includeColor: false),
        'game_variant': gameVariant,
      };
    } on Exception catch (e) {
      print('Game.toJson Exceptio?: ${e.toString()}');
      throw Exception('Game.toJson Exceptio?: ${e.toString()}');
    }
  }

  @override
  List<Object?> get props =>
      [players, status, currentMove, fen, isCheckmate, isDraw, winner, gameVariant];
}
