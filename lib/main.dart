import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/main_layout.dart'; 
import 'core/database_helper.dart';
import 'providers/player_provider.dart';
import 'screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. جلب بيانات اللاعب من قاعدة البيانات
  final dbData = await DatabaseHelper.instance.getPlayer();
  
  if (dbData != null) {
    // جلب تاريخ اليوم من الهاتف
    String today = DateTime.now().toIso8601String().split('T')[0];
    String lastReset = dbData['last_reset_date'] as String;

    int currentHp = dbData['hp'] as int;
    int currentLevel = dbData['level'] as int;
    double currentXp = dbData['xp'] as double;

    // ==========================================
    // 2. منطق التصفير اليومي (The Boss Logic!)
    // ==========================================
    if (today != lastReset) {
      // لقد مر يوم كامل (أو أكثر)! يجب معاقبة اللاعب على ما لم ينجزه أمس.
      
      // أ. كم عدد العادات التي لم ينجزها؟
      final uncompleted = await DatabaseHelper.instance.getUncompletedHabits();
      
      // ب. حساب مجموع العقاب (Damage)
      int totalDamage = 0;
      for (var habit in uncompleted) {
        totalDamage += habit['damage_penalty'] as int; // خصم 10 نقاط لكل عادة مهملة
      }

      // ج. خصم النقاط من الصحة
      currentHp -= totalDamage;
      if (currentHp <= 0) currentHp = 10; // إذا مات، نتركه بـ 10 نقاط كفرصة أخيرة

      // د. تصفير جميع العادات لبداية يوم جديد
      await DatabaseHelper.instance.resetAllHabits();

      // هـ. تحديث بيانات اللاعب في قاعدة البيانات لليوم الجديد
      await DatabaseHelper.instance.updatePlayer(currentLevel, currentXp, currentHp, today);
      
      lastReset = today; // تحديث المتغير ليتم عرضه في التطبيق
    }

    // 3. تجهيز الحالة الأولية للتطبيق
    initialPlayerState = PlayerState(
      level: currentLevel,
      xp: currentXp,
      hp: currentHp,
      lastResetDate: lastReset,
    );

  } else {
    // حالة احتياطية لأول تشغيل على الإطلاق
    String today = DateTime.now().toIso8601String().split('T')[0];
    initialPlayerState = PlayerState(level: 1, xp: 0.0, hp: 100, lastResetDate: today);
  }

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        textTheme: GoogleFonts.pressStart2pTextTheme(
          Theme.of(context).textTheme.apply(bodyColor: Colors.white),
        ),
      ),
      // غيرنا هذه لتشير إلى الشاشة التي تحتوي الشريط السفلي
      home: const MainLayout(), 
    );
  }
}