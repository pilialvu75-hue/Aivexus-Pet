import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'pet_motion.dart';
import 'wolf_master.dart';
import 'sprite_preset_painter.dart';
import 'sprite_preset_data.dart' show gorjussPresetSlot;

enum AvatarKind { human, fox, scientist, wolf, cat, dog, spider, butterfly, snail, ants, crocodile, cockroach, dragon, chameleon, penguin, squirrel, hamster, elfWoman, elfMan, fantasyWoman, fantasyMan, fantasyDog, fantasyCat, fantasyRabbit, animeGirl, animeWarrior, animeRival, animeIdol, animeDetective, animeSwordsman, lamu, ataru, miku, luffy, chopper, zoro, ranma, akane, gorjuss }

enum AvatarStyle { chibi, cartoon, amigurumi }

/// Local procedural rig: photo-derived palette, independently moving limbs.
/// Not an AI likeness generator or automatic segmentation.
class PhotoAvatar {
  const PhotoAvatar(this.skin, this.hair, this.outfit, {this.faceWidth=16, this.eyeSpacing=9, this.hairLength=0,this.kind=AvatarKind.human,this.portrait=const []});
  final List<int> portrait;
  static const portraitSide=12;
  final AvatarKind kind;
  int? get spritePresetSlot => switch (kind) {
    AvatarKind.elfWoman => 6,
    AvatarKind.elfMan => 7,
    AvatarKind.ranma => 12,
    AvatarKind.akane => 13,
    AvatarKind.gorjuss => gorjussPresetSlot,
    _ => kind.index >= AvatarKind.lamu.index
        ? kind.index - AvatarKind.lamu.index : null,
  };
  bool get isSpritePreset => spritePresetSlot != null;
  final Color skin, hair, outfit;
  final int faceWidth, eyeSpacing, hairLength;
  List<String> toStorage()=>[skin.toARGB32(),hair.toARGB32(),outfit.toARGB32(),faceWidth,eyeSpacing,hairLength,kind.index,...portrait].map((v)=>v.toString()).toList();
  static PhotoAvatar? fromStorage(List<String>? raw) {
    if(raw==null || (raw.length!=3 && raw.length!=6 && raw.length!=7 && raw.length!=7+portraitSide*portraitSide)) return null;
    final v=raw.map(int.tryParse).toList();
    if(v.any((x)=>x==null)||v.take(3).any((x)=>x==null||x<0||x>0xffffffff)) return null;
    if(v.length>=6&&(v[3]!<13||v[3]!>20||v[4]!<7||v[4]!>12||v[5]!<0||v[5]!>2))return null;
    if(v.length>=7&&(v[6]!<0||v[6]!>=AvatarKind.values.length))return null;
    if(v.skip(7).any((x)=>x==null||x<0||x>0xffffff))return null;
    return PhotoAvatar(Color(v[0]!),Color(v[1]!),Color(v[2]!),faceWidth:v.length>=6?v[3]!:16,eyeSpacing:v.length>=6?v[4]!:9,hairLength:v.length>=6?v[5]!:0,kind:v.length>=7?AvatarKind.values[v[6]!]:AvatarKind.human,portrait:List<int>.unmodifiable(v.skip(7).map((x)=>x!)));
  }
  static Future<PhotoAvatar> fromBytes(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 48, targetHeight: 48, allowUpscaling: true);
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
        final skin=sample(w~/3,h~/3,2*w~/3,2*h~/3);
        final hair=sample(w~/3,0,2*w~/3,h~/3);
        // Estimate geometry only for a centered frontal portrait. These
        // color-distance heuristics are not biometric landmark detection.
        double distance(int x,int y,Color c) {
          final i=(y*w+x)*4;
          final dr=data.getUint8(i)-(c.toARGB32()>>16&255);
          final dg=data.getUint8(i+1)-(c.toARGB32()>>8&255);
          final db=data.getUint8(i+2)-(c.toARGB32()&255);
          return sqrt((dr*dr+dg*dg+db*db).toDouble());
        }
        var span=0;
        for(var x=w~/8;x<7*w~/8;x++) {
          if(distance(x,h~/2,skin)<65)span++;
        }
        final fw=(13+span/w*10).round().clamp(13,20).toInt();
        var sideHair=0,total=0;
        for(var y=h~/2;y<3*h~/4;y++) {
          for(final x in [w~/5,4*w~/5]) {
            if(distance(x,y,hair)+20<distance(x,y,skin))sideHair++;
            total++;
          }
        }
        final hl=total==0?0:(sideHair/total*2).round().clamp(0,2).toInt();
        // Keep only a tiny, posterized face patch, not the original photo.
        // The user frames this region in the portrait crop page.
        final portrait=<int>[];
        for(var row=0;row<portraitSide;row++){
          for(var col=0;col<portraitSide;col++){
            final x0=(w*(.24+.52*col/portraitSide)).floor();
            final x1=max(x0+1,(w*(.24+.52*(col+1)/portraitSide)).floor());
            final y0=(h*(.08+.62*row/portraitSide)).floor();
            final y1=max(y0+1,(h*(.08+.62*(row+1)/portraitSide)).floor());
            portrait.add(sample(x0,y0,x1,y1).toARGB32()&0xffffff);
          }
        }
        return PhotoAvatar(skin,hair,sample(w~/4,2*h~/3,3*w~/4,h),
          faceWidth:fw,eyeSpacing:(fw*.56).round().clamp(7,12).toInt(),hairLength:hl,portrait:List<int>.unmodifiable(portrait));
      } finally { frame.image.dispose(); }
    } finally { codec.dispose(); }
  }
}

