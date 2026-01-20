import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:convert'; // 👈 Needed for JSON decode
import 'udp_service.dart';

class HexagonGameArea extends StatefulWidget {
  final int level;
  const HexagonGameArea({super.key, required this.level});
  @override
  _HexagonGameAreaState createState() => _HexagonGameAreaState();
}

class _HexagonGameAreaState extends State<HexagonGameArea> with SingleTickerProviderStateMixin {
  late int gridSize;
  late int winScore;
  late int candyTypes;
  late int rockType;
  late List<List<int>> grid;
  late int score;
  late bool hasWon;
  late UdpService udpService;
  String? clue;
  String? storedClue;

  final List<String> candyImages = [
    'assets/candy_0.png',
    'assets/candy_1.png',
    'assets/candy_2.png',
    'assets/candy_3.png',
    'assets/candy_4.png',
    'assets/candy_5.png',
    'assets/candy_6.png',
  ];

  int? selectedX, selectedY;

  @override
  void initState() {
    super.initState();
    gridSize = 6 + widget.level - 1;
    winScore = 100 + (widget.level - 1) * 50;
    candyTypes = 4 + (widget.level - 1);
    rockType = -2 - (widget.level - 1);
    score = 0;
    hasWon = false;
    clue = null;
    storedClue = null;
    _initGrid();
    _initUdp();
  }

  void _initUdp() {
    udpService = UdpService();
    udpService.initSocket(
      listen: true,
      onMessageReceived: (rawMsg) {
        try {
          final msg = jsonDecode(rawMsg);
          if (msg is Map<String, dynamic>) {
            final type = msg['type'];
            final levelRaw = msg['level'];
            final levelFromMsg = levelRaw is int ? levelRaw : int.tryParse(levelRaw.toString());

            if (type == 'clue' && levelFromMsg == widget.level) {
              final newClue = msg['clues']?['C'];
              if (newClue != null) {
                if (hasWon) {
                  setState(() {
                    clue = newClue;
                  });
                } else {
                  storedClue = newClue;
                }
              }
            }
          }
        } catch (e) {
          print('❌ UDP parsing error: $e');
        }
      },
    );
  }

  void _initGrid() {
    final rand = math.Random();
    grid = List.generate(gridSize, (_) => List.generate(gridSize, (_) => rand.nextInt(candyTypes)));
  }

  void _swap(int x1, int y1, int x2, int y2) {
    if (hasWon) return;
    setState(() {
      final t = grid[y1][x1];
      grid[y1][x1] = grid[y2][x2];
      grid[y2][x2] = t;
      _checkMatches();
    });
  }

  void _checkMatches() {
    final toClear = <List<int>>[];
    for (int y = 0; y < gridSize; y++) {
      for (int x = 0; x < gridSize - 2; x++) {
        int v = grid[y][x];
        if (v >= 0 && v == grid[y][x + 1] && v == grid[y][x + 2]) {
          toClear.add([x, y]);
          toClear.add([x + 1, y]);
          toClear.add([x + 2, y]);
        }
      }
    }
    for (int x = 0; x < gridSize; x++) {
      for (int y = 0; y < gridSize - 2; y++) {
        int v = grid[y][x];
        if (v >= 0 && v == grid[y + 1][x] && v == grid[y + 2][x]) {
          toClear.add([x, y]);
          toClear.add([x, y + 1]);
          toClear.add([x, y + 2]);
        }
      }
    }

    if (toClear.isNotEmpty) {
      setState(() {
        for (var pos in toClear) {
          grid[pos[1]][pos[0]] = -1;
        }
        score += toClear.length * 1;
        if (score >= winScore && !hasWon) {
          hasWon = true;
          if (storedClue != null) {
            clue = storedClue;
          }
        }
        _dropCandies();
      });
    }
  }

  void _dropCandies() {
    final rand = math.Random();
    for (int x = 0; x < gridSize; x++) {
      for (int y = gridSize - 1; y >= 0; y--) {
        if (grid[y][x] == -1) {
          int k = y;
          while (k > 0 && grid[k][x] == -1) {
            grid[k][x] = grid[k - 1][x];
            k--;
          }
          grid[k][x] = rand.nextInt(candyTypes);
        }
      }
    }
  }

  @override
  void dispose() {
    udpService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (grid.isEmpty) return const SizedBox.shrink();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Score: $score / $winScore', style: const TextStyle(fontSize: 20, color: Colors.white)),
        const SizedBox(height: 8),
        SizedBox(
          width: gridSize * 40,
          height: gridSize * 40,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: gridSize,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: gridSize * gridSize,
            itemBuilder: (context, idx) {
              int x = idx % gridSize, y = idx ~/ gridSize;
              int v = grid[y][x];
              return GestureDetector(
                onTap: () {
                  if (hasWon) return;
                  setState(() {
                    if (selectedX == null) {
                      selectedX = x;
                      selectedY = y;
                    } else {
                      if ((selectedX! - x).abs() + (selectedY! - y).abs() == 1) {
                        _swap(selectedX!, selectedY!, x, y);
                      }
                      selectedX = null;
                      selectedY = null;
                    }
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    border: Border.all(
                      color: (selectedX == x && selectedY == y) ? Colors.white : Colors.grey,
                      width: (selectedX == x && selectedY == y) ? 3 : 1,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: v >= 0
                      ? Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Image.asset(
                            candyImages[v % candyImages.length],
                            fit: BoxFit.contain,
                          ),
                        )
                      : const Icon(Icons.clear, color: Colors.white),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (hasWon)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade700,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text('🎉 You Win! 🎉', style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(
                  clue ?? 'Clue will appear here when broadcasted.',
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
