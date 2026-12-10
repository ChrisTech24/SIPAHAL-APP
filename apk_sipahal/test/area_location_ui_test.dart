import 'package:apk_sipahal/core/utils.dart';
import 'package:apk_sipahal/models/models.dart';
import 'package:apk_sipahal/pages/report_detail.dart';
import 'package:apk_sipahal/services/notification_service.dart';
import 'package:apk_sipahal/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'detectWargaNotifications and detectPetugasNotifications build alerts',
    () {
      final now = DateTime(2026, 12, 7, 22);
      final working = Report(
        id: 'rep-1',
        displayId: 'SPH-1001',
        reporterId: 'u-warga',
        reporterName: 'Ayu',
        locationText: 'Dekat bundaran',
        street: 'Jalan Dompak',
        district: 'Bukit Bestari',
        city: 'Tanjungpinang',
        latitude: 0.91,
        longitude: 104.45,
        category: 'Sampah rumah tangga',
        description: 'Tumpukan sampah.',
        status: ReportStatus.dikerjakan,
        createdAt: now,
        updatedAt: now,
      );
      final done = working.copyWith(status: ReportStatus.selesai);
      final assigned = working.copyWith(status: ReportStatus.ditugaskan);

      final wargaWorking = detectWargaNotifications(
        {'rep-1': ReportStatus.ditugaskan},
        [working],
      );
      expect(wargaWorking.length, 1);
      expect(wargaWorking.first.title, 'Sedang Dikerjakan');

      final wargaDone = detectWargaNotifications(
        {'rep-1': ReportStatus.dikerjakan},
        [done],
      );
      expect(wargaDone.length, 1);
      expect(wargaDone.first.title, 'Laporan Selesai');

      final petugasNew = detectPetugasNotifications(const <String>{}, [
        assigned,
      ]);
      expect(petugasNew.length, 1);
      expect(petugasNew.first.title, 'Penugasan Baru Masuk');
    },
  );

  test('formatDateTime converts UTC timestamps to local time', () {
    final utcTime = DateTime.utc(2026, 12, 6, 16, 40);
    final localTime = utcTime.toLocal();
    final expectedHh = localTime.hour.toString().padLeft(2, '0');
    final expectedMm = localTime.minute.toString().padLeft(2, '0');

    expect(formatDateTime(utcTime), endsWith('• $expectedHh:$expectedMm'));
    expect(
      timeAgo(DateTime.now().add(const Duration(seconds: 5))),
      'baru saja',
    );
  });

  test('Area.displayLabel formats name and city without duplication', () {
    const areaWithCity = Area(
      id: 'area-a',
      name: 'Kecamatan A',
      city: 'Batam',
      district: 'Kecamatan A',
    );
    const areaContainingCity = Area(
      id: 'area-c',
      name: 'Batam Kota',
      city: 'Batam',
      district: 'Batam Kota',
    );
    const areaNoCity = Area(id: 'area-x', name: 'Wilayah Khusus');

    expect(areaWithCity.displayLabel, 'Kecamatan A, Batam');
    expect(areaContainingCity.displayLabel, 'Batam Kota');
    expect(areaNoCity.displayLabel, 'Wilayah Khusus');
  });

  test('Report structuredAddress and fullLocationSummary format fields', () {
    final now = DateTime(2026, 12, 6, 12);
    final report = Report(
      id: 'rep-1',
      displayId: 'SPH-0001',
      reporterId: 'u-warga',
      reporterName: 'Ayu Lestari',
      areaId: 'area-a',
      city: 'Batam',
      district: 'Kecamatan A',
      street: 'Jalan Merdeka',
      landmark: 'Depan kantor kelurahan',
      locationText: 'Depan kantor kelurahan',
      latitude: 1.13,
      longitude: 104.05,
      category: 'Sampah rumah tangga',
      description: 'Tumpukan sampah di pinggir jalan.',
      status: ReportStatus.menunggu,
      createdAt: now,
      updatedAt: now,
    );

    expect(report.structuredAddress, 'Jalan Merdeka, Kecamatan A, Batam');
    expect(
      report.fullLocationSummary,
      'Depan kantor kelurahan · Jalan Merdeka, Kecamatan A, Batam',
    );
  });

  testWidgets('AreaBanner and ReportCard display area and structured address', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 6, 12);
    final report = Report(
      id: 'rep-1',
      displayId: 'SPH-0001',
      reporterId: 'u-warga',
      reporterName: 'Ayu Lestari',
      areaId: 'area-a',
      city: 'Batam',
      district: 'Kecamatan A',
      street: 'Jalan Merdeka',
      landmark: 'Depan kantor kelurahan',
      locationText: 'Depan kantor kelurahan',
      latitude: 1.13,
      longitude: 104.05,
      category: 'Sampah rumah tangga',
      description: 'Tumpukan sampah di pinggir jalan.',
      status: ReportStatus.menunggu,
      createdAt: now,
      updatedAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const AreaBanner(
                label: 'Area kelola',
                areaName: 'Kecamatan A, Batam',
                trailing: '2 petugas',
              ),
              ReportCard(
                report: report,
                showReporter: true,
                areaLabel: 'Kecamatan A, Batam',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Area kelola'), findsOneWidget);
    expect(find.text('2 petugas'), findsOneWidget);
    expect(find.text('Kecamatan A, Batam'), findsNWidgets(2));
    expect(find.text('Depan kantor kelurahan'), findsOneWidget);
    expect(find.text('Jalan Merdeka, Kecamatan A, Batam'), findsOneWidget);
  });

  testWidgets('ReportPhoto opens fullscreen zoomable preview when tapped', (
    tester,
  ) async {
    // Valid 1x1 transparent PNG in base64
    const tinyPngBase64 =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ReportPhoto(
            data: tinyPngBase64,
            width: double.infinity,
            height: 210,
            previewTitle: 'Foto laporan SPH-TEST',
          ),
        ),
      ),
    );

    expect(find.text('Perbesar'), findsOneWidget);
    await tester.tap(find.byType(ReportPhoto));
    await tester.pumpAndSettle();

    expect(find.text('Foto laporan SPH-TEST'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Foto laporan SPH-TEST'), findsNothing);
  });
}