class AvatarPainter extends CustomPainter {
  AvatarPainter(this.avatar,this.style,this.phase,this.action,{this.speaking=false,this.spriteFrame});
  final int? spriteFrame;
  final bool speaking;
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
    final spriteSlot = avatar.spritePresetSlot;
    if (spriteSlot != null) {
      drawSpritePreset(canvas, spriteSlot, action, phase, frameOverride:spriteFrame);
      canvas.restore();
      return;
    }
    if(avatar.kind==AvatarKind.wolf){
      drawWolfMaster(canvas,action==PetAction.sleep?5:action==PetAction.stumble||action==PetAction.jump?6:action==PetAction.dance?7:(phase/(action==PetAction.run?100:180)).floor()%4,tint:avatar.hair);
      canvas.restore();return;
    }
    if(avatar.kind.index>=3){
      final colors=[avatar.hair,const Color(0xffffecd5),const Color(0xff352b35),avatar.outfit];
      final parts=animalShapes[avatar.kind.index-3];
      for(final part in parts){
        final dy=sleep?0.0:sin(phase/125)*part[5]*2;
        canvas.drawOval(Rect.fromLTWH(part[0].toDouble(),part[1]+dy,part[2].toDouble(),part[3].toDouble()),p(colors[part[4]]));
      }
      canvas.restore();return;
    }
    if(avatar.kind==AvatarKind.fox){
      final orange=avatar.hair,cream=const Color(0xffffecd5),dark=const Color(0xff563322);
      canvas.save();canvas.translate(35,72);canvas.rotate(swing*.45);
      canvas.drawPath(Path()..moveTo(3,8)..cubicTo(-32,15,-42,-13,-23,-35)..cubicTo(-25,-11,-5,-17,9,-2)..close(),p(orange));
      canvas.drawPath(Path()..moveTo(-23,-35)..cubicTo(-39,-17,-32,-5,-25,-2)..lineTo(-18,-16)..close(),p(cream));canvas.restore();
      canvas.drawOval(const Rect.fromLTWH(30,49,39,35),p(orange));
      limb(const Offset(43,71),swing,18,dark);limb(const Offset(64,71),-swing,18,dark);
      canvas.drawOval(const Rect.fromLTWH(51,37,18,40),p(cream));
      for(final x in [46.0,66.0]){
        canvas.drawPath(Path()..moveTo(x-12,32)..lineTo(x-5,3)..lineTo(x+10,29)..close(),p(orange));
        canvas.drawPath(Path()..moveTo(x-7,27)..lineTo(x-4,9)..lineTo(x+5,27)..close(),p(cream));
      }
      canvas.drawOval(const Rect.fromLTWH(36,23,37,34),p(orange));
      canvas.drawPath(Path()..moveTo(55,29)..lineTo(92,43)..lineTo(52,56)..close(),p(orange));
      canvas.drawPath(Path()..moveTo(43,44)..lineTo(91,43)..lineTo(52,57)..close(),p(cream));
      canvas.drawOval(const Rect.fromLTWH(87,39,8,7),p(dark));
      canvas.drawOval(const Rect.fromLTWH(59,33,6,9),p(dark));canvas.drawCircle(const Offset(61,35),1,p(Colors.white));
      if(speaking)canvas.drawOval(Rect.fromCenter(center:const Offset(71,49),width:5,height:2+3*sin(phase/95).abs()),p(dark));
      canvas.restore();return;
    }
    limb(const Offset(40,71),swing,19,avatar.hair);
    limb(const Offset(56,71),-swing,19,avatar.hair);
    limb(const Offset(34,53),-swing,21,avatar.skin);
    limb(const Offset(62,53),swing,21,avatar.skin);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(32,48,32,28),const Radius.circular(12)),p(avatar.outfit));
    final radius=style==AvatarStyle.chibi?29.0:25.0;
    if(avatar.hairLength>0)canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(48-radius,23,radius*2,30+avatar.hairLength*7.0),const Radius.circular(15)),p(avatar.hair));
    canvas.drawCircle(const Offset(48,29),radius,p(avatar.hair));
    canvas.drawOval(Rect.fromCenter(center:const Offset(48,34),width:radius*avatar.faceWidth/10,height:radius*1.52),p(avatar.skin));
    if(avatar.portrait.length==PhotoAvatar.portraitSide*PhotoAvatar.portraitSide){
      final rect=Rect.fromCenter(center:const Offset(48,34),width:radius*avatar.faceWidth/10,height:radius*1.52);
      canvas.save();canvas.clipPath(Path()..addOval(rect));
      final side=PhotoAvatar.portraitSide;
      for(var row=0;row<side;row++){for(var col=0;col<side;col++){
        final color=Color(0xff000000|avatar.portrait[row*side+col]);
        canvas.drawRect(Rect.fromLTWH(rect.left+col*rect.width/side,rect.top+row*rect.height/side,rect.width/side+.25,rect.height/side+.25),p(Color.lerp(color,avatar.skin,.20)!));
      }}
      canvas.restore();
    }
    if(avatar.kind==AvatarKind.scientist){
      for(final x in [23.0,73.0]){for(var i=0;i<3;i++){canvas.drawCircle(Offset(x,22+i*6.0),7,p(avatar.hair));}}
      canvas.drawOval(const Rect.fromLTWH(36,39,13,6),p(avatar.hair));canvas.drawOval(const Rect.fromLTWH(47,39,13,6),p(avatar.hair));
    }
    final eye=p(const Color(0xff24202c));
    for(final x in [48.0-avatar.eyeSpacing,48.0+avatar.eyeSpacing]) {
      if(sleep || (phase%4200<130)) {
        canvas.drawLine(Offset(x-3,34),Offset(x+3,34),eye..strokeWidth=2);
      } else {
        canvas.drawOval(Rect.fromCenter(center:Offset(x,34),width:6,height:9),eye);
        canvas.drawCircle(Offset(x-1,32),1,p(Colors.white));
      }
    }
    if(speaking){
      final opening=2+5*(sin(phase/95).abs());
      canvas.drawOval(Rect.fromCenter(center:const Offset(48,43),width:8,height:opening),p(const Color(0xff593b36)));
    }else{
      canvas.drawArc(const Rect.fromLTWH(43,39,10,7),0,pi,false,Paint()..color=const Color(0xff593b36)..style=PaintingStyle.stroke..strokeWidth=1.5);
    }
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
  bool shouldRepaint(covariant AvatarPainter oldDelegate)=>oldDelegate.phase!=phase||oldDelegate.avatar!=avatar||oldDelegate.style!=style||oldDelegate.action!=action||oldDelegate.speaking!=speaking||oldDelegate.spriteFrame!=spriteFrame;
}

