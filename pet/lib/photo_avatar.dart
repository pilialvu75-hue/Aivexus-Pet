import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'pet_motion.dart';

enum AvatarKind { human, fox, scientist }

enum AvatarStyle { chibi, cartoon, amigurumi }

/// Local procedural rig: photo-derived palette, independently moving limbs.
/// Not an AI likeness generator or automatic segmentation.
class PhotoAvatar {
  const PhotoAvatar(this.skin, this.hair, this.outfit, {this.faceWidth=16, this.eyeSpacing=9, this.hairLength=0,this.kind=AvatarKind.human,this.portrait=const []});
  final List<int> portrait;
  static const portraitSide=12;
  final AvatarKind kind;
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
  AvatarPainter(this.avatar,this.style,this.phase,this.action,{this.speaking=false});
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
  bool shouldRepaint(covariant AvatarPainter oldDelegate)=>oldDelegate.phase!=phase||oldDelegate.avatar!=avatar||oldDelegate.style!=style||oldDelegate.action!=action||oldDelegate.speaking!=speaking;
}
