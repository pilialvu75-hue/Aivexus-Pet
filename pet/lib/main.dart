import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'pet_motion.dart';
import 'sheep_scenes.dart';
import 'sheep_ufo_frames.dart';
import 'reused_motion.dart';
import 'reused_layout.dart';
import 'photo_avatar.dart';
import 'avatar_editor.dart';
import 'portrait_crop.dart';
import 'pet_export.dart';
import 'pet_presets.dart';
import 'pet_roles.dart';
import 'pet_activities.dart';
import 'pet_sound_settings.dart';
import 'package:aivexus_original_diagnostics/aivexus_original_diagnostics.dart';
import 'pet_updater.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aivexus_original_updater/aivexus_original_updater.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {await DiagnosticSession.instance.start();} catch (_) { /* Local companion remains available. */ }
  runApp(const PetApp());
}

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
class _PetHomeState extends State<PetHome> with WidgetsBindingObserver {
  final motion = PetMotion();
  PetUpdater? updater;
  String installedVersion='';
  void record(DiagnosticComponent component,DiagnosticEvent event){
    AivexusDiagnostics.instance.record(component,event);
  }
  bool updateNoticeShown=false;
  void updateChanged(){
    final s=updater?.manager.state.value;
    if(!mounted||s==null||!s.hasUpdate||s.usedCachedManifest||updateNoticeShown)return;
    updateNoticeShown=true;
    WidgetsBinding.instance.addPostFrameCallback((_){
      if(!mounted)return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Update available: ${s.latestManifest?.version ?? ""}'),action:SnackBarAction(label:'Update',onPressed:()=>updater?.open(context))));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }
  Future<void> initUpdater() async {
    try {
      final info=await PackageInfo.fromPlatform();
      if(mounted)setState(()=>installedVersion=info.version);
      final value=await PetUpdater.initialize();
      if(!mounted){value?.dispose();return;}
      setState(()=>updater=value);
      value?.manager.state.addListener(updateChanged);
      updateChanged();
    } catch (_) { record(DiagnosticComponent.updater,DiagnosticEvent.failed); }
  }
  final track = MotionTrack();
  final drag = DragVelocity();
  final clock = Stopwatch()..start();
  bool dragging = false;
  double get now => clock.elapsedMicroseconds / 1000;
  double toss = 0;
  Timer? timer;
  bool foreground=true;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state){
    foreground=state==AppLifecycleState.resumed;
    if(!foreground){dragging=false;toss=0;final player=previewAudio;if(player!=null)unawaited(player.stop().catchError((Object _){}));}
  }
  PhotoAvatar? photo;
  AvatarStyle style = AvatarStyle.chibi;
  bool sound = false;
  AudioPlayer? previewAudio;
  Future<void> playPreviewEffect() async {
    if(!sound)return;
    try {
      if(photo!=null){await SystemSound.play(SystemSoundType.click);return;}
      final player=previewAudio??=AudioPlayer();
      await player.stop();
      if(!mounted||!sound||!foreground)return;
      await player.play(AssetSource('audio/pet_bleat.wav'),volume:1);
    } catch (_) {
      record(DiagnosticComponent.runtime,DiagnosticEvent.failed);
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(exportLabel(['Audio non disponibile','Audio indisponible','Audio unavailable','Audio no disponible']))));
    }
  }
  Future<void> toggleEffects() async {
    setState(()=>sound=!sound);
    await PetSoundSettings.saveEffects(sound);
    await syncNativeEffects();
    if(!sound){await previewAudio?.stop();}else{await playPreviewEffect();}
  }
  Future<void> syncNativeEffects() async {
    try {
      if(Platform.isAndroid){
        await const MethodChannel('aivexus/pet').invokeMethod<bool>('effects',{'enabled':sound});
      }else if(Platform.isWindows){
        final root=Platform.environment['LOCALAPPDATA'];
        if(root==null)return;
        final dir=Directory('$root\\AIVEXUS Pet');
        await dir.create(recursive:true);
        await File('${dir.path}\\effects.txt').writeAsString(sound?'1':'0',flush:true);
      }
    } catch (_) {record(DiagnosticComponent.storage,DiagnosticEvent.failed);}
  }
  bool avatarReady = false;
  Future<void> restoreAvatar() async {
    try {
      final p=await SharedPreferences.getInstance();
      final colors=p.getStringList('pet.avatar.colors');
      final savedStyle=p.getString('pet.avatar.style');
      if(!mounted) return;
      setState(() {
        sound=p.getBool(PetSoundSettings.effectsKey)??false;
        photo=PhotoAvatar.fromStorage(colors);
        style=AvatarStyle.values.firstWhere((s)=>s.name==savedStyle,orElse:()=>AvatarStyle.chibi);
        avatarReady=true;
      });
      await syncWindowsAvatar();
      await syncNativeEffects();
      await PetSoundSettings.syncNativeMode(DialogueMode.parse(p.getString(PetSoundSettings.modeKey)));
      record(DiagnosticComponent.storage,DiagnosticEvent.completed);
    } catch (_) {record(DiagnosticComponent.storage,DiagnosticEvent.failed);if(mounted)setState(()=>avatarReady=true);}
  }
  Future<void> avatarWrites=Future<void>.value();
  Future<void> syncWindowsAvatar() {
    final next=avatarWrites.then((_)=>writeWindowsAvatar());
    avatarWrites=next.catchError((Object error){record(DiagnosticComponent.storage,DiagnosticEvent.failed);});
    return next;
  }
  Future<void> writeWindowsAvatar() async {
    if(!Platform.isWindows) return;
    final root=Platform.environment['LOCALAPPDATA'];
    if(root==null) return;
    final dir=Directory('$root\\AIVEXUS Pet');
    await dir.create(recursive:true);
    final f=File('${dir.path}\\avatar-rig.txt');
    final a=photo;
    if(a==null){if(await f.exists()) await f.delete();await File('${dir.path}\\sheep-style.txt').writeAsString(style.index.toString(),flush:true);return;}
    final tmp=File('${f.path}.tmp');
    await tmp.writeAsString('${a.skin.toARGB32()} ${a.hair.toARGB32()} ${a.outfit.toARGB32()} ${style.index} ${a.faceWidth} ${a.eyeSpacing} ${a.hairLength} ${a.kind.index} ${a.portrait.join(' ')}',flush:true);
    await tmp.rename(f.path);
  }
  Future<void> saveAvatar() async {
    final avatar=photo;
    final selected=style.name;
    try {
      final p=await SharedPreferences.getInstance();
      if(avatar==null) {await p.remove('pet.avatar.colors');}
      else {await p.setStringList('pet.avatar.colors',avatar.toStorage());}
      await p.setString('pet.avatar.style',selected);
      await syncWindowsAvatar();
    } catch (_) {if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Unable to save avatar')));}
  }
  Future<void> importPhoto() async {
    try {
      final picked = await FilePicker.platform.pickFiles(type: FileType.image);
      final path = picked?.files.single.path;
      if (path == null) return;
      final file=File(path);
      if(await file.length()>20*1024*1024) throw const FormatException('Image too large');
      final bytes=await file.readAsBytes();
      if(!mounted)return;
      final avatar=await Navigator.of(context).push<PhotoAvatar>(MaterialPageRoute(builder:(_)=>PortraitCropPage(bytes:bytes)));
      if(avatar==null||!mounted)return;
      final confirmed=await Navigator.of(context).push<PhotoAvatar>(MaterialPageRoute(builder:(_)=>AvatarEditor(initial:avatar,style:style)));
      if(confirmed==null||!mounted)return;
      setState(()=>photo=confirmed);await saveAvatar();record(DiagnosticComponent.runtime,DiagnosticEvent.completed);
    } catch (_) {
      record(DiagnosticComponent.runtime,DiagnosticEvent.failed);
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(exportLabel(['Impossibile aprire la foto. Prova JPG o PNG.','Impossible d’ouvrir la photo. Essayez JPG ou PNG.','Unable to open photo. Try JPG or PNG.','No se puede abrir la foto. Prueba JPG o PNG.']))));
    }
  }
  Future<void> choosePreset() async {
    final selected=await Navigator.of(context).push<PhotoAvatar>(MaterialPageRoute(
      builder:(_)=>PresetPicker(style:style)));
    if(selected!=null&&mounted){setState(()=>photo=selected);await saveAvatar();}
  }
  Future<void> editAvatar() async {
    final current=photo;
    if(current==null)return;
    final edited=await Navigator.of(context).push<PhotoAvatar>(MaterialPageRoute(
      builder:(_)=>AvatarEditor(initial:current,style:style)));
    if(edited!=null&&mounted){setState(()=>photo=edited);await saveAvatar();}
  }
  bool exporting=false;
  String exportLabel(List<String> labels){
    final i=['it','fr','en','es'].indexOf(Localizations.localeOf(context).languageCode);
    return labels[i<0?2:i];
  }
  Future<void> exportCharacter() async {
    if(exporting)return;
    final avatar=photo;
    final selectedStyle=style;
    final options=await showDialog<(int,bool)>(context:context,builder:(dialogContext){
      int pixels=512;
      bool transparent=true;
      return StatefulBuilder(builder:(context,change)=>AlertDialog(
        title:Text(exportLabel(['Esporta PNG','Exporter PNG','Export PNG','Exportar PNG'])),
        content:Column(mainAxisSize:MainAxisSize.min,children:[
          DropdownButton<int>(value:pixels,items:[for(final n in [512,1024,2048])DropdownMenuItem(value:n,child:Text('$n × $n'))],onChanged:(v){if(v!=null)change(()=>pixels=v);}),
          SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(exportLabel(['Sfondo trasparente','Fond transparent','Transparent background','Fondo transparente'])),value:transparent,onChanged:(v)=>change(()=>transparent=v)),
        ]),
        actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:Text(MaterialLocalizations.of(context).cancelButtonLabel)),FilledButton(onPressed:()=>Navigator.pop(dialogContext,(pixels,transparent)),child:Text(exportLabel(['Esporta','Exporter','Export','Exportar'])))],
      ));
    });
    if(options==null||!mounted)return;
    setState(()=>exporting=true);
    try{
      final painter=avatar==null?SheepPainter(500,PetAction.walk,style:selectedStyle):AvatarPainter(avatar,selectedStyle,500,PetAction.walk);
      final bytes=await renderPetPng(painter,pixels:options.$1,transparent:options.$2);
      final path=await FilePicker.platform.saveFile(dialogTitle:exportLabel(['Salva personaggio','Enregistrer le personnage','Save character','Guardar personaje']),fileName:'AIVEXUS-Pet-${options.$1}.png',type:FileType.custom,allowedExtensions:['png'],bytes:bytes);
      if(path!=null&&mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(exportLabel(['PNG esportato','PNG exporté','PNG exported','PNG exportado']))));
    }catch(_){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(exportLabel(['Esportazione non riuscita','Échec de l’exportation','Export failed','Error de exportación']))));
    }finally{if(mounted)setState(()=>exporting=false);}
  }
  double width = 0, phase = 0;
  int? previewSheepScene;
  double previewSceneElapsed=0;
  bool previewSheepMarathon=false;
  int? lastPreviewSheepScene;

  Future<void> chooseSheepScene() async {
    final id=await showDialog<int>(context:context,builder:(ctx)=>SimpleDialog(title:Text(exportLabel(['Teatrini della pecora','Scènes du mouton','Sheep scenes','Escenas de la oveja'])),children:[for(final entry in sheepScenes.entries) SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,entry.key),child:Text(exportLabel(entry.value)))]));
    if(id==null||!mounted||photo!=null)return;
    setState((){previewSheepMarathon=false;previewSheepScene=id;lastPreviewSheepScene=id;previewSceneElapsed=0;motion.paused=false;});
  }
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(initUpdater());
    unawaited(restoreAvatar());
    track.reset(Offset.zero, now);
    timer = Timer.periodic(const Duration(milliseconds: 40), (_) {
      if (!mounted || !foreground || motion.paused || dragging || ModalRoute.of(context)?.isCurrent==false) return;
      setState(() {
        if(photo==null&&previewSheepScene!=null){previewSceneElapsed+=40;if(previewSceneElapsed>=SheepPainter.sceneDuration(previewSheepScene!)){final next=previewSheepMarathon?nextSheepScene(previewSheepScene!):null;previewSheepScene=next;previewSceneElapsed=0;if(next!=null){lastPreviewSheepScene=next;}else{previewSheepMarathon=false;}}phase=now;return;}
        previewSheepScene=null;previewSheepMarathon=false;
        motion.tick(.04, width);
        motion.x = (motion.x + toss).clamp(0.0,width).toDouble();
        toss *= .82;
        track.moveTo(Offset(motion.x,motion.y),now,40);
        phase = now;
      });
    });
  }
  @override
  void dispose() {WidgetsBinding.instance.removeObserver(this);timer?.cancel(); final player=previewAudio;if(player!=null)unawaited(player.dispose()); updater?.manager.state.removeListener(updateChanged); updater?.dispose(); super.dispose();}
  Future<void> overlay(String method) async {
    try {
      final ok = await const MethodChannel('aivexus/pet').invokeMethod<bool>(method, photo==null ? <String,Object>{'style':style.name} : <String,Object>{'skin':photo!.skin.toARGB32().toSigned(32),'hair':photo!.hair.toARGB32().toSigned(32),'outfit':photo!.outfit.toARGB32().toSigned(32),'style':style.name,'faceWidth':photo!.faceWidth,'eyeSpacing':photo!.eyeSpacing,'hairLength':photo!.hairLength,'kind':photo!.kind.index,'portrait':Int32List.fromList(photo!.portrait)});
      if (!mounted) return;
      if (ok == false) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(exportLabel(['Autorizza la visualizzazione sopra le app, torna qui e premi Mostra sullo schermo.','Autorisez la superposition, revenez et appuyez sur Afficher.','Allow display over other apps, return and press Show on screen.','Autoriza la superposición, vuelve y pulsa Mostrar en pantalla.']))));
    } on PlatformException catch (e) {
      record(DiagnosticComponent.runtime,DiagnosticEvent.failed);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const HiddenDiagnosticsEntry(child:Text('AIVEXUS Pet · beta')),actions:[IconButton(tooltip:'Activities',icon:const Icon(Icons.chat_bubble_outline),onPressed:()=>Navigator.of(context).push<void>(MaterialPageRoute(builder:(_)=>PetActivities(avatar:photo,style:style)))),IconButton(tooltip:'Roles',icon:const Icon(Icons.psychology),onPressed:()=>Navigator.of(context).push<void>(MaterialPageRoute(builder:(_)=>const PetRolesPage()))),if(updater!=null) ValueListenableBuilder<UpdateState>(valueListenable:updater!.manager.state,builder:(_,state,__)=>IconButton(tooltip:'Updates',icon:Icon(state.hasUpdate?Icons.system_update:Icons.update),onPressed:()=>updater!.open(context)))]),
    body: Column(children: [
      Expanded(child: LayoutBuilder(builder: (context, c) {
        width = max(0.0, c.maxWidth - 96);
        return Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(left: track.sample(now).dx.clamp(0.0,width).toDouble(), bottom: max(0.0,track.sample(now).dy) + 12,
            child: GestureDetector(onTap: () { if(sound&&photo==null) unawaited(playPreviewEffect()); setState((){previewSheepScene=null;previewSheepMarathon=false;motion.jump();}); },
              onPanStart: (_) { previewSheepScene=null;previewSheepMarathon=false;dragging=true; toss=0; drag.reset(Offset(motion.x,motion.y),now); },
              onPanUpdate: (d) => setState(() {motion.x = (motion.x+d.delta.dx).clamp(0.0,width).toDouble(); track.reset(Offset(motion.x,motion.y),now); drag.add(Offset(motion.x,motion.y),now);}),
              onPanEnd: (_) { toss=drag.tossForce(now).dx.clamp(-18.0,18.0).toDouble(); dragging=false; },
              onPanCancel: () { dragging=false; toss=0; },
              child: Transform.flip(flipX: motion.direction < 0,
                child: photo == null ? CustomPaint(size: const Size(96,96), painter: SheepPainter(phase, motion.action,style:style,scene:previewSheepScene,elapsed:previewSceneElapsed)) : CustomPaint(size:const Size(96,96),painter:AvatarPainter(photo!,style,phase,motion.action)))),
          ),
        ]);
      })),
      Text(photo==null&&previewSheepScene!=null?exportLabel(sheepScenes[previewSheepScene]!):motion.action.name),
      DropdownButton<AvatarStyle>(value:style,items:AvatarStyle.values.map((s)=>DropdownMenuItem(value:s,child:Text(s.name))).toList(),onChanged:(s){if(s!=null){setState(()=>style=s);unawaited(saveAvatar());}}),
      Row(mainAxisAlignment: MainAxisAlignment.center,children:[
        IconButton(tooltip:exportLabel(['Esporta PNG','Exporter PNG','Export PNG','Exportar PNG']),onPressed:avatarReady&&!exporting?exportCharacter:null,icon:const Icon(Icons.download)),
        if(photo!=null) IconButton(tooltip:'Customize avatar',onPressed:editAvatar,icon:const Icon(Icons.tune)),
        IconButton(tooltip:'Preset characters',onPressed:avatarReady?choosePreset:null,icon:const Icon(Icons.groups)),
        IconButton(tooltip:'Import photo',onPressed:avatarReady?importPhoto:null,icon:const Icon(Icons.add_photo_alternate)),
        IconButton(tooltip:'Restore sheep',onPressed:avatarReady?(){setState(()=>photo=null);unawaited(saveAvatar());}:null,icon:const Icon(Icons.pets)),
        IconButton(tooltip:effectsLabel(Localizations.localeOf(context).languageCode),onPressed:avatarReady?toggleEffects:null,icon:Icon(sound?Icons.volume_up:Icons.volume_off)),
      ]),
      if (photo==null) TextButton.icon(onPressed:avatarReady?chooseSheepScene:null,icon:const Icon(Icons.theater_comedy),label:Text(exportLabel(['Prova teatrino','Tester une scène','Test scene','Probar escena']))),
      if(photo==null) Wrap(alignment:WrapAlignment.center,children:[TextButton.icon(onPressed:avatarReady?()=>setState((){if(previewSheepMarathon){previewSheepMarathon=false;previewSheepScene=null;}else{previewSheepMarathon=true;previewSheepScene=sheepScenes.keys.first;lastPreviewSheepScene=previewSheepScene;previewSceneElapsed=0;motion.paused=false;}}):null,icon:Icon(previewSheepMarathon?Icons.stop:Icons.playlist_play),label:Text(previewSheepMarathon?exportLabel(['Ferma sequenza','Arrêter la séquence','Stop sequence','Detener secuencia']):exportLabel(['Prova tutti','Tout essayer','Play all','Probar todos']))),if(lastPreviewSheepScene!=null) TextButton.icon(onPressed:()=>setState((){previewSheepMarathon=false;previewSheepScene=lastPreviewSheepScene;previewSceneElapsed=0;motion.paused=false;}),icon:const Icon(Icons.replay),label:Text(exportLabel(['Ripeti','Rejouer','Replay','Repetir']))) ]),
      if(Platform.isAndroid&&photo==null&&lastPreviewSheepScene!=null) TextButton(onPressed:() async {final id=previewSheepScene??lastPreviewSheepScene;if(id==null)return;try{final ok=await const MethodChannel('aivexus/pet').invokeMethod<bool>('startSheepScene',{'scene':id,'style':style.name});if(!context.mounted)return;if(ok!=true)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(exportLabel(['Autorizza la sovrapposizione e riprova','Autorisez la superposition et réessayez','Allow overlay and retry','Autoriza la superposición y reintenta']))));}on PlatformException catch(e){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.message??e.code)));}},child:Text(exportLabel(['Riproduci sullo schermo','Jouer à l’écran','Play on screen','Reproducir en pantalla']))),
      if (Platform.isAndroid) Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        FilledButton.icon(onPressed: () => overlay('start'), icon:const Icon(Icons.pets),label:Text(exportLabel(['Mostra sullo schermo','Afficher à l’écran','Show on screen','Mostrar en pantalla']))),
        TextButton(onPressed: () => overlay('stop'), child: Text(exportLabel(['Nascondi','Masquer','Hide','Ocultar']))),
      ]),
      Row(mainAxisAlignment: MainAxisAlignment.center,children:[
        IconButton(tooltip:'Pause / Resume', onPressed:()=>setState(()=>motion.paused=!motion.paused),
          icon:Icon(motion.paused?Icons.play_arrow:Icons.pause)),
        IconButton(tooltip:'Jump',onPressed:()=>setState(motion.jump),icon:const Icon(Icons.arrow_upward)),
      ]),
      Slider(min:20,max:150,value:motion.speed,onChanged:(v)=>setState(()=>motion.speed=v)),
      SafeArea(child: Text('AIVEXUS Pet • $installedVersion')),
    ]),
  );
}
const _retroSheepFrames = <String>['00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000ff00000000000000000000000000001f3f2f119000000000000000000d11119b88a91d110000000000000000019bbda777762a3211200000000000d0128777777777788888c100000000011116777777777773887773f00000001c887777777777762e98777110000001187777777777777145377a611000000117777777777778f4528734ec1000000117777777777778d555ce3ebd100000091a77777777777825553c8b9121f0000027777777777777a15524eb32e2100002877777777777777211ffe8beee10001887777777777777777722444eec100018877a777777777777773f44ee4110001f877a77777777777777893344f1200009a777777777777777777712ff190000012677777777777777767a61111000000096777777777aa777786629000000000016a7777777636aaa7a2f1000000000000166a7666776663a11910000000000000916666d6666af11999910000000000000019911133611011111f000000000000001999111112000011900000000000000019111000000000000000000000000000911110000000000000000000000000000111000000000000000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001dff22211c00000000000000000011111888891e910000000000000000019cb287777ad8811190000000000000198777777777788888a100000000091119777777777772888779200000001c88a7777777777a1e1877aa100000021b87777777777781551aa63910000001287777777777779541871fc310000001977777777777772554efccb2290000011a777777777777255433cb1121200000d7777777777777a1559cebe1c31000026777777777777773119448beec10001f777777777777777777134eeee4100017777777777777777777614eeec110001977a77777777777777781334431100021a7aa77777777777777781d331900000196a7a777777777777777a11110000000fa777777777777777777a10000000000f67787777777777776aa9100000000000196aa66a776666a613110000000000002196666666666a11119000000000000911199113aa321191100000000000000f1199911f11119991d000000000000000f1999120000199910000000000000000011110000002111f0000000000000000001110000000119000000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000d9990000000000000000000000009dff1cab2111100000000000000000011111c888891f41000000000000000001fbb6777777f88c1110000000000d00938777777777788888a900000000011116877777777773a8887f100000021a87677777777776145888831100000128877777777777a155577661110000013777777777777825e137c383f1000001f77777777777782554d42aa211000009177777777777772554144bf111100001a777777777777771559e4bb3e42100ff87777777777777731183eebee449001877777777777777778882eeeee3c100187777777777777777778fceee43110016777777777777777777723334c110009f7aa77777777777777778923f210000013a77a77777777777aa77711110000000178777aa777777a6a11a290000000000177777767777a6aa711110000000000001666a6666666df9199110000000000001136666666669111991100000000000021991119991190291110000000000000111111001110000099d00000000000001199100000000000000000000000000001110000000000000000000000000000000000000000000000000000000000000000000000000000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000d1110000000000000000000000011121bbbb190111000000000000000001f31c8888bd1911000000000000000f187777777777777810000000000001918877777777777777819120000000229c787777777777777881f110000009145f887777777777777894551f0000145229a87887777777378779d54510014221a777a111877773111a78e1149001525517761ca81aaa39aba13814159f01955597ffbbbbb1d2dabbbb16155510001112af1bbb3bb8fccbb8cbb1a11120000996891bbbfbbaf3cbb3cbb1739000009877711bbbbbbcfc28bbbb3187790000a7777919bbbbc2f2ddbbbc977778f00177777a3d11113cd24c1111a7777832017777777f3ccccc91cccc6f777776d2011a677776888ccc3aeca887777a631f001127777777778d22877777777f91200002d777777777788777777777761000000f177777777777777777777761100000009966a777777777777777671100000000011167776677777677a62110000000000002166666a77766666610000000000000002199119a669119112000000000000000019911c119b1999100000000000000000199118888b1999100000000000000000f1113333ff0111d00000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111110000000000000000000000011113888811110000000000000002012886a77777768899010000000000211c877777777777777611000000000011188777777777777777f1100000000144337777777777777772544100000d5e551a777777777777777a95155d0091425187777a3877877fa888814151009155e188766119a77a2191a881355100d155517829fc33dddf4ccc1da225110000199881f83dc44444ccc1c1686f1000001a888148111b4444b111939878100001f7783248112b444483113c187711009987773f48bb8c4444c8bbc41877719099877771444cc43fd444444ff77771d09977777d1c444429d1444431a88771d091277777a934c44444443398787a920000217777777ac399992277777873200000d1a87777777accc677777777760000009166a7777777888877777a66311000000d1397a777677777aa77662211000000009221a66666aaaa6666a2111000000000000113a616666622661190000000000000021999111111119911f00000000000000019991f8888219912000000000000000011991fa88c91991200000000000000000111d333333911200000000000000000000000000000000000000000'];
const _retroSheepColors = <Color>[Color(0x00000000),Color(0xff271c2f),Color(0xff564564),Color(0xff927196),Color(0xffc18bc2),Color(0xff8e28a4),Color(0xffdec78b),Color(0xfffff2b3),Color(0xfffffbdb),Color(0xff39363c),Color(0xffefdfae),Color(0xffffffff),Color(0xffbcaac2),Color(0xff654976),Color(0xffe7a1b6),Color(0xff7c698f)];
void _drawRetroSheep(Canvas canvas,int id){
  final data=_retroSheepFrames[id];
  final ink=Paint()..isAntiAlias=false;
  for(var y=0;y<32;y++){var x=0;while(x<32){final c=data.codeUnitAt(y*32+x);var end=x+1;while(end<32&&data.codeUnitAt(y*32+end)==c){end++;}
    if(c!=48){ink.color=_retroSheepColors[c<=57?c-48:c-87];canvas.drawRect(Rect.fromLTRB(x*3.0,y*3.0-6,end*3.0,y*3.0-3),ink);}x=end;}}
}
class SheepPainter extends CustomPainter {
  SheepPainter(this.phase,this.action,{this.style=AvatarStyle.chibi,this.scene,this.elapsed=0});
  final int? scene;
  final double elapsed;
  static double sceneDuration(int id)=>id==35?8000:id==34?9600:id>=13?6000:id==0?4000:id==3||id==8?3600:2800;
  final AvatarStyle style;
  final double phase;
  final PetAction action;
  @override
  void paint(Canvas canvas, Size size) {
    final wool=Paint()..color=(style==AvatarStyle.cartoon?const Color(0xfffff8ee):const Color(0xfff5ead5));
    final dark=Paint()..color=const Color(0xff453c48);
    final sleeping=scene==null?action==PetAction.sleep:scene==0||scene==18;
    final state = switch(action) {
      PetAction.sleep => SpriteState.idle, PetAction.jump => SpriteState.jumping,
      PetAction.stumble => SpriteState.failed, PetAction.dance => SpriteState.waving,
      _ => SpriteState.runningRight,
    };
    final clip = clips[state]!;
    final frame = clip.frameAt(phase);
    final cycle=frame * 2 * pi / clip.frames;
    final bounds = calculateMotionBounds(geometry:const Size(96,96),anchor:const Offset(48,96),carrier:size,padding:0);
    canvas.save();
    canvas.translate(bounds.left,bounds.top);
    canvas.scale(bounds.width/96,bounds.height/96);
    if(style==AvatarStyle.chibi&&(scene==null||scene==11||scene==7)){
      final id=scene==7||action==PetAction.stumble?3:action==PetAction.sleep?4:action==PetAction.jump?1:((phase/(scene==11?120:200)).floor()%3);
      _drawRetroSheep(canvas,id);canvas.restore();return;
    }
    if(scene==34){
      final frame=ufoFrames[ufoFrameIndex[(elapsed/40).floor().clamp(0,239).toInt()]];
      final ink=Paint();
      for(var i=0;i<frame.length;i+=5){
        ink.color=Color(ufoPalette[frame[i+4]]);
        canvas.drawOval(Rect.fromLTWH(frame[i].toDouble(),frame[i+1].toDouble(),frame[i+2].toDouble(),frame[i+3].toDouble()),ink);
      }
      canvas.restore();return;
    }
    final t=scene==null?0.0:(elapsed/sceneDuration(scene!)).clamp(0.0,1.0).toDouble();
    final beat=sin(t*pi*8);
    final gait=scene==null?1.0:scene==11||scene==12||scene==15?min(1.0,min(t*8,(1-t)*8)):0.0;
    final water=Paint()..color=const Color(0xff64b9dd);
    final green=Paint()..color=const Color(0xff6ba350);
    final gold=Paint()..color=const Color(0xffe6ae42);
    void oval(double x,double y,double w,double h,Paint p)=>canvas.drawOval(Rect.fromLTWH(x,y,w,h),p);
    if(scene==2){final wood=Paint()..color=const Color(0xffa57449);canvas.drawRect(const Rect.fromLTWH(80,60,4,26),wood);canvas.drawRect(const Rect.fromLTWH(92,60,4,26),wood);canvas.drawRect(const Rect.fromLTWH(78,66,18,4),wood);}
    if(scene==4||scene==5||scene==8||scene==25&&t>.45)oval(8,78,87,12,water);
    if(scene==3)oval(73,77,22,8,green);
    if(scene==6){canvas.drawRect(const Rect.fromLTWH(85,67,2,18),green);for(var i=0;i<5;i++){final q=i*2*pi/5;canvas.drawCircle(Offset(86+cos(q)*5,64+sin(q)*5),4,Paint()..color=const Color(0xffeb9bbd));}canvas.drawCircle(const Offset(86,64),3,gold);}
    if(scene==13||scene==14){final grey=Paint()..color=const Color(0xff687384);final wx=scene==13?5+beat*6:6.0;oval(wx,63,29,17,grey);oval(wx+20,51,14,20,grey);oval(wx+27,62,12,7,dark);oval(wx+20,44,5,12,grey);oval(wx+28,44,5,12,grey);for(var i=0;i<3;i++){oval(wx+6+i*8,77,4,9,dark);}}
    if(scene==35){
      final tub=Paint()..color=const Color(0xffc7dce5);
      oval(5,76,86,20,tub);
      oval(8,74,80,9,water);
    }
    canvas.save();
    if(scene==35){
      final q=(t/.35).clamp(0.0,1.0);
      double ease(double v){final u=v.clamp(0.0,1.0);return u*u*(3-2*u);}
      final tick=t*200;
      final dy=tick<70?-100+100*q*q:tick<78?12*ease((tick-70)/8):tick<94?12*(1-ease((tick-78)/16)):tick<145?sin((tick-94)*.19)*2:tick<180?-sin((tick-145)*pi/35)*25:0.0;
      canvas.translate(0,dy);
      if(tick>=180&&tick<=195){canvas.translate(48,58);canvas.rotate(sin(tick*1.4)*.16*(196-tick)/16);canvas.translate(-48,-58);}
      if(tick>=15&&tick<70){for(var i=0;i<4;i++){oval(25.0+i*12+sin(tick*.19+i)*5,3.0+i*5,15,13,Paint()..color=const Color(0x69606067));}}
      if(t>.075&&t<.35){
        for(var i=0;i<5;i++){
          final x=20.0+i*10+sin(t*120+i)*5;
          oval(x,8.0+i*8,18,22,Paint()..color=const Color(0xffee5e22));
          oval(x+5,15.0+i*8,8,15,gold);
        }
      }
      if(tick>=70){wool.color=Color.lerp(const Color(0xff464142),wool.color,((tick-105)/40).clamp(0.0,1.0))!;}
    }
    if(scene==13||scene==14){canvas.translate(42,36);canvas.scale(.55,.55);}
    if(scene==1||scene==2||scene==12)canvas.translate(0,-beat.abs()*15);
    if(scene==4)canvas.translate(0,-sin(t*pi).abs()*8);
    if(scene==32)canvas.translate(0,-sin(t*pi)*19);
    if(scene==31)canvas.translate(0,-beat.abs()*13);
    if(scene==9||scene==31){canvas.translate(48,52);canvas.rotate(t*2*pi);canvas.translate(-48,-52);}
    if(scene==15||scene==16)canvas.translate(beat*4,0);
    if(scene==17){canvas.translate(-3,4);canvas.scale(1.05,.94);}
    if(scene==24)canvas.translate(-beat.abs()*22,0);
    if(sleeping){canvas.translate(0,20);canvas.scale(1,.77);}

    if(scene==29&&t>.23&&t<.77)wool.color=const Color(0xff494a55);
    final blackWool=scene==29&&t>.23&&t<.77||scene==35&&t>.35&&t<.58;
    final shadow=Paint()..color=blackWool?const Color(0xff31323e):const Color(0xffcdba9f);
    final shine=Paint()..color=blackWool?const Color(0xff626370):const Color(0xfffff9eb);
    canvas.drawOval(Rect.fromLTWH(1,43+sin(phase/125)*2,19,15),shadow);
    canvas.drawOval(Rect.fromLTWH(3,43+sin(phase/125)*2,15,12),wool);
    for (var i=0;i<4;i++) {
      final x=22.0+i*13;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,60,8,22+(sleeping?0.0:sin(cycle+i*pi/2)*5*gait)),const Radius.circular(4)),dark);
    }
    for(final p in const [Offset(22,48),Offset(39,36),Offset(58,38),Offset(66,51),Offset(40,56),Offset(23,58)]) {
      canvas.drawCircle(p,19,shadow);
    }
    for(final p in const [Offset(22,48),Offset(39,36),Offset(58,38),Offset(66,51),Offset(40,56),Offset(23,58)]) {
      canvas.drawOval(Rect.fromLTRB(p.dx-18,p.dy-19,p.dx+18,p.dy+16),wool);
    }
    if(style!=AvatarStyle.amigurumi){oval(25,21,14,6,shine);oval(44,23,15,6,shine);oval(10,36,13,6,shine);}
    if(style==AvatarStyle.amigurumi){
      final stitch=Paint()..color=const Color(0xffb6a48a)..strokeWidth=1.3..style=PaintingStyle.stroke;
      for(var y=28.0;y<72;y+=5){for(var x=14.0;x<70;x+=6){if((Offset(x,y)-const Offset(42,49)).distance<24)canvas.drawArc(Rect.fromLTWH(x,y,5,4),0,pi,false,stitch);}}
    }
    if(scene==4&&t>.6||scene==25&&t<.45){final mud=Paint()..color=const Color(0xff886e57);for(var i=0;i<5;i++){oval(15+i*11.0,45+i%2*10.0,7,6,mud);}}
    final ease=min(1.0,min(t*8,(1-t)*8));
    final dip=(scene==10?9.0:scene==3||scene==5||scene==6?beat.abs()*10:0.0)*ease;
    canvas.save();canvas.translate(0,dip);
    canvas.drawOval(const Rect.fromLTWH(60,40,30,34),dark);
    canvas.drawOval(const Rect.fromLTWH(55,36,19,9),dark);
    canvas.drawOval(Rect.fromLTWH(64,40,17,sleeping?7:10),dark);
    final ear=Paint()..color=const Color(0xff806577);
    oval(57,38,13,4,ear);oval(66,42,11,4,ear);oval(59,29,19,14,wool);oval(83,61,5,4,Paint()..color=const Color(0xff231d27));
    if(sleeping) {
      canvas.drawLine(const Offset(75,53),const Offset(83,53),Paint()..color=Colors.white..strokeWidth=2);
    } else {
      canvas.drawCircle(const Offset(79,53),5,Paint()..color=Colors.white);
      canvas.drawCircle(const Offset(81,53),2,dark);
      canvas.drawCircle(const Offset(80,52),.8,Paint()..color=Colors.white);
    }
    if(scene==7||scene==16||scene==17||scene==27)oval(76,62,9,7,dark);
    canvas.restore();canvas.restore();
    if(scene==35&&t>=.35&&t<.98){final tick=t*200;if(tick<94||tick>=110&&tick<=145||tick>=165){for(var i=0;i<7;i++){final yy=78-((tick*3+i*11)%42);oval(8.0+i*12,yy,8,8,Paint()..color=tick<95?const Color(0xff72ccf1):const Color(0xfff0fbff));}}}
    if(scene==8||scene==25&&t>.45){for(var i=0;i<6;i++){canvas.drawCircle(Offset(12+i*13.0,76-((t*70+i*11)%45)),3,water);}}
    if(scene==7||scene==15||scene==27){for(var i=0;i<3;i++){canvas.drawCircle(Offset(18+i*9.0,18+sin(t*12+i)*6),3,gold);}}
    if(scene==18){final p=Paint()..color=const Color(0xff8eafd0)..strokeWidth=2;for(var i=0;i<3;i++){final x=65+i*8.0,y=28-((t*40+i*10)%24);canvas.drawLine(Offset(x,y),Offset(x+5,y),p);canvas.drawLine(Offset(x+5,y),Offset(x,y+5),p);canvas.drawLine(Offset(x,y+5),Offset(x+5,y+5),p);}}
    if(scene==19){final x=72+beat*12,y=20+cos(t*14)*8,wing=4+sin(t*60).abs()*5;final p=Paint()..color=const Color(0xffdf8fe5);oval(x-wing,y-5,wing,10,p);oval(x,y-5,wing,10,p);}
    if(scene==23)canvas.drawCircle(Offset(82+beat*7,81-beat.abs()*9),7,Paint()..color=const Color(0xffdc6c4c));
    if(scene==24){for(var i=0;i<4;i++){oval(2+i*6.0,56-i%2*8.0,18,31,green);}}
    if(scene==26||scene==14||scene==13&&t>.65){final p=Paint()..color=const Color(0xffeb829b);oval(42,22,9,9,p);oval(49,22,9,9,p);oval(46,27,8,8,p);}
    if(scene==30&&t>.36)oval(5,83,19,6,Paint()..color=const Color(0xffdbc057));
    if(scene==33){final p=Paint()..color=const Color(0xff484951);oval(2,65,28,17,p);oval(24,60,13,16,dark);for(var i=0;i<3;i++){oval(5+i*7.0,79,4,8,dark);}}
    if(scene==28){oval(70,11,18,18,Paint()..color=const Color(0xff8cc1ea));oval(75,10,14,14,Paint()..color=Colors.white);}
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant SheepPainter oldDelegate)=>oldDelegate.phase!=phase||oldDelegate.action!=action||oldDelegate.style!=style||oldDelegate.scene!=scene||oldDelegate.elapsed!=elapsed;
}
