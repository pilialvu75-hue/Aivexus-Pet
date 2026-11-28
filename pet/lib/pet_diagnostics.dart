import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PetDiagnostics extends StatelessWidget {
  const PetDiagnostics({super.key, required this.version, required this.events});
  final String version;
  final List<String> events;
  @override Widget build(BuildContext context) {
    final report=['AIVEXUS Pet', 'Version: $version','Platform: ${Platform.operatingSystem}',
      'Process RSS: ${(ProcessInfo.currentRss/1048576).toStringAsFixed(1)} MiB',
      'Logical processors: ${Platform.numberOfProcessors}',...events].join('\n');
    return Scaffold(appBar:AppBar(title:const Text('Diagnostics'),actions:[
      IconButton(tooltip:'Copy report',icon:const Icon(Icons.copy),onPressed:() async {
        await Clipboard.setData(ClipboardData(text:report));
        if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Report copied')));
      })
    ]),body:SingleChildScrollView(padding:const EdgeInsets.all(16),child:SelectableText(report)));
  }
}
