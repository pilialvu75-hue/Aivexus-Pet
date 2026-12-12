import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/private_pet_gallery.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
void main(){
  testWidgets('Pet home lightning icon opens the private gallery', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PetApp());
    await tester.pump();
    await tester.tap(find.byTooltip('Lamù e Ataru'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(PrivatePetGallery), findsOneWidget);
    expect(find.text('Personaggi'), findsOneWidget);
    expect(find.text('Teatrini'), findsOneWidget);
  });
}
