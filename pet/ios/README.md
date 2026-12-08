# AIVEXUS Pet per iPhone e iPad

Questa variante riusa il Pet Flutter di Android/Windows: movimento, salti,
interazioni touch, scene, avatar, effetti audio facoltativi ed esportazione PNG,
all'interno della finestra dell'app. L'overlay Android non è disponibile su
iOS: il Pet non resta sopra altre app e non riproduce animazioni o suoni in
background. Nessuna autorizzazione al microfono o alla fotocamera e nessun
servizio in background sono aggiunti. L'importazione dell'avatar richiede
una foto scelta dall'utente, elaborata sul dispositivo. L'aggiornamento
diretto APK/EXE è disattivato su iOS.

## Anteprima (Mac + Xcode)

Il workflow **Pet iOS simulator beta** genera il Runner da Flutter 3.35.7,
esegue i test condivisi e verifica che l'app si installi e si avvii su un
simulatore iPhone. Tra gli artefatti include una schermata di avvio e
uno ZIP dell'app per il simulatore. Lo ZIP **non** è un IPA, non si
installa su un iPhone fisico e non è una pubblicazione TestFlight/App Store.

Per preparare la stessa app localmente, dalla root del repository:

```bash
git clone https://github.com/pilialvu75-hue/AI-Orchestrator-Module-Library.git library
git -C library checkout c67b930440d7edc948246edd59a358b16732af79
python3 library/starter-kits/aivexus/generate.py --name aivexus_pet --display-name "AIVEXUS Pet" --out generated
(cd generated && flutter create --no-pub --platforms=ios --org com.aivexus --project-name aivexus_pet .)
cp pet/lib/*.dart generated/lib/
rm -f generated/test/widget_test.dart
cp pet/test/*.dart generated/test/
python3 pet/prepare.py
python3 pet/ios/prepare_runner.py generated/ios/Runner/Info.plist
(cd generated && flutter pub get && flutter run)
```

Per eseguire su un dispositivo fisico, occorre configurare la firma di sviluppo
del Runner in Xcode. TestFlight richiede inoltre un account Apple Developer
abilitato, un profilo di distribuzione e caricamento su App Store Connect.
Non è necessario indebolire le protezioni del dispositivo; il workflow non
crea certificati né pubblica automaticamente.

[Configurazione iOS di Flutter](https://docs.flutter.dev/platform-integration/ios/setup)
