import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'player_provider.dart'; // لكي نكافئ اللاعب بالخبرة

// 1. حالة المؤقت (البيانات التي سنعرضها على الشاشة)
class TimerState {
  final int timeLeft; // الوقت المتبقي بالثواني
  final int totalTime; // الوقت الكلي
  final bool isRunning; // هل المؤقت يعمل الآن؟

  TimerState({required this.timeLeft, required this.totalTime, required this.isRunning});

  TimerState copyWith({int? timeLeft, int? totalTime, bool? isRunning}) {
    return TimerState(
      timeLeft: timeLeft ?? this.timeLeft,
      totalTime: totalTime ?? this.totalTime,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

// 2. محرك المؤقت (اللوجيك)
class TimerNotifier extends Notifier<TimerState> {
  Timer? _timer;
  
  // وضعنا 10 ثوانٍ للتجربة. (لاحقاً يمكنك جعلها 1500 ثانية = 25 دقيقة)
  final int defaultTime = 10; 

  @override
  TimerState build() {
    // إيقاف المؤقت إذا تم تدمير الشاشة (لمنع استهلاك الذاكرة)
    ref.onDispose(() => _timer?.cancel());
    return TimerState(timeLeft: defaultTime, totalTime: defaultTime, isRunning: false);
  }

  // تشغيل المؤقت
  void startTimer() {
    if (state.isRunning) return; // إذا كان يعمل مسبقاً، لا تفعل شيئاً
    
    state = state.copyWith(isRunning: true);
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.timeLeft > 0) {
        // إنقاص ثانية واحدة
        state = state.copyWith(timeLeft: state.timeLeft - 1);
      } else {
        // انتهى الوقت بنجاح! 🎉
        _timer?.cancel();
        state = TimerState(timeLeft: defaultTime, totalTime: defaultTime, isRunning: false);
        
        // مكافأة اللاعب بـ 50 نقطة خبرة!
        ref.read(playerProvider.notifier).gainXp(50);
      }
    });
  }

  // إيقاف مؤقت (Pause)
  void pauseTimer() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  // إعادة ضبط (إلغاء التدريب) - لن يحصل على مكافأة
  void resetTimer() {
    _timer?.cancel();
    state = TimerState(timeLeft: defaultTime, totalTime: defaultTime, isRunning: false);
  }
}

final timerProvider = NotifierProvider<TimerNotifier, TimerState>(() {
  return TimerNotifier();
});