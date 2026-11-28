import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'photo_avatar.dart';

/// Explicit local portrait framing; the source image is never persisted.
class PortraitCropPage extends StatefulWidget {
 const PortraitCropPage({super.key,required this.bytes});
 final Uint8List bytes;
 @override State<PortraitCropPage> createState()=>_PortraitCropPageState();
}
class _PortraitCropPageState extends State<PortraitCropPage>{
 ui.Image? image;
 bool failed=false,busy=false;
 double x=.5,y=.5,zoom=1;
 @override void initState(){super.initState();decode();}
 Future<void> decode() async {
  ui.Codec? codec;
  ui.ImmutableBuffer? buffer;
  ui.ImageDescriptor? descriptor;
  try{
   buffer=await ui.ImmutableBuffer.fromUint8List(widget.bytes);
   descriptor=await ui.ImageDescriptor.encoded(buffer);
   final w=descriptor.width,h=descriptor.height;
   if(w<=0||h<=0||w*h>40000000)throw const FormatException('Unsupported image dimensions');
   final scale=1024/(w>h?w:h);
   codec=await descriptor.instantiateCodec(targetWidth:scale<1?(w*scale).round().clamp(1,1024).toInt():w,targetHeight:scale<1?(h*scale).round().clamp(1,1024).toInt():h);
   final frame=await codec.getNextFrame();
   if(!mounted){frame.image.dispose();return;}
   setState(()=>image=frame.image);
  }catch(_){if(mounted)setState(()=>failed=true);}
  finally{codec?.dispose();descriptor?.dispose();buffer?.dispose();}
 }
 Rect get crop {
  final im=image!;
  final side=math.min(im.width,im.height)/zoom;
  return Rect.fromLTWH((im.width-side)*x,(im.height-side)*y,side,side);
 }
 String tr(List<String> labels){
  final i=['it','fr','en','es'].indexOf(Localizations.localeOf(context).languageCode);
  return labels[i<0?2:i];
 }
 Future<void> confirm() async {
  if(busy||image==null)return;
  setState(()=>busy=true);
  try{
   final recorder=ui.PictureRecorder();
   drawFramedPortrait(Canvas(recorder),image!,crop,const Size(96,96));
   final picture=recorder.endRecording();
   ui.Image? output;
   try{
    output=await picture.toImage(96,96);
    final bytes=await output.toByteData(format:ui.ImageByteFormat.png);
    if(bytes==null)throw StateError('Unable to encode portrait');
    final avatar=await PhotoAvatar.fromBytes(bytes.buffer.asUint8List(bytes.offsetInBytes,bytes.lengthInBytes));
    if(mounted)Navigator.pop(context,avatar);
   }finally{output?.dispose();picture.dispose();}
  }catch(_){if(mounted)setState(()=>failed=true);}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override void dispose(){image?.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(tr(['Inquadra il ritratto','Cadre le portrait','Frame portrait','Encuadra el retrato']))),body:failed?Center(child:Text(tr(['Immagine non disponibile','Image indisponible','Image unavailable','Imagen no disponible']))):image==null?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(16),children:[
  Text(tr(['Centra il viso nella parte superiore e lascia un po’ di spazio per gli abiti.','Centre le visage en haut et laisse un peu de place aux vêtements.','Center the face in the upper part and leave some room for clothing.','Centra el rostro arriba y deja espacio para la ropa.'])),
  const SizedBox(height:12),
  Center(child:LayoutBuilder(builder:(context,c){
   final edge=math.min(c.maxWidth,math.min(360.0,MediaQuery.sizeOf(context).height*.43));
   return SizedBox.square(dimension:edge,child:Listener(
    onPointerSignal:(event){if(!busy&&event is PointerScrollEvent)setState(()=>zoom=(zoom-event.scrollDelta.dy*.002).clamp(.35,4.0).toDouble());},
    child:GestureDetector(
     onPanUpdate:busy?null:(d)=>setState((){x=(x-d.delta.dx/edge).clamp(0.0,1.0).toDouble();y=(y-d.delta.dy/edge).clamp(0.0,1.0).toDouble();}),
     child:CustomPaint(painter:_PortraitPainter(image!,crop)),
    ),
   ));
  })),
  Text(tr(['Trascina la foto o usa la rotellina.','Déplacez la photo ou utilisez la molette.','Drag the photo or use the mouse wheel.','Arrastra la foto o usa la rueda.'])),
  TextButton(onPressed:busy?null:()=>setState((){x=.5;y=.5;zoom=.65;}),child:Text(tr(['Centra e riduci','Centrer et réduire','Center and zoom out','Centrar y reducir']))),
  Text(tr(['Zoom','Zoom','Zoom','Zoom'])),
  Slider(min:.35,max:4,value:zoom,onChanged:busy?null:(v)=>setState(()=>zoom=v)),
  Text(tr(['Orizzontale','Horizontal','Horizontal','Horizontal'])),
  Slider(value:x,onChanged:busy?null:(v)=>setState(()=>x=v)),
  Text(tr(['Verticale','Vertical','Vertical','Vertical'])),
  Slider(value:y,onChanged:busy?null:(v)=>setState(()=>y=v)),
  FilledButton(onPressed:busy?null:confirm,child:Text(tr(['Crea personaggio','Créer le personnage','Create character','Crear personaje']))),
 ]));
}
class _PortraitPainter extends CustomPainter{
 _PortraitPainter(this.image,this.crop);
 final ui.Image image;
 final Rect crop;
 @override void paint(Canvas canvas,Size size){
  drawFramedPortrait(canvas,image,crop,size);
  canvas.drawOval(Rect.fromLTWH(size.width*.24,size.height*.08,size.width*.52,size.height*.62),Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=2);
 }
 @override bool shouldRepaint(covariant _PortraitPainter oldDelegate)=>oldDelegate.image!=image||oldDelegate.crop!=crop;
}

void drawFramedPortrait(Canvas canvas,ui.Image image,Rect crop,Size size){
 final bounds=Rect.fromLTWH(0,0,image.width.toDouble(),image.height.toDouble());
 final src=crop.intersect(bounds);
 canvas.drawRect(Offset.zero&size,Paint()..color=const Color(0xffddd6ce));
 if(src.isEmpty)return;
 final dest=Rect.fromLTRB((src.left-crop.left)/crop.width*size.width,(src.top-crop.top)/crop.height*size.height,(src.right-crop.left)/crop.width*size.width,(src.bottom-crop.top)/crop.height*size.height);
 canvas.drawImageRect(image,src,dest,Paint()..filterQuality=FilterQuality.medium);
}
