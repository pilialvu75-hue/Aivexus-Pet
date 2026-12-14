import 'private_pet_gallery.dart';
import 'sheep_master_frames.dart';
import 'wolf_master.dart';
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
import 'sprite_preset_data.dart';
import 'sprite_preset_painter.dart';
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
  Future<void> playPreviewEffect({bool howl=false}) async {
    if(!sound)return;
    try {
      if(photo!=null){await SystemSound.play(SystemSoundType.click);return;}
      final player=previewAudio??=AudioPlayer();
      await player.stop();
      if(!mounted||!sound||!foreground)return;
      await player.play(AssetSource(howl?'audio/pet_howl.wav':'audio/pet_bleat.wav'),volume:1);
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
      final savedStyle=p.getString(colors==null?'pet.sheep.style.v2':'pet.avatar.style');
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
    if(a==null){if(await f.exists()) await f.delete();await File('${dir.path}\\sheep-style-v2.txt').writeAsString(style.index.toString(),flush:true);return;}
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
      await p.setString(avatar==null?'pet.sheep.style.v2':'pet.avatar.style',selected);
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
    if(selected!=null&&mounted){setState((){photo=selected;_luffyScene=null;_duoTick=-1;});await saveAvatar();}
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
  int _duoTick = -1;
  bool _mikuOnStage = false;
  bool get _hasDuo => photo?.kind==AvatarKind.lamu || photo?.kind==AvatarKind.ataru;
  bool get _isRanmaPair => photo?.kind==AvatarKind.ranma || photo?.kind==AvatarKind.akane;
  bool get _hasLiveStage => _mikuOnStage ? photo?.kind==AvatarKind.miku : _hasDuo || _isRanmaPair;
  int get _liveStageLength => _mikuOnStage ? mikuNoteTrack.length : _isRanmaPair ? ranmaAkaneTrack.length*3 : lamuAtaruDuoTrack.length;
  Future<void> _playDuo() => _playLiveStage(miku:false);
  Future<void> _playMiku() => _playLiveStage(miku:true);
  Future<void> _playLiveStage({required bool miku}) async {
    final ranma=_isRanmaPair;
    if(miku ? photo?.kind!=AvatarKind.miku : !(_hasDuo || ranma))return;
    setState((){_mikuOnStage=miku;_duoTick=0;motion.paused=false;toss=0;});
    if(Platform.isAndroid){
      await overlay('start',duoScene:!miku && !ranma,mikuScene:miku,ranmaScene:ranma);
    }else if(Platform.isWindows){
      try {
        await syncWindowsAvatar();
        final root=Platform.environment['LOCALAPPDATA'];
        if(root!=null){
          final dir=Directory('$root\\AIVEXUS Pet');
          final f=File('${dir.path}\\${miku ? 'miku-note-scene.txt' : ranma ? 'ranma-akane-scene.txt' : 'lamu-ataru-scene.txt'}');
          final tmp=File('${f.path}.tmp');
          await tmp.writeAsString('${DateTime.now().millisecondsSinceEpoch}',flush:true);
          await tmp.rename(f.path);
        }
      } on FileSystemException {
        record(DiagnosticComponent.storage,DiagnosticEvent.failed);
      }
    }
  }
  int? _luffyScene;
  int _luffyElapsed = 0;
  static const _luffyLabels = [
    ['Il braccio di gomma','Le bras élastique','Gum-Gum reach','El brazo elástico'],
    ['Il cappello al vento','Le chapeau au vent','Hat in the wind','El sombrero al viento'],
    ['Il bottino del pirata','Le butin du pirate','Pirate’s prize','El botín pirata'],
    ['Gear 5: volo ridendo','Gear 5 : vol en riant','Gear 5: laughing flight','Gear 5: vuelo entre risas'],
    ['Gear 5: tamburi della liberazione','Gear 5 : tambours de la libération','Gear 5: drums of liberation','Gear 5: tambores de la liberación'],
    ['Gear 5: Luffy come un foglio','Gear 5 : Luffy comme une feuille','Gear 5: paper-thin Luffy','Gear 5: Luffy de papel'],
    ['Gear 5: gambe a ruota','Gear 5 : jambes qui moulinent','Gear 5: spinning legs','Gear 5: piernas en rueda'],
    ['Gear 2: scatto a vapore','Gear 2 : accélération à vapeur','Gear 2: steam dash','Gear 2: carrera a vapor'],
    ['Gear 3: pugno verso il cielo','Gear 3 : coup de poing vers le ciel','Gear 3: punch to the sky','Gear 3: puñetazo al cielo'],
    ['Gear 4: i rimbalzi di Boundman','Gear 4 : les rebonds de Boundman','Gear 4: Boundman bounces','Gear 4: saltos de Boundman'],
  ];

  bool get _hasLuffyStage => photo?.kind == AvatarKind.luffy &&
    _luffyScene != null && luffyStages[_luffyScene!].isNotEmpty;

  int? get _luffyFrame {
    if (photo?.kind != AvatarKind.luffy || _luffyScene == null || _hasLuffyStage) return null;
    return luffySceneFrames[_luffyScene!][_luffyElapsed ~/ 120];
  }

  Future<void> _chooseLuffyScene() async {
    final scene = await showDialog<int>(context:context,builder:(ctx)=>SimpleDialog(
      title:Text(exportLabel(['Teatrini di Luffy','Scènes de Luffy','Luffy scenes','Escenas de Luffy'])),
      children:[for(var i=0;i<_luffyLabels.length;i++)
        SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,i),child:Text(exportLabel(_luffyLabels[i])))],
    ));
    if(scene==null||!mounted||photo?.kind!=AvatarKind.luffy)return;
    setState((){_luffyScene=scene;_luffyElapsed=0;motion.paused=false;toss=0;});
    if(Platform.isAndroid) {
      await overlay('start', luffyScene:scene);
    } else if(Platform.isWindows) {
      try {
        await syncWindowsAvatar();
        final root=Platform.environment['LOCALAPPDATA'];
        if(root!=null){
          final dir=Directory('$root\\AIVEXUS Pet');
          final f=File('${dir.path}\\luffy-scene.txt');
          final tmp=File('${f.path}.tmp');
          await tmp.writeAsString('${DateTime.now().millisecondsSinceEpoch} $scene',flush:true);
          await tmp.rename(f.path);
        }
      } on FileSystemException {
        record(DiagnosticComponent.storage,DiagnosticEvent.failed);
      }
    }
  }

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
        if(photo==null&&previewSheepScene!=null){previewSceneElapsed+=40;if(previewSheepScene==28&&previewSceneElapsed==5840&&sound)unawaited(playPreviewEffect(howl:true));if(previewSceneElapsed>=SheepPainter.sceneDuration(previewSheepScene!)){final next=previewSheepMarathon?nextSheepScene(previewSheepScene!):null;previewSheepScene=next;previewSceneElapsed=0;if(next!=null){lastPreviewSheepScene=next;}else{previewSheepMarathon=false;}}phase=now;return;}
        previewSheepScene=null;previewSheepMarathon=false;
        if (_duoTick>=0) {
          if(_hasLiveStage && ++_duoTick<_liveStageLength)return;
          _duoTick=-1;
        }
        if (_luffyScene != null) {
          if (photo?.kind != AvatarKind.luffy) { _luffyScene = null; }
          else {
            _luffyElapsed += 40;
            final beats = _hasLuffyStage ? luffyStages[_luffyScene!].length : luffySceneFrames[_luffyScene!].length;
            if (_luffyElapsed < beats * 120) return;
            _luffyScene = null;
          }
        }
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
  Future<void> overlay(String method, {int? luffyScene,bool duoScene=false,bool mikuScene=false,bool ranmaScene=false}) async {
    try {
      final ok = await const MethodChannel('aivexus/pet').invokeMethod<bool>(method, photo==null ? <String,Object>{'style':style.name} : <String,Object>{'skin':photo!.skin.toARGB32().toSigned(32),'hair':photo!.hair.toARGB32().toSigned(32),'outfit':photo!.outfit.toARGB32().toSigned(32),'style':style.name,'faceWidth':photo!.faceWidth,'eyeSpacing':photo!.eyeSpacing,'hairLength':photo!.hairLength,'kind':photo!.kind.index,if(luffyScene!=null)'luffyScene':luffyScene,if(duoScene)'duoScene':true,if(mikuScene)'mikuScene':true,if(ranmaScene)'ranmaScene':true,'portrait':Int32List.fromList(photo!.portrait)});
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
        if (_hasLuffyStage) {
          final stageWidth = min(192.0,c.maxWidth);
          return Align(alignment:Alignment.bottomCenter,child:GestureDetector(
            onTap:()=>setState(()=>_luffyScene=null),
            child:CustomPaint(size:Size(stageWidth,stageWidth/2),
              painter:LuffyStagePainter(_luffyScene!,_luffyElapsed ~/ 120)),
          ));
        }
        if(_hasLiveStage && _duoTick>=0){
          final stageWidth=min(192.0,c.maxWidth);
          return Align(alignment:Alignment.bottomCenter,child:GestureDetector(
            onTap:()=>setState(()=>_duoTick=-1),
            child:CustomPaint(size:Size(stageWidth,stageWidth/2),painter:_mikuOnStage?MikuNotePainter(_duoTick):_isRanmaPair?RanmaAkanePainter(_duoTick ~/ 3):LamuAtaruDuoPainter(_duoTick)),
          ));
        }
        final pair=photo==null&&const [13,14,33].contains(previewSheepScene);
        final px=track.sample(now).dx.clamp(0.0,width).toDouble();
        final py=max(0.0,track.sample(now).dy)+12;
        final partnerRight=px<=width/2;
        final chase=previewSheepScene==13&&previewSceneElapsed<3800;
        final gap=chase?96+10*sin(previewSceneElapsed/240):96-16*(previewSceneElapsed/6000).clamp(0.0,1.0);
        final pairX=width>=gap?px.clamp(partnerRight?0.0:gap,partnerRight?width-gap:width).toDouble():px;
        return Stack(clipBehavior: Clip.hardEdge, children: [
          if(pair)Positioned(left:width>=gap?(pairX+(partnerRight?gap:-gap)).clamp(0.0,width).toDouble():pairX,bottom:width>=gap?py:py+96,child:IgnorePointer(child:Transform.flip(flipX:chase?!partnerRight:partnerRight,child:CustomPaint(size:const Size(96,96),painter:PairPreviewPainter(black:previewSheepScene==33,chase:chase,elapsed:previewSceneElapsed))))),
          Positioned(left: pair?pairX:px, bottom: py,
            child: GestureDetector(onTap: () { if(sound&&photo==null) unawaited(playPreviewEffect()); setState((){previewSheepScene=null;previewSheepMarathon=false;_luffyScene=null;if(photo?.kind==AvatarKind.miku){motion.action=PetAction.stumble;motion.remaining=1.08;}else{motion.jump();}}); },
              onPanStart: (_) { previewSheepScene=null;previewSheepMarathon=false;_luffyScene=null;dragging=true; toss=0; drag.reset(Offset(motion.x,motion.y),now); },
              onPanUpdate: (d) => setState(() {motion.x = (motion.x+d.delta.dx).clamp(0.0,width).toDouble(); track.reset(Offset(motion.x,motion.y),now); drag.add(Offset(motion.x,motion.y),now);}),
              onPanEnd: (_) { toss=drag.tossForce(now).dx.clamp(-18.0,18.0).toDouble(); dragging=false; },
              onPanCancel: () { dragging=false; toss=0; },
              child: Transform.flip(flipX: pair?(chase?partnerRight:!partnerRight):motion.direction < 0,
                child: photo == null ? CustomPaint(size: const Size(96,96), painter: SheepPainter(phase, motion.action,style:style,scene:previewSheepScene,elapsed:previewSceneElapsed)) : CustomPaint(size:const Size(96,96),painter:AvatarPainter(photo!,style,phase,motion.action,spriteFrame:_luffyFrame)))),
          ),
        ]);
      })),
      Text(photo==null&&previewSheepScene!=null?exportLabel(sheepScenes[previewSheepScene]!):motion.action.name),
      DropdownButton<AvatarStyle>(value:style,items:AvatarStyle.values.map((s)=>DropdownMenuItem(value:s,child:Text(s.name))).toList(),onChanged:(s){if(s!=null){setState(()=>style=s);unawaited(saveAvatar());}}),
      Row(mainAxisAlignment: MainAxisAlignment.center,children:[
        IconButton(tooltip:exportLabel(['Esporta PNG','Exporter PNG','Export PNG','Exportar PNG']),onPressed:avatarReady&&!exporting?exportCharacter:null,icon:const Icon(Icons.download)),
        if(photo!=null&&!photo!.isSpritePreset) IconButton(tooltip:'Customize avatar',onPressed:editAvatar,icon:const Icon(Icons.tune)),
        IconButton(tooltip:exportLabel(['Personaggi','Personnages','Preset characters','Personajes']),onPressed:avatarReady?choosePreset:null,icon:const Icon(Icons.groups)),
        IconButton(tooltip:'Import photo',onPressed:avatarReady?importPhoto:null,icon:const Icon(Icons.add_photo_alternate)),
        IconButton(tooltip:'Restore sheep',onPressed:avatarReady?(){setState(()=>photo=null);unawaited(saveAvatar());}:null,icon:const Icon(Icons.pets)),
        IconButton(tooltip:effectsLabel(Localizations.localeOf(context).languageCode),onPressed:avatarReady?toggleEffects:null,icon:Icon(sound?Icons.volume_up:Icons.volume_off)),
      ]),
      if(_hasDuo) Wrap(alignment:WrapAlignment.center,children:[
        TextButton.icon(onPressed:_playDuo,icon:const Icon(Icons.bolt),
          label:Text(exportLabel(['Lamù e Ataru: la scossa','Lamù et Ataru : la décharge','Lamù and Ataru: the zap','Lamù y Ataru: la descarga']))),
        TextButton(
          onPressed:()=>Navigator.of(context).push<void>(MaterialPageRoute(builder:(_)=>const PrivatePetGallery())),
          child:Text(exportLabel(['Galleria Lamù e Ataru','Galerie Lamù et Ataru','Lamù and Ataru gallery','Galería de Lamù y Ataru']))),
      ]),
      if(_isRanmaPair) TextButton.icon(onPressed:_playDuo,icon:const Icon(Icons.water_drop),
        label:Text(exportLabel(['Ranma e Akane: il secchio al dojo','Ranma et Akane : le seau du dojo','Ranma and Akane: the dojo bucket','Ranma y Akane: el cubo del dojo']))),
      if(photo?.kind==AvatarKind.miku) TextButton.icon(onPressed:_playMiku,icon:const Icon(Icons.music_note),
        label:Text(exportLabel(['La nota che scappa','La note qui s’échappe','The runaway note','La nota fugitiva']))),
      if(photo?.kind==AvatarKind.luffy) TextButton.icon(
        onPressed:_chooseLuffyScene,icon:const Icon(Icons.theater_comedy),
        label:Text(exportLabel(['Teatrini di Luffy','Scènes de Luffy','Luffy scenes','Escenas de Luffy']))),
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
const _retroSheepFrames = <String>['000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111000000000000000000000000011d1cbc1911000000000000000000011cc1b8882dc2100000000000000000128777788888883111000000000009111b8777778888887c81900000000001c818887777778831c88711000000001b88888887777773155aa8111000000118888888877777325558c39110000001188888888887781511bca8f100000001c77788888888881519f481110000001887777778888888125134bafe91000018777777788888887111cebceee100001a8777778888888778adccceeee1000012677778888887777786dcccc9f100000118888888888777888781cccf12000000188888877777777888821fd11000000017778887778777788777111900000000013277777778888886821000000000000111a666a88887aa611100000000000000012aa1a6aa6a6a61110000000000000001111116aa31111991000000000000000919911211900199992000000000000000199120000000199190000000000000001111000000001111000000000000000000000000000000000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000011f1102d0000000000000000000011112bbb911100000000000000000001dbb288888bb81000000000000000111f8877778878889f110000000000011d138877777777a3bbb1200000000019bbdb8887777776155b88110000000918888888887777895558c211000000001a888888888887159984c8f10000000016777788888888155984c111000000098777777778888815254eb14f10000012877777778888888111cc8bc4c100001fa777777888888888baecccc141000011a777778788788888883cccc4110000019a78888888777778889fccc2100000001888887787777778887811110000000018888888777777788778111000000000017788877777777886a21000000000000111766aa787a666611100000000000000011a6176aaa97a111d0000000000000001111117a711111100000000000000000019911111001199100000000000000000199110000019910000000000000000001111100000911100000000000000000000000000000000000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000011d19000000000000000000000021911fbb8111100000000000000000021cbb28888abba1000000000000000901877777888888a1d11000000000001191a77777788778abb8100000000001fb8f877777777761188a319000000011888888777777a6255582111000000091888887777777a9595b4cb91000000011888887777787a11518c82310000001c8877777778887a155548c14110000018887777777788882151ccb8ee910000168877778888777777824cccc4d10000196877788878777777764cccc1110000012877888888777778881ccccc12000000188888877777777888a2df910000000018a88887777777787aa21110000000009176887777788887aa710000000000000111aaa6a777aaa691190000000000000001fa13a6aa61ad11100000000000000001111117a7111191100000000000000001911101190019991000000000000000019111000000011910000000000000000d1110000000011190000000000000000000000000000000000000000000000000000000000000000000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111000000000000000000000000011118ba111190000000000000000001188c87888288110000000000000001018877778888788121000000000001159887778888877778551000000000011151878888887777762911000000021bc51877888888777779955510000001c91998882888888388a8911551000001515998b11116ff11111881595100000152591818bbb9df1bbb216152510000091551b2cbbbbcc1bbbbb23925100000001118b1cbbcbcc1bb1bb39b1100000002188889dbbbb2c2bbbbb93888100000019888711bbb82221bbb31888891000001888882f19914dff129c18888910000019778887cee42414ea898878a110000011677888788aca3a88787777710000000911888877888888777777a210000000009178777778888777777aa9100000000001aa67777888777777aa61000000000000121677a78777777a61110000000000000019666aaaaaaaa6110000000000000000112d12a666d92119000000000000000001991121101199100000000000000000019911000019991000000000000000000011110000d1111000000000000000000011100000011100000000000000000000000000000000000000000000000000000000000000000000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000011000000000000000000000000011112bbf11110000000000000000001188ba8888aa881900000000000009111a888888888888811190000000000152287778888887788152100000000195551a777777777788a155599000001d5551d8887777777788881c552000001515188888ac7777818b888fb251000015155388a1233a7adc1988c55551000015555f8b9ccc4293cccc98355591000001191881cd14cccccc11c9a1111000000012a7f3c191bccccd31c33a8100000001687894c1118cccc3114397781000001987789c83d8cc4ccc3c489777210000198777ad4cccc41cccccc1a777210000116878783ccc8192cccc1a777611000001277888a8cccc3ccccc68876110000000118888888ac1118a88788a390000000001a87788778888777777779000000000012a6a77778888877776631000000000001113a77a88887aaa62110000000000000111a6aa7777aaa66110000000000000001119113aaa611111d0000000000000000119111111119911000000000000000001999100000199110000000000000000001111000009111d00000000000000000011100000001190000000000000000000000000000000000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000011100000000000000000000000011191bbbf119110000000000000000011bb1c87779d8411900000000000000017777777777787888100000000000111d777777777778788889000000001077877777777778146778a1100000001f77777777777781423773f111000000077777777777771e558794ed1000000a77777777777777142e3d48e310000008777777777777771555aa8b11f10000077777777777777771112aebbe4c100006a777777777777773d39fe8ee441000016777777777777777771f4eee4210000d87777777777777777789ccc4d1000009777a7777777777777772143311000000136776777777777777773111000000001177777a77777777766a99290000000091977a66777a6a6aa9691000000000001991161a66663966111900000000000111991111aaa6111199100000000000001111900011100019911000000000000000000000000000000000000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001110000000000000000000000001111288b313d1000000000000000000998b1a777798a211000000000000000918777777777888881000000000001331377777777775e888710000000021b877777777777ad41887a110000000911777777777778c51876d291000000013877777777777313e23d4b310000002687777777777773154934b111100000177777777777777a955f44bc34e100001777777777777777711834e8ee3100001667777777777777778894eeec310000011a7777777777777777324c43100000081a7677777777777777613431100000081627aa77777777777777111000000000911777777777a77776af1000000000001991a666777a66781119000000000000d191f6266aa6d629910000000000000009119011666111199190000000000000000000002990001111000000000000000000000000000000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111100110000000000000000000111118888d139180000000000000000011bb677777a88911d0000000000000002877777777788888c1000000000020016777777777a96888a20000000000c8767777777777d4d8877210000000018777777777778d55177f1110000000916777777777778221b8d4841000000093777777777777815512e811110000006777777777777781551f48d1331000017777777777777776118248beec100001677777777777777788814eee441000016677777777777777778144ee4d1000001277777777777777777a1f43f100000001a7a67777777777777631111200000001a7777777777788a9162111000000000017777aa777666a911112000000000000116aa66666661199110000000000001199111136991001111000000000000011991100111d008f110000000000000001112b0000000000000000000000000000000000000000000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000011120000000000000000000000001129b8b11111f0000000000000000001bbc8787b12321000000000000000181b877777777778c11000000000000111f7777777777777788310000000001d326777777777777778783000000001b77777777777776d527778810000000177777777777778145177778118000001777777777777725518777331100000001777777777778151ee763331b000000187777777777781555723bc1f000000267777777777777e951f34b113100000167777777777777762d7c4b3d431000016877777777777777777c4e44441000019a77777777777777777244444f1000001377aa67777777777779f4443190000001777777777777777777992210000000016a7776a7777a67776a3111d000000001199aa166aa66266a1110000000000019911111166611111199100000000000199112b0111118b111191900000000002111000000000008911110000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008911100dd000000000000000000801921db8bd191100000000000000000d13883877789bb111000000000000d111a87777777778888798d00000000918b17777777777788877712000000001b877777777777785e7778819000000113777777777777825188399100000000fa777777777777141b82fac100000009877777777777771542828b1c10000017777777777777781551acb1142200001877777777777777629cccebe4c1000016777777777777777aa82ceeeed100008167777777777777777763eee4310000096777a777777777777772c44c10000001a7777a777777777777769fd120000001136a777aa777767776661fdd00000000111266666666666661190000000000000291333126663ddf211100000000000000091111111110911991000000000000000011110000000011100000000000000000000000000000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000003300dd30000000000000000000000001dcd1dc1f00000000000000000000001188b28871d29000000000000000019198877777888a81f00000000000001a788777777e78877d19000000000d01377777777724277691100000000029f1677777777f451873ee90000000011887777777777552d73cc1211000000018877777777771542748b1c4c100000987777777777779559a4eb8e4e10000187777777777777311da4eeeee410000187777777777777777779e4ee4290000177777777777777777776dc43110000011a67777777777777777721911000000091a777777777777776698200000000000088777777777767a11912000000000000966a777aa77a66199911000000000000126a87aa6a666a11991100000000000000176a6366631100110000000000000000021911111200000000000000000000000199110000000000000000000000000001991000000000000000000000000000001100000000000000000000000000000000000000000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000122200000000000000000000000000b21229201100000000000000000001231d8777c2af1000000000000000009388877777a88819920000000000001917777777777788888310000000000191177777777773d888881d000000001b8777777777773542888691800000013877777777777c5e1779d291000000019777777777778de29893c8c10000000018777777777772555a34b11f10000000c77777777777762553ceb19421000009877777777777776191ce88eec100001f7777777777777778b14eeee3410000137777777777777777781eee441100001da777777777777777783dccc3100000d1667677777777777777711221000000099a77777aa77777777a6a1119000000009aa877767777aa7763a290000000000011f6a6666aa6666a2110000000000000011666326666a162991000000000000000199911966f111199100000000000000919911c1111000111000000000000000911119000000000000000000000000000911d000000000000000000000000000000000000000000000000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000011000110000000000000000000020001d2d1fbb200200000000000000011111c888a8778111100000000000002c8b7a777777777aae10000000000000178877777777777777812000000000001a777777777777777773d9000000000019777777777777799878889000000000677777777777735545877a1100000009877777777777a2e5527777a100000098777777777777f555388d2d6100000928777777777777d25517d3c31100000997777777777777e15dd64bc39d000000167a77777777777699a3e811f10000000177777777777777781ee8eecd00000001677777777777777814ee44cfd000000136777777777777779344ccdfd000000011677767777a7777393344910000000001f6666777aa7777a313f2100000000000199966666a666621299900000000000119911166f11111912000000000000001111109111091119110000000000000000d0000000000911200000000000000000000000000000000000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000011100000000000000000000000011a11c8bf11912000000000000000002187837778f4b21000000000000000111a7777777777777a79000000000012bb37777777777787787d100000000d287777777777777c5387aa1100000001177777777777778542a7c1119000000097777777777777de2c7ffcd10000000277777777777777155d6eb1d110000018777777777777781541eeb134d100001877777777777777c52ccebbe4c10000168777777777777776aac4eee4f10000096a77777777777777776e4e44f10000017777a677777777777773444f10000001a777777777677777777f9dd1200000011667777677777aa7a663122000000000911366636666666662290000000000000001111116661111111100000000000000021191111118111111000000000000000021110000000211100000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000211100190000000000000000000112f1f88831f210800000000000000001c88877777888c11d000000000000111377777777778887ad000000000000102d77777777761877771d00000000008877777777773543777791000000001177777777777855188629110000000011677777777776514cadebc1000000002a77777777777a255d84b21210000001877777777777771d9a14bb4ee100002d777777777777777a8814eeeee1000022877777777777777777a34ee4f1000021a777777777777777778344cf29000001a67777777777777777769332100000001a777a67777777777777a1110000000012a7777777777a777776390000000000913a77777777777777661000000000000011aaa6a6aaa67766110000000000000000196316666313f110000000000000000011111133f11111100000000000000000111110000011111000000000000000002191100000d11110000000000000000001110000000111000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000d11000019000000000000000000099293886111212000000000000000001ff28a77732881000000000000000001877777777777781000000000000000217777777777777a1112000000000002117777777777777a1d310000000002d877777777777777894552000000000188777777777777777654510000000009877777777777777777125100000000217777777777777777781543120000013767777777777777777151e11d0000018777777777777777777145271000001f8777777777777777777a11c721000011767777777777777777777888a100001166a777777777777777777778a100000219a77a7777777777777777771900000002a777777777a7a6a77777692000000009aa777777776a1187777761000000000116666a7776d944177776610000000008116aa666665555177662100000000000001119666615517a667110000000000000011111191111669110000000000000000119111112551118000000000000000000111980b15d1100000000000000000000000000001190000000000000000000000000000000000000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000b111000000000000000000000000000098bb21111200000000000000000091116788a13a91000000000000000001d78877777a777100000000000000002a77777777777761000000000000001f987777777777781d121d0000000001a887777777777777255412000000009a777777777777777782551d000000001a7777777777777777f55511000000089a777777777777777725551fd000000837777777777777777761541ad0000029f777777777777777777311b6d000001517a777777777777777772666d0000215d1187777777777777771fd1120000015554d677777777777777136110000001d1555187777777777779d361100000002125987777777777777a1911000000000111a7777777777777a611000000000000116677777777767a6611000000000000091666a66a7a66aaa100000000000000000129366666621110000000000000000000c8111111191900000000000000000000009111110000000000000000000000000fffd22ff330000000000000000000000000000000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111000000000000000000000008b2119bbb11110000000000000000001119a387777dcd10000000000000009388a77777777778d112000000000000188777777777777788a3100000000001c7777777777777777778900000000001c7777777777777777772100000000093677777777777777777731000000000f7777777777777777777778900000001a77777777777777777777771000000017777777777777777777777710000000177887777777777777777778100000017aa93777777777777777777810000001732e127777777777777777d111000001f952423f6777777777777a18491000011555551d177777777777738752100000115595555677777777777a915110000001119155136677777777769dd100000000966ad2a7777777777663111000000000166667777777767766312020000000001166666a7777a6666a1100000000000002131a6666666666111000000000000000d119d6666626a11280000000000000000b8201111100290800000000000000000000011111000000000000000000000000000222d233300000000000000000000000000000000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008211000000000000000000000000000091fc2201110000000000000000081f31677778987f900000000000000001c88877777777a290000000000000000d87777777777777910000000000000012777777777777791121100000000002a777777777777781455d1000000000037777777777777772551b100000000016777777777777777892411000000012a777777777777777778151290000091877777777777777777a1555d10000011887777777777777777615556900000127767777777777777777a19d91000001166a7777777777777777736799000009161a777777777777777777772f0000000117a6777777777777777777f10000000d1a7777777777777777777721000000031777777777777a877777a6100000000216a777777776f9187777a3200000000b116666777781555277778100000000000197aaa778814252777719000000000000d111666a69151a6662180000000000000d11926661411a6621000000000000000011911111d4d111d000000000000000001111000112111980000000000000000000000000211000000000000000000000000000000f000000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000911100000000000000000000000000019bb81011100000000000000000012c3777777a8882d00000000000000091bb87777777887861000000000000009b877777777491a886d00000000000008877777777815da899100000000000018777777777141ebdaa12000000000001a77777777715218c81f1200000000022777777777715513cbcee9900000021887777777777819264e8eef900000d187777777777777888344ee4990000011877777777777777787344cc12000002967777777777777777779fd100000000d7777777777777777777a3100000000098777777777777777777630000000021a7777777777777777776110000000011aa777a77777777777a66110000000011363a77a6a7777a677a6690000000000119967a66a7777666617100000000000022812916666666111111000000000000000091193f232911111000000000000000000111119110111100000000000000000000211000001110000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000911d0192000000000000000000001991a8b31aaf9000000000000000020128867788a874920000000000000011127777777777777c1d000000000001886777777777787777812000000000098877777777781577778810000000000c777777777771e528887a6d000000000f7777777777f4528886139000000001a777777777772515882fcf1000000018777777777777d5516c3b1131000009187777777777777212ac4b12cd100000136a77777777777777634eeecc1000001267777777777777771444444f100000021777777777777777794444421000000016688877777777777a14343100000000011aaaa67777667766211110000000000011df136666f133911110000000000000111101f3ff1101111110000000000000000000211100002119000000000000000000000000000000000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000900011920000000000000000000000014318aa81221000000000000000002118877777777781b8000000000000001bc7777777777777920000000000000987777777777777777a30000000000002777777777777777777810000000000987777777777767777777900000000006878778877772417777777100000000f1ee3c3eee37721457777771900000051e844f44e4d278425a777777300000152124444181413f555a77777a7100001523fc4cc8134918112777777661000001dcc2cccc44418a777777aa6112000000244c4dcc43d97a6a77a77611000000001193433331121296629111110000000000011111110000d11190d990000000000000000000000000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000d000000000000000000000000000000912900000000000000000000000d101777811002000000000000000000d1118878991c2210000000000000000009b887739a144c11000000000000001019888788fb114e31000000000000011b8778518828bbee412000000000000187777855b88ceeee412000000000009d7777772142accee4ddd00000000000188777781545cc23ccfd00000000000923777777715298772610000000000019877777777862a77776900000000000037777777777777777669100000000081a87777777777777776111100000000011777777777777777761990000000001117777777777777776f21100000000d187777777777777776dd110000000000188777777777777763d90000000000001b77777777777776631000000000000001a7777777777a66610000000000000010f777777777a6661000000000000000009777777aa766110000000000000000007877777777631100000000000000000011666776a6311100000000000000000001816a3611111000000000000000000000801a1199910000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000f900000000000000000000000000009111001c10000000000000000000000298d1921ce19000000000000000003f0da799e2c4e420000000000000000d3118876ec18ee410000000000000000dc888877ccb8ee3110000000000000001d87728838eeee41000000000000003012774417744eec90000000000000003cb77725222a49dd1200000000000000d88777f4549d7767822000000000000018877775551177799111000000000000187777771917777619110000000000000977777773777771999100000000000018777777777777aa911000000000000177777777777777761000000000000000a777777777777766a00000000000000137777777777777a6100000000000000116777777777777633000000000000000f77777777777aaa62000000000000009f87777777777a6610000000000000002887777777777a3110000000000000001187777777777a6100000000000000001087777777a78a1110000000000000000088776787aa6199100000000000000000187aaa8661729910000000000000000001111099200119100000000000000000001000000000000000000000000000000000000000000000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000021102d891100000000000000000000001e18388aa61000000000000000001021aa777877761d00000000000000001b88a7777877239910d0000000000000b7777779577dcc3fcfdd00000000000188777795528d3b1eecf10000000001dda77777555377488e4c91000000001d287777733e55163e8ec441000000001d877777772555da3ee44429000000000c77777777ff259911343399000000001a777777777de69789991290000000217777777777777777773a322000000018b777777777777777777a21110000001c87777777777777777776991000000027a77777777777777a7761111000000001a97777777777777aa611110000000000177777777777777aa1110000000000000677777777777776f1000000000000000977777777776766610000000000000009877a7777776666100000000000000009277777777696190000000000000000099167677666910000000000000000000090011311f991100000000000000000000000100101110000000000000000000000000000111d0000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000d000000f000000000000000000000000111111f3f000000000000000000110128bbbd9b8f2f1000000000000001c81167777a777aa911900000000000118787777777777762d1100000000001177777777777777777a3210000000009177777777777777777888812000000001a777777777777762e88878c10000028277777777777787145987773f000018877777777777778f4523777711000018877777777777782d555873a61100001f877a7777777777a5553e3e4ec100009a77a7777777777771553c8bbd1000001277777777777777721124eb9120000009677777777777777772ffe832e1f000116777777777777777732444eee2100001a77777777777777778f444eec100000966a777777a77777777933ee4110000091667666763a777767a12f44f1100000019966d67766aaa786a611f19000000001991116666663a7a26290110000000001919113361f111199f10000000000000911110111210199990000000000000001111100000000111110000000000000000100000000000119f00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000011121dd11000000000000000000019f18f31cbbb10000000000000000922291887777888b19000000000000014145c78777777778bd111100000000144522f887777777777779110000000015221a9a87777777777777810000000195551777778877777777777800000000115597761111877777777788191000000912afffbca81777773777891f12000987968f1bbbbbbaaa731187795510000a777711bbbb3bb1d239ab1a79d54f0017777791bbbfbb8fccdabba138e11510177777a19bbbbbaf3cbb8cb1681414901a677773d1bbbccfc2bb3cbb115559f01127777f3c113c2f2d8bbcbb1a11510002d7777688ccccd24dbbbbb317391200f1177777778ccc91cc111c97777900000997777777778d3aeccc61a77778000000166a77777782288ca88f777778f00000111677777778777777777777763200000211777677777777777777a6312000000021666677777777777777f912f0000000019916a77776777777766102000000000199119a676677a66711100000000000f99911c1169166662111000000000000011138889b1119111000000000000000000003338b199910000000000000000000000000ff019910000000000000000000000000000011d0000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000100001110000000000000000000000d11b1919111001200000000000000001bbb8bd7778819110000000000000112c8887777777881f51f10000000001f317777777777789455451000000000087777777777777779d1149f0000000f187777777777378778e14151000000918877777777773111138155520000019c7877787777779abab16a111000002245fa8781187aa3abbbbb1a3909000091229a7a1a81ad2dbb8ccbb18778f001451a7761cbbb18fccbb3bb3177783204225177ffbb3bbaf3c8bbbc977778d2015255971bbbfbbcfc2dbbb1a7777731f19552af1bbbbbb2f2d4c116f777a612001116891bbbbbbccd2cccc87777f90000099777919b1113c91eca87777761000009877793d1ccccc3a8777777776100000a7777a7f388ccdd227777777711000017777777767777788777777761100000017a677777777777777777a620000000011127777777777777776766620000000011d777777777777776669110000000000211766a77766a77691199100000000000099616766669a69b199991000000000000112169911cc118b1111d0000000000000000219911888ff00000000000000000000001991333300000000000000000000000011110000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000010f0011000000000000000000000092219f11f120000000000000000001444149c8887311b11000000000000001522225f787777c8bb1000000000000095551a9a8777777788b10000000000001555177a8777777778b900000000000091259777a8877777777d1110000000a9896afff61117777777777911000001a77788f1fbca117777777777100000177777711bbbbb817777777777810000117777991bbb3bbbaa77737778810000116677a39bbbfbb8d2a331788881910001277773dbbbbbb8f2d9a118794f1120fd77777f311bbbcf3ccabbaa77955100017777768cc1322fccbb8bb138e541f009677777788cccd2d88b3cb1681115100166777777ccc9d2ddbbcbbb614144100011a7777778c31cc1bbbbb1aa55590000217777777822aecc11c931731111f00022667677778787a8c61a77779020000001966667777777788f77777790000000119916a7777777777777777780000000f991119777777777777777783000000011911ca6777677777777a6663200000000138811696677777776f93120000000000033889b11666267611022f00000000000003fb199916111101000000000000000000ff1999120010000000000000000000000011991000000000000000000000000000001d00000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000d1120000000000000000000000021111dbbf1111000000000000000000098bac88883c8a1020000000000009111b887777777888b121000000000001951888777777778882511000000001555598887777777888825555100000159119888888887777777811155100001515518878888887777778155151000015525187773a888863777815559100000195137434cc4444ccc3d76191100000091938834ccccccccccccc8c38c2920000001a8873c3ef2cccccf224188881000001c888868dfcccccccccfc1b888610000138888718ccccc24ccccca888831000012a77886fcccc112cccc1877a61100002196777788accc4cc4c88777211000000911a77777888199888777779100000000016aa77788888877777666120000000001167777788888777776311000000000000113a6aaa777a66a711d000000000000002193996a66311911000000000000000001111119911119910000000000000000019991000001191200000000000000000119110000011119000000000000000000111d0000001110000000000000000000000000000000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001911d000000000000000000000021111c88a1111000000000000000000118b8a88873f83100000000000000151988788887778888191100000000001952777777778888889911000000001555198777777788888211555100000155159887777777888887a1115510000151518888877777888877761559100001555588883c3a777338777355551000019551878ccc433334c3c8771551000000111188dccccc44cccccfa8111200000012a7823cd2ccccccdd4c2a8811000000188881c12f1cccc1991c9a88a1000001c88881cccccccc4ccccc26888110000137778a94ccccc14ccccc9888811000011a7787a44ccc112cccc9888831100000116888888cccccccc888887f1100000001188887788399988888887190000000001778777788bb87777787a100000000001177677778888777776711000000000001116aaaa888776aaa1110000000000000111a6a7a7776a6af110000000000000000111119776211111000000000000000001991191111119110000000000000000019991000001111100000000000000000d1111000001111900000000000000000011100000001190000000000000000000000000000000000000000000000000000000000000000000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111100000000000000000000000011113bb9111100000000000000000001cba8888832c310000000000000001118888888888887f111000000000021151888887777777762511000000001555218888877777777621559100000155521888888777777a77f195519000015115388881f87783298882529510000159158881fc4fddd4cc93af55151000019551ca9411ccccccd1c3239521000000111181e14ccccccd181a98111000000012c881e3ee1c999c4eae9f8a21000000188881eeeec92131eeee2c88819000013788832eeec9e3e1ceee9888791000012888888fccc2de3fcccd8888a110000116a788888aca131ca888887a3190000019678887778739f8778888721100000001178777777788887777777110000000001966a7777888888887a66120000000009163a777778888777a661100000000000911f6aaa78877aaaa11100000000000000113a62766666272110000000000000000119111a6a211111100000000000000001199109190119910000000000000000021991000001191100000000000000000d1991000001111100000000000000000021120000001110000000000000000000000000000000000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111110000000000000000000000011113888811110000000000000002012886a77777768899010000000000211c877777777777777611000000000011188777777777777777f1100000000144337777777777777772544100000d5e551a777777777777777a95155d0091425187777a3877877fa888814151009155e188766119a77a2191a881355100d155517829fc33dddf4ccc1da225110000199881f83dc44444ccc1c1686f1000001a888144444444444444449878100001f778324444444444444444187711009987773f441111444441111418777190998777714444444fd4444444f77771d09977777d1c44441111444431a88771d091277777a934c11111143398787a920000217777777ac11ee11277777873200000d1a87777777a111177777777760000009166a7777777888877777a66311000000d1397a777677777aa77662211000000009221a66666aaaa6666a2111000000000000113a616666622661190000000000000021999111111119911f00000000000000019991f8888219912000000000000000011991fa88c91991200000000000000000111d333333911200000000000000000000000000000000000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000ff000000000000a0000000000000001f3f2f119000000a00000000000d11119b88a91d110000000a00000000019bbda777762a32112000a0000000d0128777777777788888c10a000000011116777777777773887773f00000001c887777777777762e98777110000001187777777777777145377a611000000117777777777778f4528734ec1000000117777777777778d555ce3ebd100000091a77777777777825553c8b9121f0000027777777777777a15524eb32e2100002877777777777777211ffe8beee10001887777777777777777722444111100018877a777777777777773f44ee1110001f877a77777777777777893344f1200009a777777777777777777712ff190000012677777777777777767a61111000000096777777777aa777786629000000000016a7777777636aaa7a2f1000000000000166a7666776663a11910000000000000916666d6666af11999910000000000000019911133611011111f000000000000001999111112000011900000000000000019111000000000000000000000000000911110000000000000000000000000000111000000000000000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000911100000000000000000000000000019bb81011100000000000000000012c3777777a8882d00000000000000091bb87777777887861000000000000009b877777777491a886d00000000000008877777777815da899100000000000018777777777141ebdaa12000000000001a77777777715218c81f1200000000022777777777715513cbcee9900000021887777777777819264e8eef900000d187777777777777888344ee49900000118777777777777777873441112000002967777777777777777779fd100000000d7777777777777777777a3100000000098777777777777777777630000000021a7777777777777777776110000000011aa777a77777777777a66110000000011363a77a6a7777a677a6690000000000119967a66a7777666617100000000000022812916666666111111060606060000000091193f232911111060606060000000000111119110111106060606060000000000211000001110006060606000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000911100000000000000000000000000019bb81011100000000000000000012c3777777a8882d00000000000000091bb87777777887861000000000000009b877777777491a886d00000000000008877777777815da899100000000000018777777777141ebdaa12000000000001a77777777715218c81f1200000000022777777777715513cbcee9900000021887777777777819264e8eef900000d187777777777777888344ee49900000118777777777777777873441112000002967777777777777777779fde10000000d7777777777777777777a3101000000098777777777777777777630000000021a7777777777777777776110000000011aa777a77777777777a66110000000011363a77a6a7777a677a6690000000000119967a66a7777666617100000000000022812916666666111111060606060000000091193f232911111060606060000000000111119110111106060606060000000000211000001110006060606000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111110000000000000000000000011113888811110000000000000002012886a77777768899010000000000211c8777777777777776110000000000111bb888888888888888f1100000000144338888888888888882544100000d5e551c888888888888888c95155d00914251b8888c3b88b88fcbbbb14151009155e1bb8cc119c88c2191cbb1355100d155518b29fc33dddf4ccc1dc2251100001998b1fb3dc44444ccc1c1cb6f1000001a88b14b111b4444b111939b78100001f778324b112b4444b3113c1b7711009987773f4bbbbc4444cbbbc41b77719099877781444cc43fd444444ff87771d09977778d1c444429d1444431cb8771d091277788c934c4444444339b8b7a920000217788888cc399992288888b73200000d1a88888888ccccc88888888760000009166c8888888bbbb88888ccc311000000d1397a777677777aa77662211000000009221a66666aaaa6666a2111000000000000113a616666622661190000000000000021999111111119911f00000000000000019991f8888219912000000000000000011991fa88c91991200000000000000000111d333333911200000000000000000000000000000000000000000','00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111110000000000000000000000011113888811110000000000000002012886a77777768899010000000000211c8777777777777776110000000000111bb888888888888888f1100000000144338888888888888882544100000d5e551c888888888888888c95155d00014251b8888c3b88b88fcbbbb14151000155e1bb8cc119c88c2191cbb13551000155518b29fc33dddf4ccc1dc2251100001998b1fb3dc44444ccc1c1cb6f1000001a88b14b111b4444b111939b78100001f778324b112b4444b3113c1b7711000987773f4bbbbc4444cbbbc41b77719009877781444cc43fd444444ff87771d00977778d1c444429d1444431cb8771d001277788c934c4444444339b8b7a920000217788888cc399992288888b732000000d1a88888888ccccc88888888760000009166c8888888bbbb88888ccc311000000d1397a777677777aa77662211000000009221a66666aaaa6666a2111000000000000113a616666622661190000000000000021999111111119911f00000000000000019991f8888219912000000000000000011991fa88c91991200000000000000000111d333333911200000000000000000000000000000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111110000000000000000000000011113888811110000000000000002012886a77777768899010000000000211c8777777777777776110000000000111bb888888888888888f1100000000144338888888888888882544100000d5e551c888888888888888c95155d00914251b8888c3b88b88fcbbbb14151009155e1bb8cc119c88c2191cbb1355100d155518b29fc33dddf4ccc1dc2251100001998b1fb3dc44444ccc1c1cb6f1000001a88b14b111b4444b111939b78100001f778324b112b4444b3113c1b7711009987773f4bbbbc4444cbbbc41b77719099877781444cc43fd444444ff87771d09977778d1c444429d1444431cb8771d091277788c934c4444444339b8b7a920000217788888cc399992288888b7320000d1a88888888ccccc88888888760000009166c8888888bbbb88888ccc311000000d1397a777677777aa77662211000000009221a66666aaaa6666a2111000000000000113a616666622661190000000000000021999111111119911f00000000000000019991f8888219912000000000000000011991fa88c91991200000000000000000111d333333911200000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111900000000000000000000000011913b891111000000000000000000113c1c888b1ac10000000000000000001ba78788878888119000000000000191b7777777777888bb6100000000001dd18777777777791288791000000001988a8877777777655588a91100000011b88888877777771555bf21110000002138888877777781551c4c8d100000001c888777777777815151eb111100000138877777777778815551ebc1811000018877777777778888111c4bb8cc10000177777777777788888863cccc4410000196a7777777888888888244ccc91000021177778778887777777af4443110000001888777888877777777993311000000012aa8877777777777aa91110000000000133777777887777aa711000000000000111aa667888a66661190000000000000011fa32a6aaa3aa111000000000000000011111122111119110000000000000000199910111001919100000000000000001999100000011111000000000000000021111000000011110000000000000000000000000000000000000000000000000000000000000000000000000','000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000019f12000000000000000000000021911cbbb111120000000000000000021c88c8888acba1000000000000002111b87777888788769210000000000013c188777777778868bb210000000001b8888887777777815f88b110000000118888888877777615558df1100000009187788888887889555c8cac100000001277777888888881591b4c1110000001c877777778888881522f4b93f1000001887777777788888f191c488ecf100001a777777778887778bb1e4444191000011a7777777777777888adc444c110000011777788887777788879dccc910000000178888888777777777a61111000000001aaa8887777777777aaa12000000000001368887787777787a719000000000000011a6aaa777a666211100000000000000912316aaa66966111000000000000000011111166911111100000000000000000199910000019991000000000000000009199100000199110000000000000000001111000009191000000000000000000000000000000000000000000000000000000000000000000000000000','0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000011100000000000000000000000001191a8c1011000000000000000000091cc1b888f1311000000000000000001287777788888a6122000000000002111888777777888aadc11000000000013b1888877777778a888810000000001b8888888777778d155c88310000000018888888887777a1555c391110000001188888888887881552bbcca120000013887777777788881515c4b2192000001a7777777777888815559eb1121200001677777777777888811184eeecc10000197777777777778888834444eec100000118887778887778888a2cc4422100000018887787787777888831cc4d1000000017a8877778877778888a1dd1900000009da687778887777777a3111200000000011266aa888867a667d100000000000000916a3a6aa66666111200000000000000011119aaa611111100000000000000001199129112119912000000000000000019991000001199100000000000000000011110000091911000000000000000000000000000000000000000000000000000000000000000000000000000'];
const _retroSheepColors = <Color>[Color(0x00000000),Color(0xff271c2f),Color(0xff564564),Color(0xff927196),Color(0xffc18bc2),Color(0xff20b9be),Color(0xffdec78b),Color(0xfffff2b3),Color(0xfffffbdb),Color(0xff39363c),Color(0xffefdfae),Color(0xffffffff),Color(0xffbcaac2),Color(0xff654976),Color(0xffe7a1b6),Color(0xff7c698f)];
void _drawSkyMaster(Canvas canvas,bool moon,Rect bounds){
  final pixels=moon?skyMoonPixels:skyUfoPixels;
  final colors=moon?skyMoonColors:skyUfoColors;
  final cols=moon?42:40;
  final rows=moon?42:25;
  final ink=Paint()..isAntiAlias=false;
  for(var y=0;y<rows;y++){var x=0;while(x<cols){final c=pixels.codeUnitAt(y*cols+x);var end=x+1;while(end<cols&&pixels.codeUnitAt(y*cols+end)==c){end++;}
    if(c!=48){ink.color=colors[c<=57?c-48:c-87];canvas.drawRect(Rect.fromLTRB(bounds.left+x*bounds.width/cols,bounds.top+y*bounds.height/rows,bounds.left+end*bounds.width/cols,bounds.top+(y+1)*bounds.height/rows),ink);}x=end;}}
}
void _drawRetroSheep(Canvas canvas,int id,{bool black=false}){
  final master=masterIds.indexOf(id);
  final n=master>=0?64:32;
  final data=master>=0?masterFrames[master]:_retroSheepFrames[id];
  final colors=black?blackSheepColors:id==52||id==53?flameColors:id==54?sootColors:master>=0?masterColors:_retroSheepColors;
  final step=96.0/n;
  final ink=Paint()..isAntiAlias=false;
  for(var y=0;y<n;y++){var x=0;while(x<n){final c=data.codeUnitAt(y*n+x);var end=x+1;while(end<n&&data.codeUnitAt(y*n+end)==c){end++;}
    if(c!=48){ink.color=colors[c<=57?c-48:c-87];canvas.drawRect(Rect.fromLTRB(x*step,y*step-6,end*step,(y+1)*step-6),ink);}x=end;}}
}
class PairPreviewPainter extends CustomPainter {
  PairPreviewPainter({required this.black,required this.chase,required this.elapsed});
  final bool black,chase;
  final double elapsed;
  @override
  void paint(Canvas canvas,Size size){
    canvas.save();canvas.scale(size.width/96,size.height/96);
    if(black){_drawRetroSheep(canvas,30,black:true);}
    else{drawWolfMaster(canvas,chase?(elapsed/160).floor()%4:7);}
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant PairPreviewPainter old)=>old.black!=black||old.chase!=chase||old.elapsed!=elapsed;
}
class SheepPainter extends CustomPainter {
  SheepPainter(this.phase,this.action,{this.style=AvatarStyle.chibi,this.scene,this.elapsed=0});
  final int? scene;
  final double elapsed;
  static double sceneDuration(int id)=>id==35?9600:id==34||id==28?9600:id>=13?6000:id==0?4000:id==3||id==8?3600:2800;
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
    if(style==AvatarStyle.chibi&&scene==35){
      final tick=(elapsed/40).floor().clamp(0,239).toInt();
      if(tick<128){
        canvas.drawOval(const Rect.fromLTWH(8,76,80,18),Paint()..color=const Color(0xffc7dce5));
        canvas.drawOval(const Rect.fromLTWH(10,74,76,9),Paint()..color=const Color(0xff64b9dd));
      }
      final q=(tick/90).clamp(0.0,1.0).toDouble();
      final dy=tick<90?-96.0+96*q*q:tick<128?sin((tick-90)*pi/38)*8:tick>=178&&tick<207?-sin((tick-178)*pi/29)*25:0.0;
      canvas.save();canvas.translate(0,dy);_drawRetroSheep(canvas,reentryFrames[tick]);
      final effects=reentryEffects[tick];
      const colors=[Color(0xff41aee8),Color(0xff7ddcff),Color(0xffffffff),Color(0xfff0531d),Color(0xffffd147),Color(0xffcdd8e2),Color(0xffeff6fa)];
      final ink=Paint()..isAntiAlias=false;
      for(var i=0;i<effects.length;i+=10){
        int read(int j)=>int.parse(effects.substring(j,j+2),radix:16);
        ink.color=colors[read(i+8)];
        canvas.drawRect(Rect.fromLTWH(read(i).toDouble(),read(i+2).toDouble(),read(i+4).toDouble(),read(i+6).toDouble()),ink);
      }
      canvas.restore();canvas.restore();return;
    }
    if(scene==28){
      final tick=(elapsed/40).floor().clamp(0,239).toInt();
      _drawSkyMaster(canvas,true,const Rect.fromLTWH(66,2,28,28));
      canvas.save();canvas.translate(3,14);canvas.scale(.85,.85);
      final id=moonRevealFrames[tick];
      if(id<0){_drawRetroSheep(canvas,-id-1);}
      else{if(tick>=101&&tick<=198)drawWolfMaster(canvas,11,fleece:true);drawWolfMaster(canvas,id);}
      canvas.restore();canvas.restore();return;
    }
    if(style==AvatarStyle.chibi&&scene==34){
      {
        final t=(elapsed/40).floor().clamp(0,239).toInt();
        double lerp(double a,double b,double q)=>a+(b-a)*q.clamp(0.0,1.0).toDouble();
        final ux=t<40?lerp(-50,23,t/40):t<135?23.0:t<165?lerp(23,96,(t-135)/30):t<200?lerp(96,23,(t-180)/20):t<220?23.0:lerp(23,-50,(t-220)/20);
        final sy=t>=90&&t<125?lerp(45,5,(t-90)/34):t>=125&&t<200?5.0:t>=200&&t<=216?lerp(5,45,(t-200)/16):45.0;
        if(t>=90&&t<125||t>=200&&t<=216){
          final beam=Path()..moveTo(43,27)..lineTo(53,27)..lineTo(72,sy+24)..lineTo(24,sy+24)..close();
          canvas.drawPath(beam,Paint()..color=const Color(0x44fff19a));
        }
        if(t<125||t>=200){canvas.save();canvas.translate(24,sy);canvas.scale(.5,.5);_drawRetroSheep(canvas,t>=90&&t<125||t>=200&&t<=216?3:4);canvas.restore();}
        if(t<165||t>=180)_drawSkyMaster(canvas,false,Rect.fromLTWH(ux,0,50,31.25));
      }
      canvas.restore();return;
    }
    final special=scene==null?-1:specialSceneIds.indexOf(scene!);
    if(scene==33||scene==13||scene==14){
      final chase=scene==13&&elapsed<3800;
      _drawRetroSheep(canvas,chase?5+(elapsed/120).floor()%4:scene==33?4:30);
      if(scene!=33&&!chase){final heart=Paint()..color=const Color(0xffeb829b);canvas.drawCircle(const Offset(69,24),4,heart);canvas.drawCircle(const Offset(76,24),4,heart);}
      canvas.restore();return;
    }
    if(style==AvatarStyle.chibi&&(scene==null||special>=0||const [0,1,3,6,7,8,9,10,11,12,17,18,25,26,27,31,32].contains(scene))){
      final remaining=scene==null?0:((sceneDuration(scene!)-elapsed)/40).ceil().clamp(0,150).toInt();
      final id=scene==8||scene==25?(remaining>90?4:remaining>60?49:remaining>42?50:remaining>28?51:remaining>8?36+remaining~/2%3:31):scene==3?(elapsed<1200?46:elapsed<2600?47:48):scene==6?(elapsed<840?43:elapsed<2120?44:45):scene==17?(remaining>40?32:remaining>15?31:4):scene==26||scene==27?(remaining%32<4?29:remaining%32<9?4:scene==27?31:30):scene==10?25:scene==7||action==PetAction.stumble?3:scene==11?5+(elapsed/120).floor()%4:scene==9||scene==31?(remaining<12?42:14+((elapsed/160).floor()%6)%5):scene==0||scene==18?(remaining<7||remaining>(scene==0?92:142)?19:remaining<15||remaining>(scene==0?78:128)?20:21):action==PetAction.sleep?21:scene==1||scene==12||scene==32?9+(elapsed/200).floor()%5:action==PetAction.jump?9+(phase/120).floor()%5:special>=0?specialSceneFrames[special*151+remaining]:((phase/200).floor()%6<3?(phase/200).floor()%6:39+(phase/200).floor()%6-3);
      final prop=Paint();
      canvas.save();if(id>=43&&id<=48)canvas.translate(-7,0);
      _drawRetroSheep(canvas,id,black:scene==29&&remaining>=35&&remaining<=115);canvas.restore();
      if(scene==2){prop.color=const Color(0xffa57449);canvas.drawRect(const Rect.fromLTWH(80,60,4,26),prop);canvas.drawRect(const Rect.fromLTWH(92,60,4,26),prop);canvas.drawRect(const Rect.fromLTWH(78,66,18,4),prop);}
      if(scene==4||scene==5){prop.color=const Color(0xff4faad7);canvas.drawOval(const Rect.fromLTWH(65,81,29,6),prop);}
      if(scene==15){prop.color=const Color(0xffecb147);for(var i=0;i<3;i++){canvas.drawCircle(Offset(13+i*7.0,29+sin(elapsed/130+i)*5),2,prop);}}
      if(scene==16&&remaining>=45&&remaining<=75){prop.color=const Color(0xffb9ddf5);for(var i=0;i<4;i++){canvas.drawCircle(Offset(88+i%2*4.0,48+i*5.0),2,prop);}}
      if(scene==19){prop.color=const Color(0xffdf8fe5);final bx=72+sin(elapsed/300)*13,by=19+cos(elapsed/280)*9;canvas.drawOval(Rect.fromLTWH(bx-8,by-5,8,10),prop);canvas.drawOval(Rect.fromLTWH(bx,by-5,8,10),prop);}
      if(scene==23){prop.color=const Color(0xffdc6c4c);canvas.drawCircle(Offset(77+sin(elapsed/260)*9,81-sin(elapsed/260).abs()*9),7,prop);}
      if(scene==24){prop.color=const Color(0xff669c4e);for(var i=0;i<4;i++){canvas.drawOval(Rect.fromLTWH(2+i*6.0,56-i%2*8.0,17,31),prop);}}
      if(scene==30&&remaining<95){prop.color=const Color(0xffdbc057);canvas.drawOval(const Rect.fromLTWH(5,83,19,6),prop);}
      if(scene==6){prop.color=const Color(0xff4c9245);canvas.drawRect(const Rect.fromLTWH(85,74,3,13),prop);prop.color=const Color(0xfff8f2db);for(var i=0;i<5;i++){canvas.drawCircle(Offset(86+cos(i*1.256637)*5,71+sin(i*1.256637)*5),4,prop);}prop.color=const Color(0xfff4c23d);canvas.drawCircle(const Offset(86,71),3,prop);}
      if(scene==3){prop.color=const Color(0xff4c9245);final blades=id==46?5:id==47?3:2;for(var i=0;i<blades;i++){canvas.drawRect(Rect.fromLTWH(73+i*4.0,84-i%2*4.0,2,5),prop);}}
      canvas.restore();return;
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
    if(scene==13||scene==14){final wx=scene==13?5+beat*6:6.0;canvas.save();canvas.translate(wx,43);canvas.scale(.48,.48);drawWolfMaster(canvas,scene==13?(elapsed/160).floor()%4:7);canvas.restore();}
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
