import 'package:flutter/material.dart';
import '../models/subtitle_segment.dart';
import '../utils/srt_exporter.dart';

class ExportSrtButton extends StatefulWidget {
  final List<SubtitleSegment> segments;
  final String fileName;

  const ExportSrtButton({
    super.key,
    required this.segments,
    this.fileName = 'transkrip_audio',
  });

  @override
  State<ExportSrtButton> createState() => _ExportSrtButtonState();
}

class _ExportSrtButtonState extends State<ExportSrtButton> {
  bool _isExporting = false;

  Future<void> _handleExport() async {
    if (widget.segments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada segmen transkrip untuk diekspor.')),
      );
      return;
    }

    setState(() => _isExporting = true);
    try {
      await SrtExporter.exportAndShare(
        segments: widget.segments,
        fileName: widget.fileName,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengekspor SRT: $e')),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _isExporting ? null : _handleExport,
      icon: _isExporting
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.subtitles),
      label: Text(_isExporting ? 'Mengekspor...' : 'Ekspor .SRT'),
    );
  }
}
