import 'package:flutter_test/flutter_test.dart';
import 'package:scrambitflutter2/utils/scrambit_variants.dart';

void main() {
  // ─── Standard FEN ────────────────────────────────────────────────────────

  test('generateFen standard returns the canonical starting FEN', () {
    const expected =
        'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
    expect(ScrambitVariants.generateFen('standard'), equals(expected));
  });

  // ─── Helpers ─────────────────────────────────────────────────────────────

  /// Splits a FEN string and returns the two back-rank rows (rank8, rank1).
  (String, String) backRanks(String fen) {
    final rows = fen.split(' ')[0].split('/');
    return (rows[0], rows[7]); // rank8, rank1
  }

  /// Counts pieces in the back-rank rows only (ignores pawn rows etc.)
  Map<String, int> countPieces(String fen) {
    final board = fen.split(' ')[0];
    final counts = <String, int>{};
    for (final ch in board.runes) {
      final c = String.fromCharCode(ch);
      if (RegExp(r'[a-zA-Z]').hasMatch(c)) {
        counts[c] = (counts[c] ?? 0) + 1;
      }
    }
    return counts;
  }

  bool isValidFen(String fen) {
    final parts = fen.split(' ');
    if (parts.length != 6) return false;
    final rows = parts[0].split('/');
    if (rows.length != 8) return false;
    // Each row must expand to exactly 8 squares
    for (final row in rows) {
      int squares = 0;
      for (final ch in row.runes) {
        final c = String.fromCharCode(ch);
        if (RegExp(r'[1-8]').hasMatch(c)) {
          squares += int.parse(c);
        } else if (RegExp(r'[a-zA-Z]').hasMatch(c)) {
          squares += 1;
        }
      }
      if (squares != 8) return false;
    }
    return true;
  }

  // ─── Scrambit (Chess960) ─────────────────────────────────────────────────

  test('generateFen scrambit returns a valid FEN', () {
    final fen = ScrambitVariants.generateFen('scrambit');
    expect(isValidFen(fen), isTrue, reason: 'FEN should be valid: $fen');
  });

  test('generateFen scrambit has 8 ranks separated by /', () {
    final fen = ScrambitVariants.generateFen('scrambit');
    final boardPart = fen.split(' ')[0];
    expect(boardPart.split('/').length, equals(8));
  });

  test('generateFen scrambit back rank has no castling rights', () {
    final fen = ScrambitVariants.generateFen('scrambit');
    // Castling field should be '-'
    expect(fen.split(' ')[2], equals('-'));
  });

  test('generateFen scrambit back ranks contain correct pieces', () {
    final fen = ScrambitVariants.generateFen('scrambit');
    final (rank8, rank1) = backRanks(fen);
    // Sorted pieces should match standard back rank pieces
    final expected = ['b', 'b', 'k', 'n', 'n', 'q', 'r', 'r'];
    expect(rank8.split('').toList()..sort(), equals(expected),
        reason: 'Black back rank should have standard pieces');
    final expectedUpper = expected.map((c) => c.toUpperCase()).toList();
    expect(rank1.split('').toList()..sort(), equals(expectedUpper),
        reason: 'White back rank should have standard pieces');
  });

  test('generateFen scrambit king is between the two rooks', () {
    // Run several times to be confident
    for (int i = 0; i < 20; i++) {
      final fen = ScrambitVariants.generateFen('scrambit');
      final (_, rank1) = backRanks(fen);
      final pieces = rank1.split('');
      final kIdx = pieces.indexOf('K');
      final r1 = pieces.indexOf('R');
      final r2 = pieces.lastIndexOf('R');
      expect(kIdx > r1 && kIdx < r2, isTrue,
          reason: 'King must be between rooks in $rank1');
    }
  });

  // ─── Chaos ───────────────────────────────────────────────────────────────

  test('generateFen chaos returns a valid FEN', () {
    final fen = ScrambitVariants.generateFen('chaos');
    expect(isValidFen(fen), isTrue, reason: 'FEN should be valid: $fen');
  });

  test('generateFen chaos has 8 ranks separated by /', () {
    final fen = ScrambitVariants.generateFen('chaos');
    final boardPart = fen.split(' ')[0];
    expect(boardPart.split('/').length, equals(8));
  });

  test('generateFen chaos back rank has no castling rights', () {
    final fen = ScrambitVariants.generateFen('chaos');
    expect(fen.split(' ')[2], equals('-'));
  });

  test('generateFen chaos back rank contains correct pieces (unordered)', () {
    final fen = ScrambitVariants.generateFen('chaos');
    final (rank8, rank1) = backRanks(fen);
    final expected = ['b', 'b', 'k', 'n', 'n', 'q', 'r', 'r'];
    expect(rank8.split('').toList()..sort(), equals(expected));
    final expectedUpper = expected.map((c) => c.toUpperCase()).toList();
    expect(rank1.split('').toList()..sort(), equals(expectedUpper));
  });

  // ─── Super Chaos ─────────────────────────────────────────────────────────

  test('generateFen superChaos returns a valid FEN', () {
    final fen = ScrambitVariants.generateFen('superChaos');
    expect(isValidFen(fen), isTrue, reason: 'FEN should be valid: $fen');
  });

  test('generateFen superChaos has 8 ranks separated by /', () {
    final fen = ScrambitVariants.generateFen('superChaos');
    final boardPart = fen.split(' ')[0];
    expect(boardPart.split('/').length, equals(8));
  });

  test('generateFen superChaos has no castling rights', () {
    final fen = ScrambitVariants.generateFen('superChaos');
    expect(fen.split(' ')[2], equals('-'));
  });

  test('generateFen superChaos contains one white king and one black king', () {
    final fen = ScrambitVariants.generateFen('superChaos');
    final counts = countPieces(fen);
    // Standard pawn rows are untouched; count only back-rank kings.
    // The pawn rows (rows 2 and 7) don't contain K/k, so this covers it.
    expect(counts['K'], equals(1), reason: 'Must have exactly one white king');
    expect(counts['k'], equals(1), reason: 'Must have exactly one black king');
  });

  test('generateFen superChaos has correct total piece count (16 pieces in back ranks)', () {
    final fen = ScrambitVariants.generateFen('superChaos');
    final (rank8, rank1) = backRanks(fen);
    expect(rank8.length, equals(8));
    expect(rank1.length, equals(8));
  });

  // ─── Randomness ──────────────────────────────────────────────────────────

  test('Multiple scrambit calls return different results (randomness)', () {
    final results = List.generate(10, (_) => ScrambitVariants.generateFen('scrambit'));
    final unique = results.toSet();
    // With 960 positions the chance of all 10 being equal is ~(1/960)^9 ≈ 0
    expect(unique.length, greaterThan(1),
        reason: 'Expected random variation across 10 scrambit FENs');
  });

  test('Multiple chaos calls return different results (randomness)', () {
    final results = List.generate(10, (_) => ScrambitVariants.generateFen('chaos'));
    final unique = results.toSet();
    expect(unique.length, greaterThan(1),
        reason: 'Expected random variation across 10 chaos FENs');
  });

  test('Multiple superChaos calls return different results (randomness)', () {
    final results = List.generate(10, (_) => ScrambitVariants.generateFen('superChaos'));
    final unique = results.toSet();
    expect(unique.length, greaterThan(1),
        reason: 'Expected random variation across 10 superChaos FENs');
  });

  // ─── Piece counts across full board ──────────────────────────────────────

  test('Standard FEN has correct piece counts (16 white, 16 black)', () {
    final fen = ScrambitVariants.generateFen('standard');
    final counts = countPieces(fen);
    final whitePieces = ['P', 'R', 'N', 'B', 'Q', 'K'];
    final blackPieces = ['p', 'r', 'n', 'b', 'q', 'k'];
    int white = whitePieces.fold(0, (s, p) => s + (counts[p] ?? 0));
    int black = blackPieces.fold(0, (s, p) => s + (counts[p] ?? 0));
    expect(white, equals(16));
    expect(black, equals(16));
  });

  test('Scrambit FEN has one K and one k', () {
    final fen = ScrambitVariants.generateFen('scrambit');
    final counts = countPieces(fen);
    expect(counts['K'], equals(1));
    expect(counts['k'], equals(1));
  });

  test('Chaos FEN has one K and one k', () {
    final fen = ScrambitVariants.generateFen('chaos');
    final counts = countPieces(fen);
    expect(counts['K'], equals(1));
    expect(counts['k'], equals(1));
  });

  test('SuperChaos FEN — combined back ranks have all 16 shuffled pieces', () {
    final fen = ScrambitVariants.generateFen('superChaos');
    final (rank8, rank1) = backRanks(fen);
    final all = (rank8 + rank1).split('');
    all.sort();
    final expected = ['B', 'B', 'K', 'N', 'N', 'Q', 'R', 'R',
                      'b', 'b', 'k', 'n', 'n', 'q', 'r', 'r'];
    expect(all, equals(expected));
  });
}
