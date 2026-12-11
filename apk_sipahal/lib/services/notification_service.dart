import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/models.dart';

class AppNotificationMessage {
  const AppNotificationMessage({required this.title, required this.body});

  final String title;
  final String body;
}

/// Deteksi perubahan status laporan warga untuk memicu notifikasi.
List<AppNotificationMessage> detectWargaNotifications(
  Map<String, ReportStatus> previousStatuses,
  List<Report> currentReports,
) {
  final notifications = <AppNotificationMessage>[];
  for (final report in currentReports) {
    final prev = previousStatuses[report.id];
    if (prev == null || prev == report.status) continue;

    switch (report.status) {
      case ReportStatus.diverifikasi:
        notifications.add(
          AppNotificationMessage(
            title: 'Laporan Diverifikasi',
            body: 'Laporan ${report.displayId} sudah diverifikasi admin.',
          ),
        );
      case ReportStatus.ditugaskan:
        final officer = report.assignedOfficerName?.trim();
        notifications.add(
          AppNotificationMessage(
            title: 'Petugas Ditugaskan',
            body: officer != null && officer.isNotEmpty
                ? 'Laporan ${report.displayId} ditugaskan ke $officer.'
                : 'Laporan ${report.displayId} telah ditugaskan ke petugas.',
          ),
        );
      case ReportStatus.dikerjakan:
        notifications.add(
          AppNotificationMessage(
            title: 'Sedang Dikerjakan',
            body:
                'Laporan ${report.displayId} di ${report.locationText} sedang dikerjakan petugas.',
          ),
        );
      case ReportStatus.selesai:
        notifications.add(
          AppNotificationMessage(
            title: 'Laporan Selesai',
            body:
                'Laporan ${report.displayId} di ${report.locationText} sudah selesai dikerjakan.',
          ),
        );
      case ReportStatus.ditolak:
        final reason = report.rejectionReason?.trim();
        notifications.add(
          AppNotificationMessage(
            title: 'Laporan Ditolak',
            body: reason != null && reason.isNotEmpty
                ? 'Laporan ${report.displayId} ditolak: $reason'
                : 'Laporan ${report.displayId} ditolak oleh admin.',
          ),
        );
      case ReportStatus.menunggu:
        break;
    }
  }
  return notifications;
}

/// Deteksi tugas baru yang masuk ke petugas.
List<AppNotificationMessage> detectPetugasNotifications(
  Set<String> previousTaskIds,
  List<Report> currentAssignedReports,
) {
  final notifications = <AppNotificationMessage>[];
  for (final report in currentAssignedReports) {
    if (previousTaskIds.contains(report.id)) continue;
    if (report.status != ReportStatus.ditugaskan &&
        report.status != ReportStatus.dikerjakan) {
      continue;
    }
    notifications.add(
      AppNotificationMessage(
        title: 'Penugasan Baru Masuk',
        body: 'Tugas ${report.displayId} di ${report.fullLocationSummary}.',
      ),
    );
  }
  return notifications;
}

/// Layanan notifikasi lokal Android (aman dipanggil di Web/Windows/Test).
@pragma('vm:entry-point')
Future<void> handleBackgroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const _channelId = 'sipahal_updates';
  static const _channelName = 'Pembaruan Laporan SIPAHAL';
  static const _channelDescription =
      'Notifikasi status laporan warga, penugasan petugas, dan laporan baru.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  int _nextId = 100;

  String? get fcmToken => _fcmToken;
  String? _fcmToken;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> init() async {
    if (_initialized || !_isAndroid) return;
    try {
      FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      // Android FCM exposes the registration token through getToken while
      // retaining compatibility with existing Firebase platform versions.
      // ignore: deprecated_member_use
      _fcmToken = await messaging.getToken();
      FirebaseMessaging.onMessage.listen((message) {
        final notification = message.notification;
        if (notification != null) {
          show(
            title: notification.title ?? 'SIPAHAL',
            body: notification.body ?? '',
          );
        }
      });
    } catch (error) {
      debugPrint('Gagal inisialisasi Firebase Messaging: $error');
    }
    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const settings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(settings: settings);
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      _initialized = true;
    } catch (error) {
      debugPrint('Gagal inisialisasi notifikasi lokal: $error');
    }
  }

  Future<void> show({required String title, required String body}) async {
    if (!_isAndroid) return;
    if (!_initialized) {
      await init();
    }
    if (!_initialized) return;

    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _plugin.show(
        id: _nextId++,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (error) {
      debugPrint('Gagal menampilkan notifikasi lokal: $error');
    }
  }
}
