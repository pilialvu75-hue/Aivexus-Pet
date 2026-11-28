import 'dart:typed_data';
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
  try{
   final buffer=await ui.ImmutableBuffer.fromUint8List(widget.bytes);
   ui.ImageDescriptor? descriptor;
   try{
    descriptor=await ui.ImageDescriptor.encoded(buffer);
    final w=descriptor.width,h=descriptor.height;
    final scale=2048/(w>h?w:h);
    codec=await descriptor.instantiateCodec(targetWidth:scale<1?(w*scale).round().clamp(1,2048).toInt():w,targetHeight:scale<1?(h*scale).round().clamp(1,2048).toInt():h);
   }finally{descriptor?.dispose();buffer.dispose();}
   final activeCodec=codec;
   if(activeCodec==null)throw StateError('Image decoder unavailable');
   final frame=await activeCodec.getNextFrame();
   if(!mounted){frame.image.dispose();return;}
   setState(()=>image=frame.image);
  }catch(_){if(mounted)setState(()=>failed=true);}
  finally{codec?.dispose();}
 }
 Rect get crop {
  final im=image!;
  final side=(im.width<im.height?im.width:im.height)/zoom;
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
   Canvas(recorder).drawImageRect(image!,crop,const Rect.fromLTWH(0,0,96,96),Paint()..filterQuality=FilterQuality.medium);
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
  Center(child:AspectRatio(aspectRatio:1,child:CustomPaint(painter:_PortraitPainter(image!,crop)))),
  Text(tr(['Zoom','Zoom','Zoom','Zoom'])),
  Slider(min:1,max:4,value:zoom,onChanged:busy?null:(v)=>setState(()=>zoom=v)),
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
  canvas.drawImageRect(image,crop,Offset.zero&size,Paint()..filterQuality=FilterQuality.medium);
  canvas.drawOval(Rect.fromLTWH(size.width*.24,size.height*.08,size.width*.52,size.height*.62),Paint()..color=Colors.white..style=PaintingStyle.stroke..strokeWidth=2);
 }
 @override bool shouldRepaint(covariant _PortraitPainter oldDelegate)=>oldDelegate.image!=image||oldDelegate.crop!=crop;
}
