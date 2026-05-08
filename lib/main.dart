import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';

const Color backgroundColor = Color(0xFF111111);
const Color surfaceColor = Color(0xFF161616);
const Color accentColor = Color(0xFFE2B714);
const Color surfaceBorder = Color(0xFF2A2A2A);
const double cardRadius = 24;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: backgroundColor,
        primaryColor: accentColor,
        colorScheme: ThemeData.dark().colorScheme.copyWith(
          primary: accentColor,
          secondary: accentColor,
        ),
        textTheme: GoogleFonts.spaceGroteskTextTheme(
          ThemeData.dark().textTheme,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final controller = TextEditingController();

  String generateText() {
    final words = [
      'fast',
      'type',
      'race',
      'keyboard',
      'speed',
      'flutter',
      'code',
      'fire',
      'logic',
      'brain',
      'focus',
      'winner',
    ];
    words.shuffle();
    return words.take(20).join(' ');
  }

  String generateRoomCode() {
    return Random().nextInt(1000000).toString().padLeft(6, '0');
  }

  Future<String> generateUniqueRoomCode() async {
    for (int attempt = 0; attempt < 10; attempt++) {
      final code = generateRoomCode();
      final doc = await FirebaseFirestore.instance
          .collection('rooms')
          .doc(code)
          .get();
      if (!doc.exists) {
        return code;
      }
    }
    throw Exception('Could not generate a unique room code. Please try again.');
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.grey[900],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
    );
  }

  Future<void> createRoom() async {
    try {
      final roomId = await generateUniqueRoomCode();
      final text = generateText();

      await FirebaseFirestore.instance.collection('rooms').doc(roomId).set({
        'text': text,
        'winner': '',
        'roomCode': roomId,
        'createdAt': DateTime.now(),
      });

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'Room Created',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Share this code with your opponent:\n$roomId',
            style: const TextStyle(color: Colors.white70),
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: backgroundColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GameScreen(roomId: roomId, playerId: 'p1'),
                  ),
                );
              },
              child: const Text('Start Race'),
            ),
          ],
        ),
      );
    } catch (e) {
      showMessage('Unable to create room. Please try again.');
    }
  }

  Future<void> joinRoom() async {
    final roomId = controller.text.trim();

    if (roomId.isEmpty) {
      showMessage('Enter a room code to join.');
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('rooms')
          .doc(roomId)
          .get();

      if (!doc.exists) {
        showMessage('Room not found');
        return;
      }

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GameScreen(roomId: roomId, playerId: 'p2'),
        ),
      );
    } catch (e) {
      showMessage('Unable to join room. Please check your connection.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'TYPE RUSH',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Challenge a friend to a clean typing duel.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 520),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(cardRadius),
                    border: Border.all(color: surfaceBorder),
                    boxShadow: [
                      BoxShadow(
                        color: const Color.fromARGB(89, 0, 0, 0),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Race with real-time accuracy.',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 28),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: backgroundColor,
                          minimumSize: const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          elevation: 0,
                        ),
                        onPressed: createRoom,
                        child: Text(
                          'Create Private Room',
                          style: GoogleFonts.spaceGrotesk(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: Divider(color: Colors.white12, thickness: 1),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                color: Colors.white54,
                                letterSpacing: 1.4,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(color: Colors.white12, thickness: 1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildRoomCodeField(),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white12),
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          elevation: 0,
                        ),
                        onPressed: joinRoom,
                        child: Text(
                          'Join Room',
                          style: GoogleFonts.spaceGrotesk(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoomCodeField() {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: Colors.white, letterSpacing: 1.8),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF111111),
        hintText: 'Enter room code',
        hintStyle: TextStyle(color: Colors.white38),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: const Color.fromARGB(230, 226, 183, 20),
          ),
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final String roomId;
  final String playerId;

  const GameScreen({super.key, required this.roomId, required this.playerId});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  String input = '';
  String text = '';
  String winner = '';
  bool dialogShown = false;
  Timer? timer;
  int progress = 0;

  String get playerLabel => widget.playerId == 'p1' ? 'PLAYER 1' : 'PLAYER 2';

  @override
  void initState() {
    super.initState();

    FirebaseFirestore.instance
        .collection('rooms')
        .doc(widget.roomId)
        .snapshots()
        .listen((snapshot) {
          if (snapshot.exists) {
            final String newWinner = snapshot['winner'] as String;
            setState(() {
              text = snapshot['text'] as String;
              winner = newWinner;
            });

            if (newWinner.isNotEmpty && !dialogShown) {
              dialogShown = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                _showWinnerDialog(newWinner);
              });
            }
          }
        });

    timer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      updateProgress();
    });
  }

  Future<void> updateProgress() async {
    if (text.isEmpty || winner.isNotEmpty) return;

    int correct = 0;
    for (int i = 0; i < input.length && i < text.length; i++) {
      if (input[i] == text[i]) correct++;
    }

    final int newProgress = ((correct / text.length) * 100).floor();

    if (newProgress != progress) {
      setState(() => progress = newProgress);

      await FirebaseFirestore.instance
          .collection('rooms')
          .doc(widget.roomId)
          .collection('players')
          .doc(widget.playerId)
          .set({'progress': progress});

      if (progress >= 100) {
        await FirebaseFirestore.instance
            .collection('rooms')
            .doc(widget.roomId)
            .update({'winner': widget.playerId});
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _showWinnerDialog(String winnerId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Dialog(
          backgroundColor: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.emoji_events, color: accentColor, size: 56),
                const SizedBox(height: 18),
                Text(
                  'Game Over',
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Player $winnerId has crossed the finish line.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, height: 1.4),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: backgroundColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Nice!',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<TextSpan> buildTextSpans() {
    final spans = <TextSpan>[];

    for (int i = 0; i < text.length; i++) {
      final bool hasTyped = i < input.length;
      final bool isCurrent = i == input.length && input.length < text.length;
      final Color color;

      if (hasTyped) {
        color = input[i] == text[i] ? Colors.white : const Color(0xFFFF5A5A);
      } else if (isCurrent) {
        color = accentColor;
      } else {
        color = Colors.white38;
      }

      spans.add(
        TextSpan(
          text: text[i],
          style: TextStyle(color: color, fontSize: 20, height: 1.6),
        ),
      );
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            children: [
              _buildTopBar(),
              const SizedBox(height: 26),
              Expanded(child: _buildTypingArea()),
              _buildInputSection(),
              const SizedBox(height: 22),
              _buildProgressSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: surfaceBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ROOM CODE',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 11,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.roomId,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'YOU ARE',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 11,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                playerLabel,
                style: const TextStyle(
                  color: accentColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypingArea() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: surfaceBorder),
      ),
      child: text.isEmpty
          ? Center(
              child: Text(
                'Waiting for text…',
                style: TextStyle(color: Colors.white38, fontSize: 18),
              ),
            )
          : SingleChildScrollView(
              child: RichText(
                textAlign: TextAlign.left,
                text: TextSpan(children: buildTextSpans()),
              ),
            ),
    );
  }

  Widget _buildInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Type the text above',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 12),
        TextField(
          enabled: winner.isEmpty,
          cursorColor: accentColor,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            letterSpacing: 1.1,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF121212),
            hintText: winner.isEmpty ? 'Start typing...' : 'Race finished',
            hintStyle: const TextStyle(color: Colors.white24),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 18,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: Colors.white12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(color: Colors.white12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide(
                color: const Color.fromARGB(230, 226, 183, 20),
              ),
            ),
          ),
          onChanged: (val) => setState(() => input = val),
        ),
      ],
    );
  }

  Widget _buildProgressSection() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('rooms')
          .doc(widget.roomId)
          .collection('players')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        int p1 = 0;
        int p2 = 0;
        for (final doc in snapshot.data!.docs) {
          if (doc.id == 'p1') {
            p1 = doc.data()['progress'] ?? 0;
          }
          if (doc.id == 'p2') {
            p2 = doc.data()['progress'] ?? 0;
          }
        }

        return Column(
          children: [
            _buildProgressCard('PLAYER 1', p1, widget.playerId == 'p1'),
            const SizedBox(height: 14),
            _buildProgressCard('PLAYER 2', p2, widget.playerId == 'p2'),
          ],
        );
      },
    );
  }

  Widget _buildProgressCard(String name, int value, bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: active
              ? const Color.fromARGB(179, 226, 183, 20)
              : surfaceBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                '$value%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: LinearProgressIndicator(
              value: value / 100,
              minHeight: 10,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
        ],
      ),
    );
  }
}
