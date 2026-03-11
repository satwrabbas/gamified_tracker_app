import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database_helper.dart';
import 'player_provider.dart'; // لكي نعطي اللاعب خبرة عند الإنجاز

// 1. نموذج العادة
class Habit {
  final int? id;
  final String title;
  final double xpReward;
  final int damagePenalty;
  final bool isCompleted;

  Habit({
    this.id,
    required this.title,
    this.xpReward = 15.0, // كل عادة تعطيك 15 نقطة خبرة
    this.damagePenalty = 10, // إذا أهملتها تخسر 10 صحة
    this.isCompleted = false,
  });

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      title: map['title'],
      xpReward: map['xp_reward'],
      damagePenalty: map['damage_penalty'],
      isCompleted: map['is_completed'] == 1,
    );
  }
}

// 2. مزود العادات (Notifier)
class HabitNotifier extends Notifier<List<Habit>> {
  @override
  List<Habit> build() {
    _loadHabits();
    return [];
  }

  // جلب العادات من قاعدة البيانات
  Future<void> _loadHabits() async {
    final data = await DatabaseHelper.instance.getHabits();
    state = data.map((e) => Habit.fromMap(e)).toList();
  }

  // إضافة عادة جديدة
  Future<void> addHabit(String title) async {
    await DatabaseHelper.instance.insertHabit({
      'title': title,
      'xp_reward': 20.0,
      'damage_penalty': 10,
      'is_completed': 0,
    });
    _loadHabits(); // تحديث الشاشة
  }

  // إنجاز العادة! (هنا يحدث التلعيب)
  Future<void> completeHabit(Habit habit) async {
    if (habit.isCompleted) return; // لا يمكن إنجازها مرتين في اليوم

    // 1. تحديث قاعدة البيانات لتصبح منجزة
    await DatabaseHelper.instance.updateHabitStatus(habit.id!, 1);
    
    // 2. إعطاء اللاعب الجائزة (XP)
    ref.read(playerProvider.notifier).gainXp(habit.xpReward);
    
    // 3. تحديث الشاشة
    _loadHabits();
  }
}

final habitProvider = NotifierProvider<HabitNotifier, List<Habit>>(() {
  return HabitNotifier();
});