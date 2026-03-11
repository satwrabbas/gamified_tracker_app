import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database_helper.dart';

class PlayerState {
  final int level;
  final double xp;
  final int hp;
  final String lastResetDate; // الحقل الجديد

  PlayerState({required this.level, required this.xp, required this.hp, required this.lastResetDate});

  PlayerState copyWith({int? level, double? xp, int? hp, String? lastResetDate}) {
    return PlayerState(
      level: level ?? this.level,
      xp: xp ?? this.xp,
      hp: hp ?? this.hp,
      lastResetDate: lastResetDate ?? this.lastResetDate,
    );
  }
}

late PlayerState initialPlayerState;

class PlayerNotifier extends Notifier<PlayerState> {
  @override
  PlayerState build() {
    return initialPlayerState;
  }

  Future<void> gainXp(double amount) async {
    double newXp = state.xp + amount;
    int newLevel = state.level;
    
    if (newXp >= 100) {
      newLevel++;
      newXp = newXp - 100;
    }

    state = state.copyWith(level: newLevel, xp: newXp);
    // نمرر التاريخ حتى لا يتم مسحه
    await DatabaseHelper.instance.updatePlayer(state.level, state.xp, state.hp, state.lastResetDate);
  }

  Future<void> takeDamage(int amount) async {
    int newHp = state.hp - amount;
    if (newHp < 0) newHp = 10; // لا تدع الصحة تصل للصفر حتى لا يموت تماماً حالياً!
    
    state = state.copyWith(hp: newHp);
    await DatabaseHelper.instance.updatePlayer(state.level, state.xp, state.hp, state.lastResetDate);
  }
}

final playerProvider = NotifierProvider<PlayerNotifier, PlayerState>(() {
  return PlayerNotifier();
});