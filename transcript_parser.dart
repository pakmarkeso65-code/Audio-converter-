import '../models/subtitle_segment.dart';

class TranscriptParser {
  /// Mengubah JSON dari OpenAI Whisper (response_format=verbose_json)
  /// yang memiliki field `segments` berisi `start`, `end`, dan `text`.
  static List<SubtitleSegment> fromWhisperJson(Map<String, dynamic> json) {
    final rawSegments = json['segments'] as List<dynamic>? ?? [];
    final result = <SubtitleSegment>[];

    int counter = 1;
    for (final item in rawSegments) {
      if (item is! Map<String, dynamic>) continue;

      final text = (item['text'] as String? ?? '').trim();
      if (text.isEmpty) continue;

      final startSec = (item['start'] as num?)?.toDouble() ?? 0.0;
      final endSec = (item['end'] as num?)?.toDouble() ?? startSec;

      final startMs = (startSec * 1000).round();
      final endMs = ((endSec * 1000).round()).clamp(startMs + 500, 1 << 31).toInt();

      result.add(
        SubtitleSegment(
          index: counter++,
          startMs: startMs,
          endMs: endMs,
          text: text,
        ),
      );
    }

    return result;
  }

  /// Mengubah JSON dari Deepgram (`words` berisi `punctuated_word`/`word`, `start`, `end`)
  /// menjadi blok subtitle yang nyaman dibaca.
  static List<SubtitleSegment> fromDeepgramJson(
    Map<String, dynamic> json, {
    int maxWordsPerBlock = 10,
    int maxPauseMs = 1200,
  }) {
    final results = json['results'] as Map<String, dynamic>?;
    final channels = results?['channels'] as List<dynamic>? ?? [];
    if (channels.isEmpty) return [];

    final firstChannel = channels.first as Map<String, dynamic>? ?? {};
    final alternatives = firstChannel['alternatives'] as List<dynamic>? ?? [];
    if (alternatives.isEmpty) return [];

    final firstAlt = alternatives.first as Map<String, dynamic>? ?? {};
    final words = firstAlt['words'] as List<dynamic>? ?? [];
    if (words.isEmpty) return [];

    final segments = <SubtitleSegment>[];
    final currentWords = <String>[];
    int? blockStartMs;
    int? blockEndMs;
    int counter = 1;

    void flushBlock() {
      if (currentWords.isEmpty || blockStartMs == null || blockEndMs == null) {
        return;
      }
      final combinedText = currentWords.join(' ').trim();
      if (combinedText.isNotEmpty) {
        segments.add(
          SubtitleSegment(
            index: counter++,
            startMs: blockStartMs!,
            endMs: blockEndMs! <= blockStartMs! ? blockStartMs! + 500 : blockEndMs!,
            text: combinedText,
          ),
        );
      }
      currentWords.clear();
      blockStartMs = null;
      blockEndMs = null;
    }

    for (final rawWord in words) {
      if (rawWord is! Map<String, dynamic>) continue;

      final wordText = ((rawWord['punctuated_word'] ?? rawWord['word']) as String? ?? '').trim();
      if (wordText.isEmpty) continue;

      final startSec = (rawWord['start'] as num?)?.toDouble() ?? 0.0;
      final endSec = (rawWord['end'] as num?)?.toDouble() ?? startSec;
      final wordStartMs = (startSec * 1000).round();
      final wordEndMs = (endSec * 1000).round();

      if (blockStartMs == null) {
        blockStartMs = wordStartMs;
        blockEndMs = wordEndMs;
        currentWords.add(wordText);
        continue;
      }

      final gapMs = wordStartMs - (blockEndMs ?? wordStartMs);
      final reachedWordLimit = currentWords.length >= maxWordsPerBlock;
      final reachedPauseLimit = gapMs > maxPauseMs;

      if (reachedWordLimit || reachedPauseLimit) {
        flushBlock();
        blockStartMs = wordStartMs;
        blockEndMs = wordEndMs;
        currentWords.add(wordText);
      } else {
        blockEndMs = wordEndMs;
        currentWords.add(wordText);
      }
    }

    flushBlock();
    return segments;
  }
}
