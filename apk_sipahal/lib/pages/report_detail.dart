import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../core/theme.dart';
import '../core/utils.dart';
import '../data/app_store.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../widgets/common.dart';
import '../widgets/map_widgets.dart';

class ReportDetailPage extends StatelessWidget {
  const ReportDetailPage({
    super.key,
    required this.report,
    this.showReporter = true,
    this.footer,
  });

  final Report report;
  final bool showReporter;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final areaName = AppStore.instance.areaLabel(report.areaId);
    final city = report.city?.trim() ?? '';
    final district = report.district?.trim() ?? '';
    final street = report.street?.trim() ?? '';
    final landmark = (report.landmark ?? '').trim();
    final hasLocationDetails =
        areaName != null ||
        city.isNotEmpty ||
        district.isNotEmpty ||
        street.isNotEmpty ||
        landmark.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text('Laporan ${report.displayId}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(report.status),
                    const Spacer(),
                    Text(
                      timeAgo(report.updatedAt),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  report.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _Chip(
                      icon: Icons.category_outlined,
                      label: report.category,
                    ),
                    if (areaName != null)
                      _Chip(icon: Icons.map_outlined, label: areaName),
                    _Chip(
                      icon: Icons.place_outlined,
                      label: report.locationText,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SectionTitle('Lokasi kejadian'),
          CardBox(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocationPreview(
                  location: report.location,
                  height: 160,
                  onOpenMap: () => _navigate(context),
                ),
                if (hasLocationDetails) ...[
                  const SizedBox(height: 10),
                  const Divider(height: 1, color: AppColors.line),
                  const SizedBox(height: 6),
                  if (areaName != null)
                    InfoRow(
                      label: 'Area',
                      value: areaName,
                      icon: Icons.map_outlined,
                    ),
                  if (city.isNotEmpty)
                    InfoRow(
                      label: 'Kota',
                      value: city,
                      icon: Icons.location_city_rounded,
                    ),
                  if (district.isNotEmpty)
                    InfoRow(
                      label: 'Kecamatan',
                      value: district,
                      icon: Icons.holiday_village_outlined,
                    ),
                  if (street.isNotEmpty)
                    InfoRow(
                      label: 'Jalan',
                      value: street,
                      icon: Icons.signpost_outlined,
                    ),
                  if (landmark.isNotEmpty)
                    InfoRow(
                      label: 'Patokan',
                      value: landmark,
                      icon: Icons.place_outlined,
                    ),
                ],
              ],
            ),
          ),
          if (report.photoData != null &&
              report.photoData!.trim().isNotEmpty) ...[
            const SectionTitle('Foto laporan'),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ReportPhoto(
                data: report.photoData!,
                height: 210,
                width: double.infinity,
                previewTitle: 'Foto laporan ${report.displayId}',
              ),
            ),
          ],
          if (report.status == ReportStatus.ditolak &&
              report.rejectionReason != null) ...[
            const SectionTitle('Alasan penolakan'),
            CardBox(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.red,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      report.rejectionReason!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: AppColors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (report.assignment?.workNote != null) ...[
            const SectionTitle('Catatan petugas'),
            CardBox(
              child: Text(
                report.assignment!.workNote!,
                style: const TextStyle(fontSize: 12.5, height: 1.45),
              ),
            ),
          ],
          if (report.assignment?.proofPhotoPath != null &&
              report.assignment!.proofPhotoPath!.trim().isNotEmpty) ...[
            const SectionTitle('Foto bukti pengerjaan'),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ReportPhoto(
                data: report.assignment!.proofPhotoPath!,
                height: 210,
                width: double.infinity,
                previewTitle: 'Foto bukti ${report.displayId}',
              ),
            ),
          ],
          const SectionTitle('Informasi laporan'),
          CardBox(
            child: Column(
              children: [
                if (showReporter)
                  InfoRow(
                    label: 'Pelapor',
                    value: report.reporterName,
                    icon: Icons.person_outline_rounded,
                  ),
                InfoRow(
                  label: 'Petugas',
                  value: report.assignedOfficerName ?? 'Belum ditugaskan',
                  icon: Icons.engineering_outlined,
                ),
                InfoRow(
                  label: 'Dibuat',
                  value: formatDateTime(report.createdAt),
                  icon: Icons.schedule_rounded,
                ),
                InfoRow(
                  label: 'Diperbarui',
                  value: formatDateTime(report.updatedAt),
                  icon: Icons.update_rounded,
                ),
                InfoRow(
                  label: 'Koordinat',
                  value: report.location.coordinates,
                  icon: Icons.gps_fixed_rounded,
                ),
              ],
            ),
          ),
          const SectionTitle('Riwayat status'),
          StatusTimeline(report: report),
          if (footer != null) ...[const SizedBox(height: 18), footer!],
        ],
      ),
    );
  }

  Future<void> _navigate(BuildContext context) async {
    try {
      await LocationService().openNavigation(
        latitude: report.latitude,
        longitude: report.longitude,
        label: report.locationText,
      );
    } catch (error) {
      if (!context.mounted) return;
      showSnack(
        context,
        'Tidak bisa membuka aplikasi peta: $error',
        error: true,
      );
    }
  }
}

