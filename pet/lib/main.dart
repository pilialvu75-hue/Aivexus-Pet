import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'pet_motion.dart';

void main() => runApp(const PetApp());

class PetApp extends StatelessWidget {
  const PetApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AIVEXUS Pet',
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('it'),Locale('fr'),Locale('en'),Locale('es')],
    theme: ThemeData.light(), darkTheme: ThemeData.dark(),
    home: const PetHome(),
  );
}
class PetHome extends StatefulWidget {
  const PetHome({super.key});
  @override
  State<PetHome> createState() => _PetHomeState();
}
class _PetHomeState extends State<PetHome> {
  final motion = PetMotion();
  Timer? timer;
  File? photo;
  bool sound = false;
  Future<void> importPhoto() async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.image);
    final path = picked?.files.single.path;
    if (path != null && mounted) setState(() => photo = File(path));
  }
  double width = 0, phase = 0;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 40), (_) {
      if (!mounted || motion.paused) return;
      setState(() {motion.tick(.04, width); phase += .3;});
    });
  }
  @override
  void dispose() {timer?.cancel(); super.dispose();}
  Future<void> overlay(String method) async {
    try {
      final ok = await const MethodChannel('aivexus/pet').invokeMethod<bool>(method);
      if (!mounted) return;
      if (ok == false) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Allow overlay, then press Start again.')));
    } on PlatformException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('AIVEXUS Pet · beta')),
    body: Column(children: [
      Expanded(child: LayoutBuilder(builder: (context, c) {
        width = max(0.0, c.maxWidth - 96);
        return Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(left: motion.x.clamp(0.0,width).toDouble(), bottom: motion.y + 12,
            child: GestureDetector(onTap: () { if(sound) SystemSound.play(SystemSoundType.click); setState(motion.jump); },
              onPanUpdate: (d) => setState(() {motion.x = (motion.x+d.delta.dx).clamp(0.0,width).toDouble();}),
              child: Transform.flip(flipX: motion.direction < 0,
                child: photo == null ? CustomPaint(size: const Size(96,96), painter: SheepPainter(phase, motion.action)) : ClipOval(child: Image.file(photo!,width:96,height:96,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.broken_image))))),
          ),
        ]);
      })),
      Text(motion.action.name),
      Row(mainAxisAlignment: MainAxisAlignment.center,children:[
        IconButton(tooltip:'Import photo',onPressed:importPhoto,icon:const Icon(Icons.add_photo_alternate)),
        IconButton(tooltip:'Restore sheep',onPressed:()=>setState(()=>photo=null),icon:const Icon(Icons.pets)),
        IconButton(tooltip:'Sound',onPressed:()=>setState(()=>sound=!sound),icon:Icon(sound?Icons.volume_up:Icons.volume_off)),
      ]),
      if (Platform.isAndroid) Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        TextButton(onPressed: () => overlay('start'), child: const Text('Start overlay')),
        TextButton(onPressed: () => overlay('stop'), child: const Text('Stop overlay')),
      ]),
      Row(mainAxisAlignment: MainAxisAlignment.center,children:[
        IconButton(tooltip:'Pause / Resume', onPressed:()=>setState(()=>motion.paused=!motion.paused),
          icon:Icon(motion.paused?Icons.play_arrow:Icons.pause)),
        IconButton(tooltip:'Jump',onPressed:()=>setState(motion.jump),icon:const Icon(Icons.arrow_upward)),
      ]),
      Slider(min:20,max:150,value:motion.speed,onChanged:(v)=>setState(()=>motion.speed=v)),
      const SafeArea(child: Text('Offline • 0.1.0-beta.1')),
    ]),
  );
}
class SheepPainter extends CustomPainter {
  SheepPainter(this.phase,this.action);
  final double phase;
  final PetAction action;
  @override
  void paint(Canvas canvas, Size size) {
    final wool=Paint()..color=const Color(0xfff5ead5);
    final dark=Paint()..color=const Color(0xff453c48);
    final sleeping=action==PetAction.sleep;
    final step=sleeping?0.0:sin(phase)*5;
    for (var i=0;i<4;i++) {
      final x=22.0+i*13;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,60,8,22+(i.isEven?step:-step)),const Radius.circular(4)),dark);
    }
    for(final p in const [Offset(22,48),Offset(39,36),Offset(58,38),Offset(66,51),Offset(40,56),Offset(23,58)]) {
      canvas.drawCircle(p,19,wool);
    }
    canvas.drawOval(const Rect.fromLTWH(60,40,30,34),dark);
    canvas.drawOval(const Rect.fromLTWH(55,40,15,10),dark);
    if(sleeping) {
      canvas.drawLine(const Offset(75,53),const Offset(83,53),Paint()..color=Colors.white..strokeWidth=2);
    } else {
      canvas.drawCircle(const Offset(79,53),5,Paint()..color=Colors.white);
      canvas.drawCircle(const Offset(81,53),2,dark);
    }
  }
  @override
  bool shouldRepaint(covariant SheepPainter oldDelegate)=>oldDelegate.phase!=phase||oldDelegate.action!=action;
}
