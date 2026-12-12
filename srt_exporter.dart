import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/subtitle_segment.dart';

class SrtExporter {
  static String formatTimestamp(int milliseconds) {
    final safeMs = milliseconds < 0 ? 0 : milliseconds;
    final duration = Duration(milliseconds: safeMs);
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    final millis = (duration.inMilliseconds % 1000).toString().padLeft(3, '0');
    return '$hours:$minutes:$seconds,$millis';
  }

  static String buildSrtContent(List<SubtitleSegment> segments) {
    final buffer = StringBuffer();
    int counter = 1;

    for (final seg in segments) {
      final cleanText = seg.text.trim();
      if (cleanText.isEmpty) continue;

      buffer.writeln(counter);
      buffer.writeln(
        '${formatTimestamp(seg.startMs)} --> ${formatTimestamp(seg.endMs)}',
      );
      buffer.writeln(cleanText);
      buffer.writeln();
      counter++;
    }

    return buffer.toString();
  }

  static Future<File> saveSrtFile({
    required List<SubtitleSegment> segments,
    String fileName = 'transkrip_audio',
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final sanitizedName = fileName.replaceAll(RegExp(r'[^\w\-_]'), '_');
    final file = File('${directory.path}/$sanitizedName.srt');

    final srtContent = buildSrtContent(segments);
    await file.writeAsString(srtContent, encoding: utf8);
    return file;
  }

  static Future<void> exportAndShare({
    required List<SubtitleSegment> segments,
    String fileName = 'transkrip_audio',
  }) async {
    final file = await saveSrtFile(segments: segments, fileName: fileName);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/x-subrip')],
      text: 'Hasil ekspor subtitle SRT',
    );
  }
}
