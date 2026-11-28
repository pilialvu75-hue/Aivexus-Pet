import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:aivexus_original_updater/aivexus_original_updater.dart';
import 'package:aivexus_original_updater/ui/update_settings_page.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Original updater host; Android rejects mismatched signing certificates.
class PetUpdater {
  PetUpdater(this.client,this.manager);
  final http.Client client;
  final UpdateManager manager;
  static Future<PetUpdater?> initialize() async {
    if(!Platform.isWindows && !Platform.isAndroid) return null;
    final prefs=await SharedPreferences.getInstance();
    final info=await PackageInfo.fromPlatform();
    final client=http.Client();
    const comparator=VersionComparator();
    final checker=UpdateChecker(httpClient:client,preferences:prefs,
      comparator:comparator,
      manifestUrl:Platform.isAndroid
        ? 'https://raw.githubusercontent.com/pilialvu75-hue/Aivexus-Pet/ota-feed/update/android.json'
        : 'https://raw.githubusercontent.com/pilialvu75-hue/Aivexus-Pet/ota-feed/update/version.json',
      githubOwner:'pilialvu75-hue',githubRepo:'Aivexus-Pet',
      targetPlatform:Platform.isAndroid ? UpdateTargetPlatform.android : UpdateTargetPlatform.windows,
      requireApkSha256: true,
      windowsSetupAssetName:'AIVEXUS-Pet-Windows-Setup.exe',
      manifestOnly:true);
    final manager=Platform.isAndroid ? UpdateManager(updateChecker:checker, comparator:comparator, preferences:prefs, intentHandler:AndroidIntentHandler(),currentVersion:info.version,allowDebugSignatureMismatchBypass:false,requireApkSha256:true) : WindowsUpdateManager(updateChecker:checker,
      comparator:comparator,preferences:prefs,
      intentHandler:AndroidIntentHandler(),currentVersion:info.version);
    unawaited(manager.startBackgroundChecks(interval:const Duration(minutes:15)));
    return PetUpdater(client,manager);
  }
  Future<void> open(BuildContext context) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(
      builder:(_)=>UpdateSettingsPage(updateManager:manager)));
  }
  void dispose(){manager.stopBackgroundChecks();manager.dispose();client.close();}
}
