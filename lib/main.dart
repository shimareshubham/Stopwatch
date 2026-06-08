import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: selectedIndex == 0
          ? const StopwatchScreen()
          : const TimerScreen(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            label: 'Stopwatch',
          ),
          NavigationDestination(
            icon: Icon(Icons.hourglass_bottom),
            label: 'Timer',
          ),
        ],
      ),
    );
  }
}

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({super.key});

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> {
  final Stopwatch stopwatch = Stopwatch();
  Timer? timer;

  void startPause() {
    if (stopwatch.isRunning) {
      stopwatch.stop();
      timer?.cancel();
    } else {
      stopwatch.start();

      timer = Timer.periodic(
        const Duration(milliseconds: 30),
            (_) => setState(() {}),
      );
    }

    setState(() {});
  }

  void reset() {
    stopwatch.stop();
    stopwatch.reset();
    timer?.cancel();
    setState(() {});
  }

  String formatTime() {
    final e = stopwatch.elapsed;

    String two(int n) => n.toString().padLeft(2, '0');

    return "${two(e.inHours)}:"
        "${two(e.inMinutes.remainder(60))}:"
        "${two(e.inSeconds.remainder(60))}."
        "${(e.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Background(
      title: "STOPWATCH",
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TimerCircle(
            child: Text(
              formatTime(),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 40),

          MainButton(
            text: stopwatch.isRunning ? "Pause" : "Start",
            icon: stopwatch.isRunning
                ? Icons.pause
                : Icons.play_arrow,
            color: Colors.cyan,
            onTap: startPause,
          ),

          const SizedBox(height: 15),

          MainButton(
            text: "Reset",
            icon: Icons.refresh,
            color: Colors.redAccent,
            onTap: reset,
          ),
        ],
      ),
    );
  }
}

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  int seconds = 300;
  bool running = false;
  Timer? timer;

  void startPause() {
    if (running) {
      timer?.cancel();
      setState(() => running = false);
      return;
    }

    running = true;

    timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) {
        if (seconds > 0) {
          setState(() {
            seconds--;
          });
        } else {
          timer?.cancel();
          setState(() {
            running = false;
          });
        }
      },
    );

    setState(() {});
  }

  void reset() {
    timer?.cancel();

    setState(() {
      seconds = 300;
      running = false;
    });
  }

  String formatTimer() {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');

    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    return Background(
      title: "TIMER",
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TimerCircle(
            child: Text(
              formatTimer(),
              style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    seconds += 60;
                  });
                },
                child: const Text("+1 Min"),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    seconds += 300;
                  });
                },
                child: const Text("+5 Min"),
              ),
            ],
          ),

          const SizedBox(height: 25),

          MainButton(
            text: running ? "Pause" : "Start",
            icon: running
                ? Icons.pause
                : Icons.play_arrow,
            color: Colors.cyan,
            onTap: startPause,
          ),

          const SizedBox(height: 15),

          MainButton(
            text: "Reset",
            icon: Icons.refresh,
            color: Colors.redAccent,
            onTap: reset,
          ),
        ],
      ),
    );
  }
}

class Background extends StatelessWidget {
  final String title;
  final Widget child;

  const Background({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff0F2027),
            Color(0xff203A43),
            Color(0xff2C5364),
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),

            Text(
              title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),

            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TimerCircle extends StatelessWidget {
  final Widget child;

  const TimerCircle({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 0.55;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.08),
        border: Border.all(
          color: Colors.cyanAccent,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.cyanAccent.withOpacity(0.4),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: child,
    );
  }
}

class MainButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const MainButton({
    super.key,
    required this.text,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 55,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(text),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }
}