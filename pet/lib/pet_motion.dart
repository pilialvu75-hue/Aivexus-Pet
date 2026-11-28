import 'dart:math';

enum PetAction { walk, run, jump, sleep, stumble, dance }

class PetMotion {
  PetMotion({Random? random}) : random = random ?? Random();
  final Random random;
  double x = 0, y = 0, vy = 0;
  int direction = 1;
  double speed = 65;
  bool paused = false;
  PetAction action = PetAction.walk;
  double remaining = 3;
  void jump() {
    if (y == 0) { vy = 240; action = PetAction.jump; remaining = 2; }
  }
  void tick(double seconds, double width) {
    if (paused || !seconds.isFinite || seconds <= 0) return;
    final dt = seconds.clamp(0.0, 0.1).toDouble();
    final limit = max(0.0, width);
    remaining -= dt;
    if (remaining <= 0 && y == 0) {
      action = PetAction.values[random.nextInt(PetAction.values.length)];
      remaining = 2 + random.nextDouble() * 5;
      if (action == PetAction.jump) jump();
    }
    final factor = switch(action) {
      PetAction.sleep => 0.0, PetAction.run => 2.0,
      PetAction.stumble => 0.25, PetAction.dance => 0.15, _ => 1.0,
    };
    x += direction * speed * factor * dt;
    if (x >= limit) { x = limit; direction = -1; }
    if (x <= 0) { x = 0; direction = 1; }
    if (vy != 0 || y > 0) {
      y += vy * dt;
      vy -= 650 * dt;
      if (y <= 0) { y = 0; vy = 0; action = PetAction.walk; }
    }
  }
}
