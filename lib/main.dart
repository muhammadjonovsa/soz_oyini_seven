import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const WordQuestApp());
}

class WordQuestApp extends StatelessWidget {
  const WordQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Word Quest',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD2691E),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF3A1706),
      ),
      home: const WordGameScreen(),
    );
  }
}

class WordGameScreen extends StatefulWidget {
  const WordGameScreen({super.key});

  @override
  State<WordGameScreen> createState() => _WordGameScreenState();
}

class _WordGameScreenState extends State<WordGameScreen> {
  static const levels = [
    Level(
      letters: ['S', 'A', 'L', 'O', 'M'],
      validWords: ['SALOM', 'OLMA', 'MOL', 'SOL', 'OLA'],
      difficulty: 2,
    ),

    Level(
      letters: ['B', 'O', 'R', 'I', 'S'],
      validWords: ['BORIS', 'BOR', 'SIR', 'RIS', 'ORB'],
      difficulty: 2,
    ),

    Level(
      letters: ['T', 'E', 'L', 'E', 'F'],
      validWords: ['TELEF', 'ELF', 'TEL', 'FEL'],
      difficulty: 2,
    ),

    Level(
      letters: ['Q', 'A', 'L', 'A', 'M'],
      validWords: ['QALAM', 'ALA', 'MAL', 'LAM'],
      difficulty: 2,
    ),

    Level(
      letters: ['D', 'A', 'R', 'S', 'T'],
      validWords: ['DARST', 'DARS', 'TAR', 'SAR'],
      difficulty: 2,
    ),

    Level(
      letters: ['K', 'I', 'T', 'O', 'B'],
      validWords: ['KITOB', 'TOK', 'BIT', 'OBI'],
      difficulty: 2,
    ),

    Level(
      letters: ['O', 'Y', 'N', 'A', 'K'],
      validWords: ['OYNAK', 'OYNA', 'YON', 'AKN'],
      difficulty: 2,
    ),

    Level(
      letters: ['B', 'A', 'H', 'O', 'R'],
      validWords: ['BAHOR', 'BOR', 'HAR', 'OBA'],
      difficulty: 2,
    ),

    Level(
      letters: ['I', 'S', 'H', 'L', 'A'],
      validWords: ['ISHLA', 'ISH', 'HAL', 'ALI'],
      difficulty: 2,
    ),

    Level(
      letters: ['Y', 'O', 'L', 'D', 'U'],
      validWords: ['YOLDU', 'YOL', 'DUO', 'OLD'],
      difficulty: 2,
    ),

  ];

  late Level currentLevel;
  final foundWords = <String>{};
  String currentWord = '';
  int score = 0;
  int currentLevelIndex = 0;

  @override
  void initState() {
    super.initState(); 
    _loadLevel(0);
  }

  void _loadLevel(int index) {
    setState(() {
      currentLevelIndex = index;
      currentLevel = levels[index];
      foundWords.clear();
      currentWord = '';
      score = 0;
    });
  }

  void _addLetter(String letter) {
    if (currentWord.length >= 10) return;
    HapticFeedback.lightImpact();
    setState(() => currentWord += letter);
  }

  void _removeLast() {
    if (currentWord.isEmpty) return;
    HapticFeedback.mediumImpact();
    setState(() => currentWord = currentWord.substring(0, currentWord.length - 1));
  }

  void _clear() {
    HapticFeedback.vibrate();
    setState(() => currentWord = '');
  }

  void _submit() {
    final word = currentWord.trim().toUpperCase();
    if (word.isEmpty) return;

    if (currentLevel.validWords.contains(word)) {
      if (foundWords.add(word)) {
        score += word.length * 10 + (word.length >= 5 ? 30 : 0);
        HapticFeedback.heavyImpact();
      }
    }

    setState(() => currentWord = '');
  }

  bool get isLevelCompleted => foundWords.length == currentLevel.validWords.length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Daraja ${currentLevelIndex + 1}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 22),
                        const SizedBox(width: 6),
                        Text(
                          "$score",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // Topilmagan/topilgan so‘zlar
                    _buildFoundWordsGrid(),

                    const SizedBox(height: 24),

                    // Joriy so‘z
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        currentWord.isEmpty ? "—" : currentWord,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 8,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Harflar doirasi
                    _buildLetterCircle(),

                    const SizedBox(height: 48),

                    // Tugmalar
                    _buildControls(),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: isLevelCompleted
          ? Padding(
        padding: const EdgeInsets.only(bottom: 40),
        child: FloatingActionButton.extended(
          onPressed: () {
            if (currentLevelIndex + 1 < levels.length) {
              _loadLevel(currentLevelIndex + 1);
            } else {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Tabriklaymiz! 🎉"),
                  content: Text("Barcha darajalarni o'tdingiz!\nBall: $score"),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _loadLevel(0);
                      },
                      child: const Text("Qayta o'ynash"),
                    ),
                  ],
                ),
              );
            }
          },
          label: const Text("Keyingi daraja"),
          icon: const Icon(Icons.arrow_forward),
          backgroundColor: Colors.amber.shade700,
        ),
      )
          : null,
    );
  }

  Widget _buildFoundWordsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const minWidth = 170.0;
          final crossAxisCount = (constraints.maxWidth / minWidth).floor().clamp(2, 4);

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: 3.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: currentLevel.validWords.length,
            itemBuilder: (context, index) {
              final word = currentLevel.validWords[index];
              final found = foundWords.contains(word);

              return Container(
                decoration: BoxDecoration(
                  color: found ? Colors.amber.shade400 : Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.15)),
                ),
                child: Center(
                  child: Text(
                    found ? word : "???",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: found ? const Color(0xFF3A1706) : Colors.white70,
                      letterSpacing: 2.1,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLetterCircle() {
    const double radius = 80.0;         // markazdan masofa
    const double buttonSize = 60.0;     // tugma o‘lchami

    return SizedBox(
      width: radius * 1.3 + buttonSize + 1,
      height: radius * 1.3 + buttonSize + 2,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: List.generate(currentLevel.letters.length, (i) {
          final angle = (i / currentLevel.letters.length) * 2 * math.pi - math.pi / 2;
          final x = radius * math.cos(angle);
          final y = radius * math.sin(angle);

          return Positioned(
            left: radius + x - buttonSize / 2,
            top: radius + y - buttonSize / 2,
            child: GestureDetector(
              onTap: () => _addLetter(currentLevel.letters[i]),
              child: Container(
                width: buttonSize,
                height: buttonSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.45),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    currentLevel.letters[i],
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF3A1706),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _controlButton(Icons.backspace_rounded, _removeLast, Colors.grey.shade800),
        const SizedBox(width: 50),
        _controlButton(Icons.check_circle_rounded, _submit, Colors.green.shade700, size: 88),
        const SizedBox(width: 50),
        _controlButton(Icons.clear_all_rounded, _clear, Colors.blueGrey.shade700),
      ],
    );
  }

  Widget _controlButton(IconData icon, VoidCallback onTap, Color color, {double size = 76}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.6), blurRadius: 12, offset: const Offset(0, 6)),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.55),
      ),
    );
  }
}

class Level {
  final List<String> letters;
  final List<String> validWords;
  final int difficulty;

  const Level({
    required this.letters,
    required this.validWords,
    required this.difficulty,
  });
}