// Shared geometry catalog; indices stable across native renderers.
const animalShapes=<List<List<int>>>[[[2,49,32,14,0,1],[28,70,8,17,2,-1],[40,70,8,17,2,1],[59,70,8,17,2,-1],[70,70,8,17,2,1],[23,44,55,33,0,0],[58,25,24,36,0,0],[67,39,28,17,1,0],[88,40,7,7,2,0],[57,15,12,22,0,0],[71,13,11,23,0,0],[73,35,5,6,2,0],[74,36,1,1,1,0]],[[3,30,12,40,0,1],[28,70,8,17,2,-1],[42,70,8,17,2,1],[58,70,8,17,2,-1],[70,70,8,17,2,1],[22,46,55,31,0,0],[57,24,33,35,0,0],[57,15,12,23,0,0],[77,14,12,22,0,0],[69,43,17,12,1,0],[76,34,5,6,2,0],[77,35,1,1,1,0],[84,43,4,4,2,0]],[[2,40,26,12,0,1],[25,70,8,17,2,-1],[40,70,8,17,2,1],[59,70,8,17,2,-1],[71,70,8,17,2,1],[21,46,54,32,0,0],[57,24,30,37,0,0],[52,25,13,28,2,0],[76,41,20,16,1,0],[89,42,6,7,2,0],[74,34,5,6,2,0],[75,35,1,1,1,0]],[[20,36,8,23,2,1],[20,61,8,25,2,-1],[32,32,8,23,2,1],[32,61,8,25,2,-1],[51,36,8,23,2,1],[51,61,8,25,2,-1],[63,32,8,23,2,1],[63,61,8,25,2,-1],[19,43,47,33,0,0],[55,43,25,26,0,0],[72,49,5,6,2,0],[73,50,1,1,1,0],[62,49,5,6,2,0],[63,50,1,1,1,0]],[[13,17,33,41,0,2],[50,17,33,41,0,-2],[18,49,28,27,3,2],[50,49,28,27,3,-2],[28,30,11,14,1,2],[57,30,11,14,1,-2],[43,27,10,49,2,0],[40,18,4,14,2,0],[52,18,4,14,2,0]],[[7,70,83,17,0,0],[60,48,29,30,0,0],[66,34,4,23,0,0],[83,34,4,23,0,0],[19,29,48,49,3,0],[27,37,32,32,1,0],[34,44,18,18,3,0],[65,32,5,6,2,0],[66,33,1,1,1,0],[82,32,5,6,2,0],[83,33,1,1,1,0]],[[7,62,4,16,2,1],[17,62,4,16,2,-1],[4,54,13,12,0,0],[14,56,9,10,0,0],[21,53,10,12,0,0],[26,49,2,9,2,0],[38,67,4,16,2,1],[48,67,4,16,2,-1],[35,59,13,12,0,0],[45,61,9,10,0,0],[52,58,10,12,0,0],[57,54,2,9,2,0],[69,62,4,16,2,1],[79,62,4,16,2,-1],[66,54,13,12,0,0],[76,56,9,10,0,0],[83,53,10,12,0,0],[88,49,2,9,2,0]],[[1,57,38,12,0,0],[31,71,8,17,2,-1],[42,71,8,17,2,1],[62,71,8,17,2,-1],[73,71,8,17,2,1],[20,47,52,29,0,0],[58,39,35,27,0,0],[70,53,24,13,1,0],[61,35,12,12,0,0],[66,38,5,6,2,0],[67,39,1,1,1,0],[30,43,5,8,2,0],[37,43,5,8,2,0],[44,43,5,8,2,0],[51,43,5,8,2,0],[58,43,5,8,2,0]],[[25,31,5,21,2,1],[25,66,5,19,2,-1],[42,31,5,21,2,1],[42,66,5,19,2,-1],[59,31,5,21,2,1],[59,66,5,19,2,-1],[17,35,51,42,0,0],[56,44,23,22,2,0],[72,23,3,28,2,0],[80,27,3,25,2,0],[39,39,3,32,2,0],[71,48,5,6,2,0],[72,49,1,1,1,0]],[[4,51,31,17,0,1],[33,70,8,17,2,-1],[57,70,8,17,2,1],[26,43,44,39,0,0],[29,23,23,34,3,2],[52,23,23,34,3,-2],[56,17,32,37,0,0],[59,9,8,17,3,0],[76,9,8,17,3,0],[71,37,22,16,1,0],[76,27,5,6,2,0],[77,28,1,1,1,0]],[[4,44,30,30,0,0],[9,49,18,18,1,0],[13,53,10,10,0,0],[32,70,8,17,2,-1],[45,70,8,17,2,1],[59,70,8,17,2,-1],[70,70,8,17,2,1],[27,43,46,30,0,0],[61,30,27,31,0,0],[72,34,13,13,1,0],[77,37,5,6,2,0],[78,38,1,1,1,0]],[[29,30,40,54,0,0],[36,45,27,36,1,0],[30,14,38,35,0,0],[38,23,22,20,1,0],[52,27,5,6,2,0],[53,28,1,1,1,0],[60,33,15,8,3,0],[20,46,13,31,0,1],[65,46,13,31,0,-1],[31,80,15,8,3,0],[51,80,15,8,3,0]],[[4,14,31,59,0,1],[15,22,17,36,3,0],[30,45,42,39,0,0],[52,25,30,35,0,0],[51,15,12,21,0,0],[70,14,10,21,0,0],[57,44,20,12,1,0],[72,34,5,6,2,0],[73,35,1,1,1,0],[38,77,18,10,2,0],[61,77,18,10,2,0]],[[24,43,53,40,0,0],[30,22,45,37,0,0],[28,14,15,18,0,0],[62,14,15,18,0,0],[37,44,30,26,1,0],[45,34,5,6,2,0],[46,35,1,1,1,0],[62,34,5,6,2,0],[63,35,1,1,1,0],[53,45,5,4,2,0],[32,77,15,10,1,1],[59,77,15,10,1,-1]],[[28,16,40,60,0,0],[33,73,11,16,2,1],[53,73,11,16,2,-1],[30,48,36,32,3,0],[22,51,10,22,1,-1],[64,51,10,22,1,1],[17,29,18,8,1,0],[61,29,18,8,1,0],[25,12,46,43,0,0],[31,23,34,32,1,0],[27,15,37,13,0,0],[37,34,8,12,2,0],[52,34,8,12,2,0],[39,36,3,4,1,0],[54,36,3,4,1,0],[45,48,6,3,2,0],[9,15,4,12,3,1],[5,19,12,4,3,1]],[[28,16,40,34,0,0],[33,73,11,16,2,1],[53,73,11,16,2,-1],[30,48,36,32,3,0],[22,51,10,22,1,-1],[64,51,10,22,1,1],[17,29,18,8,1,0],[61,29,18,8,1,0],[25,12,46,43,0,0],[31,23,34,32,1,0],[27,15,37,13,0,0],[37,34,8,12,2,0],[52,34,8,12,2,0],[39,36,3,4,1,0],[54,36,3,4,1,0],[45,48,6,3,2,0],[9,15,4,12,3,1],[5,19,12,4,3,1]],[[28,16,40,60,0,0],[33,73,11,16,2,1],[53,73,11,16,2,-1],[30,48,36,32,3,0],[22,51,10,22,1,-1],[64,51,10,22,1,1],[25,12,46,43,0,0],[31,23,34,32,1,0],[27,15,37,13,0,0],[37,34,8,12,2,0],[52,34,8,12,2,0],[39,36,3,4,1,0],[54,36,3,4,1,0],[45,48,6,3,2,0],[9,15,4,12,3,1],[5,19,12,4,3,1]],[[28,16,40,34,0,0],[33,73,11,16,2,1],[53,73,11,16,2,-1],[30,48,36,32,3,0],[22,51,10,22,1,-1],[64,51,10,22,1,1],[25,12,46,43,0,0],[31,23,34,32,1,0],[27,15,37,13,0,0],[37,34,8,12,2,0],[52,34,8,12,2,0],[39,36,3,4,1,0],[54,36,3,4,1,0],[45,48,6,3,2,0],[9,15,4,12,3,1],[5,19,12,4,3,1]],[[2,40,26,12,0,1],[25,70,8,17,2,-1],[40,70,8,17,2,1],[59,70,8,17,2,-1],[71,70,8,17,2,1],[21,46,54,32,0,0],[57,24,30,37,0,0],[52,25,13,28,2,0],[76,41,20,16,1,0],[89,42,6,7,2,0],[74,34,5,6,2,0],[75,35,1,1,1,0],[9,15,4,12,3,1],[5,19,12,4,3,1]],[[3,30,12,40,0,1],[28,70,8,17,2,-1],[42,70,8,17,2,1],[58,70,8,17,2,-1],[70,70,8,17,2,1],[22,46,55,31,0,0],[57,24,33,35,0,0],[57,15,12,23,0,0],[77,14,12,22,0,0],[69,43,17,12,1,0],[76,34,5,6,2,0],[77,35,1,1,1,0],[84,43,4,4,2,0],[9,15,4,12,3,1],[5,19,12,4,3,1]],[[12,65,21,17,1,0],[29,48,43,35,0,0],[56,24,33,36,0,0],[59,4,12,34,0,0],[75,2,12,34,0,0],[66,8,4,20,3,0],[79,7,4,20,3,0],[70,36,6,8,2,0],[84,44,5,5,2,0],[34,75,17,12,1,0],[63,73,18,14,1,0],[9,15,4,12,3,1],[5,19,12,4,3,1]],[[28,16,40,60,0,0],[33,73,11,16,2,1],[53,73,11,16,2,-1],[30,48,36,32,3,0],[22,51,10,22,1,-1],[64,51,10,22,1,1],[25,12,46,43,0,0],[31,23,34,32,1,0],[27,15,37,13,0,0],[37,34,8,12,2,0],[52,34,8,12,2,0],[39,36,3,4,1,0],[54,36,3,4,1,0],[45,48,6,3,2,0]],[[28,16,40,34,0,0],[33,73,11,16,2,1],[53,73,11,16,2,-1],[30,48,36,32,3,0],[22,51,10,22,1,-1],[64,51,10,22,1,1],[25,12,46,43,0,0],[32,3,9,24,0,0],[45,0,9,24,0,0],[58,5,9,24,0,0],[31,23,34,32,1,0],[27,15,37,13,0,0],[37,34,8,12,2,0],[52,34,8,12,2,0],[39,36,3,4,1,0],[54,36,3,4,1,0],[45,48,6,3,2,0]],[[28,16,40,34,0,0],[33,73,11,16,2,1],[53,73,11,16,2,-1],[30,48,36,32,3,0],[22,51,10,22,1,-1],[64,51,10,22,1,1],[25,12,46,43,0,0],[32,3,9,24,0,0],[45,0,9,24,0,0],[58,5,9,24,0,0],[31,23,34,32,1,0],[27,15,37,13,0,0],[37,34,8,12,2,0],[52,34,8,12,2,0],[39,36,3,4,1,0],[54,36,3,4,1,0],[45,48,6,3,2,0]],[[28,16,40,60,0,0],[33,73,11,16,2,1],[53,73,11,16,2,-1],[30,48,36,32,3,0],[22,51,10,22,1,-1],[64,51,10,22,1,1],[25,12,46,43,0,0],[31,23,34,32,1,0],[27,15,37,13,0,0],[37,34,8,12,2,0],[52,34,8,12,2,0],[39,36,3,4,1,0],[54,36,3,4,1,0],[45,48,6,3,2,0]],[[28,16,40,34,0,0],[33,73,11,16,2,1],[53,73,11,16,2,-1],[30,48,36,32,3,0],[22,51,10,22,1,-1],[64,51,10,22,1,1],[25,12,46,43,0,0],[31,23,34,32,1,0],[27,15,37,13,0,0],[37,34,8,12,2,0],[52,34,8,12,2,0],[39,36,3,4,1,0],[54,36,3,4,1,0],[45,48,6,3,2,0]],[[28,16,40,34,0,0],[33,73,11,16,2,1],[53,73,11,16,2,-1],[30,48,36,32,3,0],[22,51,10,22,1,-1],[64,51,10,22,1,1],[25,12,46,43,0,0],[31,23,34,32,1,0],[27,15,37,13,0,0],[37,34,8,12,2,0],[52,34,8,12,2,0],[39,36,3,4,1,0],[54,36,3,4,1,0],[45,48,6,3,2,0],[73,35,5,43,2,0],[69,69,13,4,3,0]]];
