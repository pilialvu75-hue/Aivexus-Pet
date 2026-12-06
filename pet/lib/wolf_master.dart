import 'package:flutter/material.dart';
import 'sheep_master_frames.dart';

void drawWolfMaster(Canvas canvas,int id,{bool fleece=false,Color? tint}) {
  final data=fleece?wolfFleece:wolfFrames[id];
  final palette=wolfColors.toList();
  if(tint!=null&&tint.toARGB32()!=0xff687384){
    final rgb=tint.toARGB32();
    for(final i in [3,4,5,6,15]){
      final c=wolfColors[i].toARGB32();
      int channel(int shift)=>(((c>>shift&255)*45+(rgb>>shift&255)*55)~/100);
      palette[i]=Color.fromARGB(255,channel(16),channel(8),channel(0));
    }
  }
  final ink=Paint()..isAntiAlias=false;
  const step=96.0/64;
  for(var y=0;y<64;y++){
    var x=0;
    while(x<64){
      final c=data.codeUnitAt(y*64+x);
      var end=x+1;
      while(end<64&&data.codeUnitAt(y*64+end)==c){end++;}
      if(c!=48){
        ink.color=palette[c<=57?c-48:c-87];
        canvas.drawRect(Rect.fromLTRB(x*step,y*step-6,end*step,(y+1)*step-6),ink);
      }
      x=end;
    }
  }
}
