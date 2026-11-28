import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Render the existing character only, without UI or source photograph.
Future<Uint8List> renderPetPng(CustomPainter painter,{int pixels=512,bool transparent=true}) async {
 if(![512,1024,2048].contains(pixels))throw ArgumentError.value(pixels,'pixels');
 final recorder=ui.PictureRecorder();
 final canvas=Canvas(recorder);
 final edge=pixels.toDouble();
 if(!transparent)canvas.drawColor(const Color(0xfffaf5eb),BlendMode.src);
 final margin=edge*.08;
 canvas.translate(margin,margin);
 painter.paint(canvas,Size.square(edge-margin*2));
 final picture=recorder.endRecording();
 try{
  final image=await picture.toImage(pixels,pixels);
  try{
   final data=await image.toByteData(format:ui.ImageByteFormat.png);
   if(data==null)throw StateError('PNG encoding failed');
   return data.buffer.asUint8List(data.offsetInBytes,data.lengthInBytes);
  }finally{image.dispose();}
 }finally{picture.dispose();}
}
