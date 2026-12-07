import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_tugas_pert10/main.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  late InMemorySharedPreferencesAsync fakePrefs;

  setUp(() {
    fakePrefs = InMemorySharedPreferencesAsync.empty();
    SharedPreferencesAsyncPlatform.instance = fakePrefs;
  });

  testWidgets('1. Menampilkan data awal default saat penyimpanan kosong', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InventarisPage()));
    await tester.pumpAndSettle();

    expect(find.text('Inventaris Laboratorium'), findsOneWidget);
    expect(find.text('Mouse'), findsOneWidget);
    expect(find.text('BRG001 • Stok: 5'), findsOneWidget);
    expect(find.text('Keyboard'), findsOneWidget);
    expect(find.text('BRG002 • Stok: 3'), findsOneWidget);
  });

  testWidgets('2. Validasi form tambah barang dan penolakan kode duplikat', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InventarisPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    // Submit kosong -> validasi aktif
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Kode wajib diisi'), findsOneWidget);
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Stok harus angka bulat'), findsOneWidget);

    // Input stok negatif
    await tester.enterText(find.widgetWithText(TextFormField, 'Kode barang'), 'BRG003');
    await tester.enterText(find.widgetWithText(TextFormField, 'Nama barang'), 'Monitor');
    await tester.enterText(find.widgetWithText(TextFormField, 'Stok'), '-2');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Stok tidak boleh negatif'), findsOneWidget);

    // Input kode duplikat (case-insensitive)
    await tester.enterText(find.widgetWithText(TextFormField, 'Kode barang'), 'brg001');
    await tester.enterText(find.widgetWithText(TextFormField, 'Stok'), '4');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Kode barang sudah digunakan'), findsOneWidget);
    expect(find.text('Monitor'), findsNothing);
  });

  testWidgets('3. Tambah data valid dan verifikasi persistensi saat muat ulang', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InventarisPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Kode barang'), 'BRG003');
    await tester.enterText(find.widgetWithText(TextFormField, 'Nama barang'), 'Monitor LED');
    await tester.enterText(find.widgetWithText(TextFormField, 'Stok'), '4');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Monitor LED'), findsOneWidget);
    expect(find.text('BRG003 • Stok: 4'), findsOneWidget);

    // Simulasikan restart aplikasi dengan widget tree baru menggunakan store yang sama
    await tester.pumpWidget(Container());
    await tester.pumpWidget(const MaterialApp(home: InventarisPage()));
    await tester.pumpAndSettle();

    expect(find.text('Monitor LED'), findsOneWidget);
    expect(find.text('BRG003 • Stok: 4'), findsOneWidget);
  });

  testWidgets('4. Ubah data barang menjaga kode tetap readOnly dan tersimpan', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InventarisPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit).first);
    await tester.pumpAndSettle();

    expect(find.text('Ubah Barang'), findsOneWidget);
    final kodeField = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Kode barang'),
    );
    expect(kodeField.controller?.text, 'BRG001');
    // Mencoba mengetik pada field kode yang readOnly tidak mengubah teks
    await tester.enterText(find.widgetWithText(TextFormField, 'Kode barang'), 'BRG999');
    expect(kodeField.controller?.text, 'BRG001');

    await tester.enterText(find.widgetWithText(TextFormField, 'Nama barang'), 'Mouse Wireless');
    await tester.enterText(find.widgetWithText(TextFormField, 'Stok'), '12');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Mouse Wireless'), findsOneWidget);
    expect(find.text('BRG001 • Stok: 12'), findsOneWidget);
  });

  testWidgets('5. Hapus data dengan konfirmasi batal dan konfirmasi hapus', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: InventarisPage()));
    await tester.pumpAndSettle();

    // Uji tombol Batal
    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pumpAndSettle();
    expect(find.text('Hapus barang?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Mouse'), findsOneWidget);

    // Uji tombol Hapus
    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Mouse'), findsNothing);
    expect(find.text('Keyboard'), findsOneWidget);
  });

  testWidgets('6. Menangani JSON rusak dengan pesan error tanpa crash', (tester) async {
    fakePrefs = InMemorySharedPreferencesAsync.withData({
      'inventaris_v1': '{bukan-json-valid',
    });
    SharedPreferencesAsyncPlatform.instance = fakePrefs;

    await tester.pumpWidget(const MaterialApp(home: InventarisPage()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal memuat data:'), findsOneWidget);
    // Data awal tetap aman sebagai fallback
    expect(find.text('Mouse'), findsOneWidget);
  });

  test('7. Serialisasi model Barang toJson, fromJson, dan copyWith', () {
    const item = Barang(kode: 'BRG010', nama: 'Proyektor', stok: 2);
    final jsonMap = item.toJson();
    expect(jsonMap, {'kode': 'BRG010', 'nama': 'Proyektor', 'stok': 2});

    final decoded = Barang.fromJson(jsonDecode(jsonEncode(jsonMap)) as Map<String, dynamic>);
    expect(decoded.kode, 'BRG010');
    expect(decoded.nama, 'Proyektor');
    expect(decoded.stok, 2);

    final updated = decoded.copyWith(stok: 7);
    expect(updated.kode, 'BRG010');
    expect(updated.nama, 'Proyektor');
    expect(updated.stok, 7);
  });
}