class ReportPhoto extends StatefulWidget {
  const ReportPhoto({
    super.key,
    required this.data,
    this.height = 180,
    this.width,
    this.enablePreview = true,
    this.previewTitle = 'Foto laporan',
  });

  final String data;
  final double height;
  final double? width;
  final bool enablePreview;
  final String previewTitle;

  @override
  State<ReportPhoto> createState() => _ReportPhotoState();
}

class _ReportPhotoState extends State<ReportPhoto> {
  static final Map<String, Uint8List> _webCache = <String, Uint8List>{};
  static const _headers = <String, String>{
    'ngrok-skip-browser-warning': 'true',
  };

  Future<Uint8List?>? _webBytesFuture;

  String get _normalizedUrl {
    final raw = widget.data.trim();
    if (raw.startsWith('http://') && raw.contains('.ngrok-free.')) {
      return 'https://${raw.substring(7)}';
    }
    return raw;
  }

  bool get _isNetworkUrl {
    final raw = _normalizedUrl;
    return raw.startsWith('http://') || raw.startsWith('https://');
  }

  @override
  void initState() {
    super.initState();
    _prepareWebLoad();
  }

  @override
  void didUpdateWidget(covariant ReportPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      _prepareWebLoad();
    }
  }

  void _prepareWebLoad() {
    if (!kIsWeb || !_isNetworkUrl) {
      _webBytesFuture = null;
      return;
    }
    final url = _normalizedUrl;
    final cached = _webCache[url];
    if (cached != null) {
      _webBytesFuture = Future<Uint8List?>.value(cached);
      return;
    }
    _webBytesFuture = _fetchWebBytes(url);
  }

  Future<Uint8List?> _fetchWebBytes(String url) async {
    try {
      final res = await http
          .get(Uri.parse(url), headers: _headers)
          .timeout(const Duration(seconds: 20));
      if (res.statusCode >= 200 &&
          res.statusCode < 300 &&
          res.bodyBytes.isNotEmpty) {
        _webCache[url] = res.bodyBytes;
        return res.bodyBytes;
      }
    } catch (_) {}
    return null;
  }

  void _openPreview(Widget fullImage) {
    if (!widget.enablePreview) return;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      useSafeArea: false,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.pop(dialogContext),
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: Center(child: fullImage),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.previewTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.pop(dialogContext),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.5),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.close_rounded, size: 22),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wrapClickable({required Widget child, required Widget fullImage}) {
    if (!widget.enablePreview) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openPreview(fullImage),
      child: SizedBox(
        height: widget.height,
        width: widget.width ?? double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            Positioned(
              right: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.zoom_in_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Perbesar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isNetworkUrl) {
      final url = _normalizedUrl;
      if (kIsWeb) {
        return FutureBuilder<Uint8List?>(
          future: _webBytesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _loading();
            }
            final bytes = snapshot.data;
            if (bytes == null || bytes.isEmpty) {
              return _placeholder();
            }
            return _wrapClickable(
              child: Image.memory(
                bytes,
                height: widget.height,
                width: widget.width,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _placeholder(),
              ),
              fullImage: Image.memory(
                bytes,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _placeholder(),
              ),
            );
          },
        );
      }
      return _wrapClickable(
        child: Image.network(
          url,
          headers: _headers,
          height: widget.height,
          width: widget.width,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return _loading();
          },
          errorBuilder: (_, _, _) => _placeholder(),
        ),
        fullImage: Image.network(
          url,
          headers: _headers,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const CircularProgressIndicator(color: Colors.white);
          },
          errorBuilder: (_, _, _) => _placeholder(),
        ),
      );
    }
    try {
      final raw = widget.data.contains(';base64,')
          ? widget.data.split(';base64,').last
          : widget.data;
      final bytes = base64Decode(raw);
      return _wrapClickable(
        child: Image.memory(
          bytes,
          height: widget.height,
          width: widget.width,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _placeholder(),
        ),
        fullImage: Image.memory(
          bytes,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => _placeholder(),
        ),
      );
    } catch (_) {
      return _placeholder();
    }
  }

  Widget _loading() => Container(
    height: widget.height,
    width: widget.width,
    color: const Color(0xFFE8EFE2),
    alignment: Alignment.center,
    child: const CircularProgressIndicator(strokeWidth: 2.4),
  );

  Widget _placeholder() => Container(
    height: widget.height,
    width: widget.width,
    color: const Color(0xFFE8EFE2),
    alignment: Alignment.center,
    child: const Icon(
      Icons.broken_image_outlined,
      color: AppColors.muted,
      size: 34,
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 240),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.teal),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
