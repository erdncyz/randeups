// İki kişisel hesap birbirinden randevu alır; hiçbir işletme karışmaz.
//
//   firebase emulators:start --only auth,firestore
//   python3 scripts/seed_store.py
//   flutter run -t integration_test/person_flow_test.dart --dart-define=USE_EMULATOR=true -d <cihaz>
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:randeups/config/firebase_config.dart';
import 'package:randeups/main.dart' as app;
import 'package:randeups/ui/appointment_widgets.dart';
import 'package:randeups/ui/kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'full_flow_test.dart' show Robot;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('kişiler birbirinden randevu alır', (t) async {
    expect(FirebaseConfig.useEmulator, isTrue,
        reason: 'Bu test canlı veride çalıştırılmamalı.');
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setString('language', 'tr');
    await prefs.setBool('use_system_language', false);
    await prefs.setBool('theme_mode', false);
    await prefs.setBool('use_system_theme', false);
    await app.main();
    await t.settle(2000);
    await FirebaseAuth.instance.signOut();
    await t.settle(1500);
    await t.shot('k0_karsilama');
    if (find.text('Tekrar hoş geldin').evaluate().isEmpty) {
      await t.hit(find.textContaining('Giriş yap'));
    }

    // İlk boş saati seçip ister.
    Future<void> book(String topic) async {
      await t.button('Randevu al');
      await t.see(find.text('Saat seç'));
      await t.fill('Konu', topic);
      await t.pressText('30 dk');
      await t.hit(find.byWidgetPredicate((w) =>
          w is InkWell &&
          w.onTap != null &&
          w.child is SizedBox &&
          (w.child as SizedBox).height == 46));
      await t.hit(find.textContaining('için iste'));
      await t.see(find.text('Onay bekliyor'));
    }

    // Ada -> Mert: ana sayfadaki öneriden.
    await t.login('ada@example.com');
    await t.see(find.text('Yaklaşan randevun yok'));
    await t.reveal(find.text('Randevu alabileceklerin'));
    await t.shot('k1_oneriler');
    await t.tab('Keşfet');
    await t.see(find.text('Mert Aydın')); // sekme seçmeden kişiler görünür
    await t.shot('k2_kesfet');
    await t.pressText('Mert Aydın');
    await book('Kahve');
    await t.shot('k3_istendi');
    await t.back();
    await t.back();
    await t.logout();

    // Mert onaylar, sonra o da Ada'dan ister.
    await t.login('mert@example.com');
    await t.see(find.byType(RequestCard));
    await t.shot('k4_talep');
    await t.button('Onayla');
    await t.gone(find.byType(RequestCard));
    await t.settle(4500);
    await t.tab('Keşfet');
    await t.pressText('Kişiler');
    await t.pressText('Ada Yurt');
    await book('Koşu');
    await t.back();
    await t.back();
    await t.logout();

    await t.login('ada@example.com');
    await t.see(find.byType(RequestCard));
    await t.button('Onayla');
    await t.gone(find.byType(RequestCard));
    await t.settle(4500);
    await t.tab('Randevular');
    await t.see(find.text('Kahve'));
    await t.see(find.text('Koşu'));
    await t.shot('k5_randevular');
    await t.shot('DONE');
  }, timeout: const Timeout(Duration(minutes: 8)));
}
