import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'pet_motion.dart';

enum AvatarStyle { chibi, cartoon, amigurumi }

/// Local procedural rig: photo-derived palette, independently moving limbs.
/// Not an AI likeness generator or automatic segmentation.
class PhotoAvatar {
  const PhotoAvatar(this.skin, this.hair, this.outfit);
  final Color skin, hair, outfit;
  static Future<PhotoAvatar> fromBytes(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 48, targetHeight: 48);
    try {
      final frame = await codec.getNextFrame();
      try {
        final data = (await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        Color sample(int x0, int y0, int x1, int y1) {
          var r=0,g=0,b=0,n=0;
          for(var y=y0;y<y1;y++) {
            for(var x=x0;x<x1;x++) {
              final i=(y*frame.image.width+x)*4;
              if(data.getUint8(i+3)<128) continue;
              r+=data.getUint8(i); g+=data.getUint8(i+1); b+=data.getUint8(i+2); n++;
            }
          }
          if(n==0) return const Color(0xffb98a70);
          int q(int v)=>(v/n/32).round().clamp(0,7).toInt()*32;
          return Color.fromARGB(255,q(r),q(g),q(b));
        }
        final w=frame.image.width,h=frame.image.height;
        return PhotoAvatar(sample(w~/3,h~/3,2*w~/3,2*h~/3),
          sample(w~/3,0,2*w~/3,h~/3),sample(w~/4,2*h~/3,3*w~/4,h));
      } finally { frame.image.dispose(); }
    } finally { codec.dispose(); }
  }
}

class AvatarPainter extends CustomPainter {
  AvatarPainter(this.avatar,this.style,this.phase,this.action);
  final PhotoAvatar avatar;
  final AvatarStyle style;
  final double phase;
  final PetAction action;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width/96,size.height/96);
    final sleep=action==PetAction.sleep;
    final swing=sleep?0.0:sin(phase/125)*.48;
    Paint p(Color c)=>Paint()..color=c;
    void limb(Offset at,double angle,double length,Color color) {
      canvas.save();canvas.translate(at.dx,at.dy);canvas.rotate(angle);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-4,0,8,length),const Radius.circular(4)),p(color));
      canvas.restore();
    }
    limb(const Offset(40,71),swing,19,avatar.hair);
    limb(const Offset(56,71),-swing,19,avatar.hair);
    limb(const Offset(34,53),-swing,21,avatar.skin);
    limb(const Offset(62,53),swing,21,avatar.skin);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(32,48,32,28),const Radius.circular(12)),p(avatar.outfit));
    final radius=style==AvatarStyle.chibi?29.0:25.0;
    canvas.drawCircle(const Offset(48,29),radius,p(avatar.hair));
    canvas.drawOval(Rect.fromCenter(center:const Offset(48,34),width:radius*1.65,height:radius*1.52),p(avatar.skin));
    final eye=p(const Color(0xff24202c));
    for(final x in [39.0,57.0]) {
      if(sleep || (phase%4200<130)) {
        canvas.drawLine(Offset(x-3,34),Offset(x+3,34),eye..strokeWidth=2);
      } else {
        canvas.drawOval(Rect.fromCenter(center:Offset(x,34),width:6,height:9),eye);
        canvas.drawCircle(Offset(x-1,32),1,p(Colors.white));
      }
    }
    canvas.drawArc(const Rect.fromLTWH(43,39,10,7),0,pi,false,Paint()..color=const Color(0xff593b36)..style=PaintingStyle.stroke..strokeWidth=1.5);
    if(style==AvatarStyle.amigurumi) {
      final stitch=Paint()..color=Colors.white.withValues(alpha:.28)..strokeWidth=1;
      for(var y=17.0;y<47;y+=5) {
        for(var x=32.0;x<65;x+=6) {
          if((Offset(x,y)-const Offset(48,31)).distance<19) canvas.drawLine(Offset(x,y),Offset(x+3,y+2),stitch);
        }
      }
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant AvatarPainter oldDelegate)=>oldDelegate.phase!=phase||oldDelegate.avatar!=avatar||oldDelegate.style!=style||oldDelegate.action!=action;
}
