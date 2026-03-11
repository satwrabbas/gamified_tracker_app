import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../providers/timer_provider.dart';

class SkillsScreen extends ConsumerWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // مراقبة المؤقت
    final timerState = ref.watch(timerProvider);

    // تحويل الثواني إلى صيغة (دقائق : ثواني)
    String minutes = (timerState.timeLeft ~/ 60).toString().padLeft(2, '0');
    String seconds = (timerState.timeLeft % 60).toString().padLeft(2, '0');

    // حساب النسبة المئوية للدائرة (من 0 إلى 1)
    double percent = timerState.timeLeft / timerState.totalTime;

    return Scaffold(
      backgroundColor: const Color(0xFF2C3E50),
      appBar: AppBar(
        title: const Text('معسكر التدريب (Skills)', style: TextStyle(fontSize: 14)),
        backgroundColor: const Color(0xFF1A252F),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children:[
            const Text(
              'جلسة التركيز العميق',
              style: TextStyle(color: Colors.amber, fontSize: 16),
            ),
            const SizedBox(height: 10),
            const Text(
              'ارفع مستوى مهاراتك بالتركيز!',
              style: TextStyle(color: Colors.grey, fontSize: 10),
            ),
            const SizedBox(height: 40),

            // دائرة المؤقت الرائعة
            CircularPercentIndicator(
              radius: 120.0,
              lineWidth: 15.0,
              percent: percent, // تتحرك مع الوقت
              circularStrokeCap: CircularStrokeCap.round,
              progressColor: timerState.isRunning ? Colors.blueAccent : Colors.grey,
              backgroundColor: Colors.blue.withOpacity(0.1),
              center: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children:[
                  const FaIcon(FontAwesomeIcons.fireFlameCurved, color: Colors.orange, size: 30),
                  const SizedBox(height: 10),
                  Text(
                    '$minutes:$seconds',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 50),

            // أزرار التحكم بالمؤقت
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children:[
                // زر إعادة الضبط (Reset)
                IconButton(
                  iconSize: 30,
                  color: Colors.redAccent,
                  icon: const FaIcon(FontAwesomeIcons.rotateRight),
                  onPressed: () => ref.read(timerProvider.notifier).resetTimer(),
                ),
                const SizedBox(width: 20),

                // زر التشغيل والإيقاف (Play / Pause)
                FloatingActionButton.large(
                  backgroundColor: timerState.isRunning ? Colors.orange : Colors.green,
                  onPressed: () {
                    if (timerState.isRunning) {
                      ref.read(timerProvider.notifier).pauseTimer();
                    } else {
                      ref.read(timerProvider.notifier).startTimer();
                    }
                  },
                  child: FaIcon(
                    timerState.isRunning ? FontAwesomeIcons.pause : FontAwesomeIcons.play,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(width: 20),

                // أيقونة ديكور (كتاب)
                const IconButton(
                  iconSize: 30,
                  color: Colors.grey,
                  icon: FaIcon(FontAwesomeIcons.book),
                  onPressed: null, // لا تفعل شيئاً حالياً
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}