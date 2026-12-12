import 'package:flutter/material.dart';
import 'pet_motion.dart';
import 'sprite_preset_data.dart';

/// Preset slots and movement indices are shared with the native overlays.
int spritePresetFrame(int slot, PetAction action, double elapsedMs) {
  final mode = switch (action) {
    PetAction.sleep => 0,
    PetAction.walk || PetAction.run => 1,
    PetAction.jump => 2,
    PetAction.stumble || PetAction.dance => 3,
  };
  final sequence = spritePresetMoves[slot][mode];
  final step = (elapsedMs / (action == PetAction.run ? 80 : 120)).floor();
  return sequence[step % sequence.length];
}

void drawSpritePreset(Canvas canvas, int slot, PetAction action, double elapsedMs, {int? frameOverride}) {
  final frame = spritePresetFrames[slot][frameOverride ?? spritePresetFrame(slot, action, elapsedMs)];
  final palette = spritePresetColors[slot];
  const pixel = 96 / 64;
  final paint = Paint()..isAntiAlias = false;
  for (var y = 0; y < 64; y++) {
    for (var x = 0; x < 64;) {
      final code = frame.codeUnitAt(y * 64 + x);
      var end = x + 1;
      while (end < 64 && frame.codeUnitAt(y * 64 + end) == code) {
        end++;
      }
      if (code != 48) {
        paint.color = Color(palette[code < 58 ? code - 48 : code - 87]);
        canvas.drawRect(Rect.fromLTRB(x * pixel, y * pixel, end * pixel, (y + 1) * pixel), paint);
      }
      x = end;
    }
  }
}
