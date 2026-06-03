import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sistem_informasi_klinik/main.dart';

void main() {
  testWidgets('menampilkan dashboard sistem klinik', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Sistem Klinik'), findsOneWidget);
    expect(find.text('Dokter'), findsAtLeastNWidgets(1));
    expect(find.text('Pasien'), findsAtLeastNWidgets(1));
    expect(find.text('Pemeriksaan'), findsAtLeastNWidgets(1));
    expect(find.byType(Image), findsOneWidget);
  });
}
