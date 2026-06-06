import 'dart:math';

/// Utility class that generates starting FEN strings for Scrambit game variants.
class ScrambitVariants {
  static const String _standard =
      'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';

  /// Returns a starting FEN string for the given [variant].
  ///
  /// Supported variants:
  /// - `'standard'`  – normal chess
  /// - `'scrambit'`  – Chess960 / Fischer Random (SP 0-959)
  /// - `'chaos'`     – both back ranks fully randomised (no Chess960 constraints)
  /// - `'superChaos'`– white and black pieces mixed across BOTH back ranks
  static String generateFen(String variant) {
    switch (variant) {
      case 'standard':
        return _standard;
      case 'scrambit':
        return _chess960Fen();
      case 'chaos':
        return _chaosFen();
      case 'superChaos':
        return _superChaosFen();
      default:
        return _standard;
    }
  }

  // ─── Chess960 ────────────────────────────────────────────────────────────

  /// Generates a valid Chess960 starting FEN using a random SP number (0-959).
  static String _chess960Fen() {
    final rng = Random();
    final sp = rng.nextInt(960);
    final rank = _chess960Rank(sp);
    final whiteRank = rank.toUpperCase();
    final blackRank = rank; // already lowercase
    // Castling rights are '-' because Chess960 castling notation differs from
    // standard and the chess library used in this project does not support it.
    return '$blackRank/pppppppp/8/8/8/8/PPPPPPPP/$whiteRank w - - 0 1';
  }

  /// Returns the 8-character back-rank string (lowercase) for the given SP
  /// number (0-959) using the standard Chess960 derivation algorithm.
  ///
  /// Algorithm:
  ///   N1 = sp % 4       → light-square bishop column index (0-3 → files b,d,f,h)
  ///   N2 = (sp/4) % 4   → dark-square bishop column index  (0-3 → files a,c,e,g)
  ///   N3 = (sp/16) % 6  → queen position among 6 remaining empty squares
  ///   N4 = sp/96        → knight arrangement (0-9, 10 combinations)
  ///   Remaining 3 squares → R K R (king guaranteed between the rooks)
  static String _chess960Rank(int sp) {
    final List<String?> rank = List.filled(8, null);

    // Step 1: Light-square bishop — odd files: index 1,3,5,7
    final int n1 = sp % 4;
    rank[n1 * 2 + 1] = 'b';

    // Step 2: Dark-square bishop — even files: index 0,2,4,6
    final int n2 = (sp ~/ 4) % 4;
    rank[n2 * 2] = 'b';

    // Step 3: Queen in the nth empty square (0-indexed)
    final int n3 = (sp ~/ 16) % 6;
    _placeInEmptySlot(rank, n3, 'q');

    // Step 4: Knights — 10 combinations of 2 positions in 5 remaining slots.
    // Table maps N4 (0-9) to (slot_a, slot_b) using the official Chess960 table.
    const List<List<int>> knightTable = [
      [0, 1], [0, 2], [0, 3], [0, 4],
      [1, 2], [1, 3], [1, 4],
      [2, 3], [2, 4],
      [3, 4],
    ];
    final int n4 = sp ~/ 96; // guaranteed 0-9 since sp < 960
    final kPos = knightTable[n4];
    // Place both knights by their index in the current empty-slot list.
    // We collect all empty indices first so both placements reference
    // the SAME pre-placement snapshot.
    final emptySlots = _emptyIndices(rank);
    rank[emptySlots[kPos[0]]] = 'n';
    rank[emptySlots[kPos[1]]] = 'n';

    // Step 5: Remaining 3 squares → R K R (order guarantees king between rooks)
    final remaining = _emptyIndices(rank);
    assert(remaining.length == 3, 'Expected 3 empty slots, got ${remaining.length}');
    rank[remaining[0]] = 'r';
    rank[remaining[1]] = 'k';
    rank[remaining[2]] = 'r';

    return rank.cast<String>().join();
  }

  /// Returns a list of indices where [rank] currently has a null value.
  static List<int> _emptyIndices(List<String?> rank) {
    final result = <int>[];
    for (int i = 0; i < rank.length; i++) {
      if (rank[i] == null) result.add(i);
    }
    return result;
  }

  // ─── Chaos ───────────────────────────────────────────────────────────────

  /// Both back ranks get a completely random arrangement of standard pieces.
  /// No Chess960 constraints. No castling.
  static String _chaosFen() {
    const pieces = ['r', 'n', 'b', 'q', 'k', 'b', 'n', 'r'];
    final blackRank = _shuffle(List<String>.from(pieces)).join();
    final whiteRank = blackRank.toUpperCase();
    return '$blackRank/pppppppp/8/8/8/8/PPPPPPPP/$whiteRank w - - 0 1';
  }

  // ─── Super Chaos ─────────────────────────────────────────────────────────

  /// Both back ranks (rank 8 and rank 1) receive a random mix of white and
  /// black pieces.  The full pool of 16 pieces (8 white + 8 black) is shuffled
  /// and split between the two ranks.  No castling.
  static String _superChaosFen() {
    final pool = <String>[
      'R', 'N', 'B', 'Q', 'K', 'B', 'N', 'R', // white pieces
      'r', 'n', 'b', 'q', 'k', 'b', 'n', 'r', // black pieces
    ];
    final shuffled = _shuffle(pool);
    final rank8 = shuffled.sublist(0, 8).join(); // top of board (row 8)
    final rank1 = shuffled.sublist(8, 16).join(); // bottom of board (row 1)
    return '$rank8/pppppppp/8/8/8/8/PPPPPPPP/$rank1 w - - 0 1';
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  /// Places [piece] at the [n]th currently-null slot in [rank] (0-indexed).
  static void _placeInEmptySlot(List<String?> rank, int n, String piece) {
    int empty = 0;
    for (int i = 0; i < rank.length; i++) {
      if (rank[i] == null) {
        if (empty == n) {
          rank[i] = piece;
          return;
        }
        empty++;
      }
    }
  }

  /// Fisher-Yates shuffle — returns a new shuffled copy of [list].
  static List<T> _shuffle<T>(List<T> list) {
    final rng = Random();
    final copy = List<T>.from(list);
    for (int i = copy.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = copy[i];
      copy[i] = copy[j];
      copy[j] = tmp;
    }
    return copy;
  }
}
