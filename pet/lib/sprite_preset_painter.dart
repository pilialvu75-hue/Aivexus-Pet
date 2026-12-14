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

void drawSpritePreset(Canvas canvas, int slot, PetAction action, double elapsedMs, {int? frameOverride, int cropRight = 64}) {
  final frame = spritePresetFrames[slot][frameOverride ?? spritePresetFrame(slot, action, elapsedMs)];
  final palette = spritePresetColors[slot];
  final source = spritePresetSourceSizes[slot];
  final sourceCrop = (cropRight.clamp(0, 64) * source / 64).round();
  final pixel = 96 / source;
  final paint = Paint()..isAntiAlias = false;
  for (var y = 0; y < source; y++) {
    for (var x = 0; x < sourceCrop;) {
      final code = frame.codeUnitAt(y * source + x);
      var end = x + 1;
      while (end < sourceCrop && frame.codeUnitAt(y * source + end) == code) {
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


/// The live shared scene uses two 96-unit slots, not two reduced sprites.
class LamuAtaruDuoPainter extends CustomPainter {
  const LamuAtaruDuoPainter(this.tick);
  final int tick;
  @override
  void paint(Canvas canvas, Size size) {
    final row=lamuAtaruDuoTrack[tick];
    canvas.save();
    canvas.scale(size.width/192,size.height/96);
    canvas.save();
    canvas.translate(row[0].toDouble(),row[1].toDouble());
    drawSpritePreset(canvas,0,PetAction.walk,0,frameOverride:row[2]);
    canvas.restore();
    canvas.save();
    canvas.translate(row[3].toDouble()+96,row[4].toDouble());
    canvas.scale(-1,1);
    drawSpritePreset(canvas,1,PetAction.walk,0,frameOverride:row[5]);
    canvas.restore();
    if(row[6]==1){
      final path=Path()..moveTo(74,46)..lineTo(88,40)..lineTo(93,49)
        ..lineTo(106,39)..lineTo(109,46)..lineTo(121,41);
      canvas.drawPath(path,Paint()..color=const Color(0xff895211)..style=PaintingStyle.stroke..strokeWidth=4);
      canvas.drawPath(path,Paint()..color=const Color(0xffffeb76)..style=PaintingStyle.stroke..strokeWidth=2);
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant LamuAtaruDuoPainter oldDelegate)=>oldDelegate.tick!=tick;
}


class MikuNotePainter extends CustomPainter {
  const MikuNotePainter(this.tick);
  final int tick;
  @override
  void paint(Canvas canvas, Size size) {
    final row=mikuNoteTrack[tick];
    canvas.save();
    canvas.scale(size.width/192,size.height/96);
    canvas.save();
    canvas.translate(row[0].toDouble(),0);
    drawSpritePreset(canvas,2,PetAction.walk,0,frameOverride:row[1]);
    canvas.restore();
    if(row[4]==1){
      final x=row[2].toDouble(), y=row[3].toDouble();
      final ink=Paint()..color=const Color(0xffb835a3)..strokeWidth=2.5;
      canvas.drawOval(Rect.fromLTWH(x-4,y-2,7,5),ink);
      canvas.drawLine(Offset(x+2,y),Offset(x+2,y-9),ink);
      canvas.drawLine(Offset(x+2,y-9),Offset(x+7,y-7),ink);
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant MikuNotePainter oldDelegate)=>oldDelegate.tick!=tick;
}

/// Wide Luffy scenes share the exact sprite and prop commands with Android and Windows.
class LuffyStagePainter extends CustomPainter {
  const LuffyStagePainter(this.scene, this.beat);
  final int scene;
  final int beat;

  @override
  void paint(Canvas canvas, Size size) {
    final row = luffyStages[scene][beat];
    final paint = Paint()..isAntiAlias = false;
    canvas.save();
    canvas.scale(size.width / 192, size.height / 96);
    final gear = row[2] == 0;
    for (var i = gear ? 6 : 3; i < row.length; i += 5) {
      paint.color = Color(0xff000000 | row[i + 4]);
      canvas.drawRect(Rect.fromLTWH(row[i].toDouble(), row[i+1].toDouble(),
        row[i+2].toDouble(), row[i+3].toDouble()), paint);
    }
    canvas.translate(row[0].toDouble(), gear ? row[3].toDouble() : 0);
    if (gear) canvas.scale(row[4]/96, row[5]/96);
    drawSpritePreset(canvas, gear ? luffyStageSlots[scene] : 3, PetAction.walk, 0,
      frameOverride:row[1], cropRight:gear ? 64 : row[2]);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LuffyStagePainter oldDelegate) =>
    oldDelegate.scene != scene || oldDelegate.beat != beat;
}


/// The free-moving desktop pets and this preview share one original track.
class RanmaAkanePainter extends CustomPainter {
  const RanmaAkanePainter(this.beat);
  final int beat;

  @override
  void paint(Canvas canvas, Size size) {
    final row=ranmaAkaneTrack[beat];
    final paint=Paint()..isAntiAlias=false;
    canvas.save();
    canvas.scale(size.width/192,size.height/96);
    canvas.save();
    canvas.translate(row[0].toDouble(),row[1].toDouble());
    drawSpritePreset(canvas,row[3],PetAction.walk,0,frameOverride:row[2]);
    canvas.restore();
    canvas.save();
    canvas.translate(row[4].toDouble()+96,row[5].toDouble());
    canvas.scale(-1,1);
    drawSpritePreset(canvas,15,PetAction.walk,0,frameOverride:row[6]);
    canvas.restore();
    for(var i=7;i<row.length;i+=5){
      paint.color=Color(0xff000000|row[i+4]);
      canvas.drawRect(Rect.fromLTWH(row[i].toDouble(),row[i+1].toDouble(),
        row[i+2].toDouble(),row[i+3].toDouble()),paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant RanmaAkanePainter oldDelegate)=>oldDelegate.beat!=beat;
}
