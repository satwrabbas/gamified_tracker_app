import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// استدعاء الشاشتين
import 'dashboard_screen.dart';
import 'skills_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0; // مؤشر الشاشة الحالية

  // قائمة الشاشات التي سنتنقل بينها
  final List<Widget> _screens = [
    const DashboardScreen(), // Index 0: العادات
    const SkillsScreen(),    // Index 1: المهارات
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex], // عرض الشاشة حسب المؤشر
      
      // شريط التنقل السفلي بتصميم الألعاب
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1A252F),
        selectedItemColor: Colors.amber, // لون العنصر المحدد
        unselectedItemColor: Colors.grey, // لون العنصر غير المحدد
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index; // تغيير الشاشة عند الضغط
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: FaIcon(FontAwesomeIcons.scroll),
            label: 'المهام',
          ),
          BottomNavigationBarItem(
            icon: FaIcon(FontAwesomeIcons.khanda), // أيقونة سيوف متقاطعة
            label: 'المهارات',
          ),
        ],
      ),
    );
  }
}