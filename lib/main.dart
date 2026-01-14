import 'dart:math';

import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SlotMachineScreen(),
    );
  }
}

class SlotMachineScreen extends StatelessWidget {
  const SlotMachineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0D),
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.40,
              child: Container(color: Colors.black54),
            ),
          ),
          const Align(
            alignment: Alignment.center,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: SlotMachineWidget(),
            ),
          ),
        ],
      ),
    );
  }
}

class SlotMachineWidget extends StatefulWidget {
  const SlotMachineWidget({super.key});

  @override
  State<SlotMachineWidget> createState() => _SlotMachineWidgetState();
}

class _SlotMachineWidgetState extends State<SlotMachineWidget>
    with TickerProviderStateMixin {
  final List<String> data = ['7', '7', '7', 'd', 'd', 'd', 'b', 'b', 'b'];
  List<String> showData = [];

  late final AnimationController _col0;
  late final AnimationController _col1;
  late final AnimationController _col2;

  late final AnimationController _spinBtn;

  bool _isSpinning = false;
  bool _isWin = false;

  static const double cellH = 88;
  static const double gap = 10;

  @override
  void initState() {
    super.initState();

    showData = randomArrange(data);

    _col0 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _col1 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _col2 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _spinBtn = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _col0.dispose();
    _col1.dispose();
    _col2.dispose();
    _spinBtn.dispose();
    super.dispose();
  }

  void showCenterMessage(String msg, bool isWin) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => _ToastOverlay(
        message: msg,
        isWin: isWin,
        onFinish: () {
          try {
            entry.remove();
          } catch (_) {}
        },
      ),
    );

    overlay.insert(entry);
  }

  List<String> randomArrange(List<String> data) {
    final list = List<String>.from(data);
    list.shuffle(Random());
    return list;
  }

  bool hasSameRowOrColumn(List<String> data) {
    if (data.length != 9) return false;

    for (int row = 0; row < 3; row++) {
      int i = row * 3;
      if (data[i] == data[i + 1] && data[i] == data[i + 2]) return true;
    }

    for (int col = 0; col < 3; col++) {
      if (data[col] == data[col + 3] && data[col] == data[col + 6]) return true;
    }

    return false;
  }

  void _rotateColumnUp(int col) {
    final top = showData[col];
    showData[col] = showData[col + 3];
    showData[col + 3] = showData[col + 6];
    showData[col + 6] = top;
  }

  AnimationController _controllerByCol(int col) {
    if (col == 0) return _col0;
    if (col == 1) return _col1;
    return _col2;
  }

  Future<void> reset() async {
    if (_isSpinning) return;

    _isSpinning = true;
    _isWin = false;
    _spinBtn.repeat(reverse: true);
    setState(() {});

    _col0.repeat();
    await Future.delayed(const Duration(milliseconds: 60));
    _col1.repeat();
    await Future.delayed(const Duration(milliseconds: 60));
    _col2.repeat();

    final rng = Random();
    final endAt = DateTime.now().add(const Duration(milliseconds: 900));

    while (DateTime.now().isBefore(endAt)) {
      _rotateColumnUp(0);
      if (rng.nextBool()) _rotateColumnUp(1);
      if (rng.nextInt(3) != 0) _rotateColumnUp(2);

      setState(() {});
      await Future.delayed(const Duration(milliseconds: 45));
    }

    _col0.stop();
    _col1.stop();
    _col2.stop();

    _col0.reset();
    _col1.reset();
    _col2.reset();

    showData = randomArrange(data);
    _isWin = hasSameRowOrColumn(showData);

    setState(() {});
    showCenterMessage(
      _isWin ? "🎉 You won 80% OFF on Skullcandy!" : "❌ Try next time!",
      _isWin,
    );

    if (_isWin) {
      await Future.delayed(const Duration(milliseconds: 800));
      _isWin = false;
      setState(() {});
    }

    _isSpinning = false;
    _spinBtn.stop();
    _spinBtn.reset();
    setState(() {});
  }

  Widget _buildSlotSymbol(String v) {
    if (v == '7') {
      return slotItem(
        child: const Text(
          "7",
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: Color(0xFFE21B66),
            shadows: [Shadow(color: Colors.white10, blurRadius: 10)],
          ),
        ),
      );
    } else if (v == 'd') {
      return slotItem(
        child: const Icon(
          Icons.diamond,
          color: Colors.lightBlueAccent,
          size: 32,
        ),
      );
    } else {
      return slotItem(
        child: const Icon(
          Icons.sports_baseball,
          color: Colors.yellowAccent,
          size: 30,
        ),
      );
    }
  }

  Widget _animatedCell({required int row, required int col}) {
    final index = row * 3 + col;
    final controller = _controllerByCol(col);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final dy = _isSpinning ? -(controller.value * (cellH + gap)) : 0.0;

        final winScale = _isWin
            ? (1.0 + (0.07 * sin(controller.value * 22)))
            : 1.0;

        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(scale: winScale, child: child),
        );
      },
      child: _buildSlotSymbol(showData[index]),
    );
  }

  Widget _spinButton() {
    return AnimatedBuilder(
      animation: _spinBtn,
      builder: (context, _) {
        final t = _spinBtn.value;

        final scale = _isSpinning ? (1.0 + (0.05 * t)) : 1.0;
        final glowOpacity = _isSpinning ? (0.22 + 0.22 * t) : 0.0;

        return Transform.scale(
          scale: scale,
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD54F), Color(0xFFFFC107)],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                const BoxShadow(
                  color: Colors.black38,
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
                BoxShadow(
                  color: const Color(0xFFFFD54F).withOpacity(glowOpacity),
                  blurRadius: 26,
                  spreadRadius: 2,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isSpinning)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.black.withOpacity(0.75),
                          ),
                        ),
                      ),
                    ),
                  Text(
                    _isSpinning ? "SPINNING..." : "SPIN",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.6,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE21B66),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white12, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 40,
              offset: Offset(0, 15),
            ),
          ],
        ),
        child: Stack(
          children: [
            if (_isWin)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: _isWin ? 1 : 0,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        gradient: LinearGradient(
                          colors: [
                            Colors.yellow.withOpacity(0.20),
                            Colors.transparent,
                            Colors.greenAccent.withOpacity(0.12),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 350),
                          tween: Tween(begin: 0.7, end: 1.15),
                          curve: Curves.elasticOut,
                          builder: (context, val, child) =>
                              Transform.scale(scale: val, child: child),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.emoji_events,
                                color: Colors.yellow,
                                size: 70,
                              ),
                              SizedBox(height: 10),
                              Text(
                                "JACKPOT!",
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 2,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black45,
                                      blurRadius: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 18,
              right: 18,
              top: 16,
              child: Container(
                height: 88,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F0F12),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: Colors.white12),
                ),
              ),
            ),
            Positioned(
              top: 4,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.orange.withOpacity(0.9),
                          Colors.pink.withOpacity(0.6),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.card_giftcard,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A0D12),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.pinkAccent, width: 2),
                    ),
                    child: const Text(
                      "win the jackpot or get 80% off on\nSkullcandy headphones",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              top: 150,
              child: Container(
                height: 340,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF140D12),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: Colors.white10, width: 1.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: GridView.builder(
                    itemCount: 9,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          mainAxisExtent: cellH,
                        ),
                    itemBuilder: (context, index) {
                      final row = index ~/ 3;
                      final col = index % 3;
                      return _animatedCell(row: row, col: col);
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 60,
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _isSpinning ? null : reset,
                      child: Opacity(
                        opacity: _isSpinning ? 0.70 : 1,
                        child: _spinButton(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: const Color(0xFFA46CFF),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black38,
                          blurRadius: 10,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.currency_rupee,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 22,
              right: 22,
              bottom: 10,
              child: Container(
                height: 30,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFBA0F4B),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: const [
                    Text(
                      "1/10 SPINS LEFT",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Spacer(),
                    Text(
                      "3,396 played",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToastOverlay extends StatefulWidget {
  final String message;
  final bool isWin;
  final VoidCallback onFinish;

  const _ToastOverlay({
    required this.message,
    required this.isWin,
    required this.onFinish,
  });

  @override
  State<_ToastOverlay> createState() => _ToastOverlayState();
}

class _ToastOverlayState extends State<_ToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();

    Future.delayed(const Duration(milliseconds: 1100), widget.onFinish);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.of(context).size.width * 0.82;

    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;

            final fadeIn = Curves.easeOut.transform((t / 0.18).clamp(0.0, 1.0));
            final fadeOut =
                1.0 -
                Curves.easeIn.transform(((t - 0.72) / 0.28).clamp(0.0, 1.0));
            final opacity = (fadeIn * fadeOut).clamp(0.0, 1.0);

            final scale =
                0.82 +
                (Curves.elasticOut.transform((t / 0.35).clamp(0.0, 1.0)) *
                    0.22);

            final slide =
                18 * (1 - Curves.easeOut.transform((t / 0.25).clamp(0.0, 1.0)));

            return Container(
              color: Colors.black.withOpacity(0.10 * opacity),
              child: Center(
                child: Transform.translate(
                  offset: Offset(0, slide),
                  child: Transform.scale(
                    scale: scale,
                    child: Opacity(
                      opacity: opacity,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxW),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            color: Colors.white.withOpacity(0.10),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black54,
                                blurRadius: 24,
                                offset: Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                widget.isWin
                                    ? Icons.card_giftcard
                                    : Icons.error_outline,
                                color: widget.isWin
                                    ? Colors.amber
                                    : Colors.redAccent,
                                size: 26,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  widget.message,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

Widget slotItem({required Widget child}) {
  return Container(
    decoration: BoxDecoration(
      color: const Color(0xFF121219),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Center(child: child),
  );
}
