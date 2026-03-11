import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/player_provider.dart';
import '../providers/habit_provider.dart'; // استدعاء العادات

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  // نافذة منبثقة لإضافة عادة جديدة
  void _showAddHabitDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A252F),
        title: const Text('إضافة عادة جديدة', style: TextStyle(color: Colors.white, fontSize: 16)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'مثال: قراءة 10 صفحات',
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              if (controller.text.isNotEmpty) {
                ref.read(habitProvider.notifier).addHabit(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('إضافة', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider);
    final habits = ref.watch(habitProvider); // مراقبة قائمة العادات

    return Scaffold(
      backgroundColor: const Color(0xFF2C3E50),
      appBar: AppBar(
        title: const Text('لوحة القيادة (RPG)', style: TextStyle(fontSize: 14)),
        backgroundColor: const Color(0xFF1A252F),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        child: const FaIcon(FontAwesomeIcons.plus, color: Colors.black),
        onPressed: () => _showAddHabitDialog(context, ref), // زر الإضافة
      ),
      // جعلنا الشاشة تقبل التمرير لتستوعب العادات
      body: SingleChildScrollView( 
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ==============================
              // 1. منطقة اللاعب (الإحصائيات)
              // ==============================
              const FaIcon(FontAwesomeIcons.dragon, size: 60, color: Colors.greenAccent),
              const SizedBox(height: 10),
              Text('Level ${player.level}', style: const TextStyle(fontSize: 20, color: Colors.amber)),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // الصحة HP
                  CircularPercentIndicator(
                    radius: 45.0,
                    lineWidth: 8.0,
                    percent: player.hp / 100,
                    center: FaIcon(FontAwesomeIcons.heart, color: Colors.red[400], size: 25),
                    progressColor: Colors.red,
                    backgroundColor: Colors.red.withOpacity(0.2),
                    circularStrokeCap: CircularStrokeCap.round,
                    footer: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text('HP: ${player.hp}/100', style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                  // الخبرة XP (دائرية لتوفير المساحة)
                  CircularPercentIndicator(
                    radius: 45.0,
                    lineWidth: 8.0,
                    percent: player.xp / 100,
                    center: FaIcon(FontAwesomeIcons.star, color: Colors.blue[400], size: 25),
                    progressColor: Colors.blueAccent,
                    backgroundColor: Colors.blue.withOpacity(0.2),
                    circularStrokeCap: CircularStrokeCap.round,
                    footer: Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text('XP: ${player.xp.toInt()}/100', style: const TextStyle(fontSize: 10)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const Divider(color: Colors.grey),

              // ==============================
              // 2. منطقة العادات اليومية (المهام)
              // ==============================
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('المهام اليومية (Quests)', style: TextStyle(fontSize: 14, color: Colors.amber)),
              ),
              const SizedBox(height: 10),

              // إذا لم يكن هناك عادات
              if (habits.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text('لا توجد مهام! اضغط على (+) لإضافة مهمة.', style: TextStyle(color: Colors.grey, fontSize: 10)),
                ),

              // رسم قائمة العادات
              ListView.builder(
                shrinkWrap: true, // ضروري داخل الـ SingleChildScrollView
                physics: const NeverScrollableScrollPhysics(), // لمنع التمرير المزدوج
                itemCount: habits.length,
                itemBuilder: (context, index) {
                  final habit = habits[index];
                  return Card(
                    color: const Color(0xFF34495E),
                    child: ListTile(
                      leading: FaIcon(
                        habit.isCompleted ? FontAwesomeIcons.checkCircle : FontAwesomeIcons.circle,
                        color: habit.isCompleted ? Colors.green : Colors.grey,
                      ),
                      title: Text(habit.title, style: TextStyle(
                        fontSize: 12,
                        decoration: habit.isCompleted ? TextDecoration.lineThrough : null,
                        color: habit.isCompleted ? Colors.grey : Colors.white,
                      )),
                      trailing: Text('+${habit.xpReward.toInt()} XP', style: const TextStyle(color: Colors.blueAccent, fontSize: 10)),
                      onTap: () {
                        // عند الضغط على العادة لإنجازها
                        ref.read(habitProvider.notifier).completeHabit(habit);
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 80), // مساحة للزر العائم
            ],
          ),
        ),
      ),
    );
  }
}