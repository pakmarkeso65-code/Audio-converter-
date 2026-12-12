import 'dart:convert';
import 'package:flutter/material.dart';
import 'models/subtitle_segment.dart';
import 'utils/transcript_parser.dart';
import 'widgets/export_srt_button.dart';

void main() {
  runApp(const SrtTranscriptApp());
}

class SrtTranscriptApp extends StatelessWidget {
  const SrtTranscriptApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Transkrip ke SRT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const TranscriptHomePage(),
    );
  }
}

class TranscriptHomePage extends StatefulWidget {
  const TranscriptHomePage({super.key});

  @override
  State<TranscriptHomePage> createState() => _TranscriptHomePageState();
}

class _TranscriptHomePageState extends State<TranscriptHomePage> {
  late List<SubtitleSegment> _segments;

  static const String _sampleWhisperJson = '''
  {
    "segments": [
      {
        "id": 0,
        "start": 0.5,
        "end": 3.8,
        "text": "Halo semuanya, selamat datang di catatan rapat hari ini."
      },
      {
        "id": 1,
        "start": 4.2,
        "end": 8.1,
        "text": "Kita akan membahas fitur ekspor subtitle format SRT."
      },
      {
        "id": 2,
        "start": 8.5,
        "end": 12.4,
        "text": "Pastikan timestamp dan teks sudah sesuai sebelum dibagikan."
      }
    ]
  }
  ''';

  @override
  void initState() {
    super.initState();
    _loadSampleTranscript();
  }

  void _loadSampleTranscript() {
    final decoded = jsonDecode(_sampleWhisperJson) as Map<String, dynamic>;
    setState(() {
      _segments = TranscriptParser.fromWhisperJson(decoded);
    });
  }

  String _formatMs(int ms) {
    final duration = Duration(milliseconds: ms);
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final millis = (duration.inMilliseconds % 1000).toString().padLeft(3, '0');
    return '$minutes:$seconds,$millis';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transkrip Audio & Ekspor SRT'),
        actions: [
          IconButton(
            onPressed: _loadSampleTranscript,
            tooltip: 'Muat ulang contoh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Jumlah Blok: ${_segments.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                ExportSrtButton(
                  fileName: 'hasil_transkrip',
                  segments: _segments,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _segments.isEmpty
                  ? const Center(child: Text('Belum ada segmen subtitle.'))
                  : ListView.separated(
                      itemCount: _segments.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final seg = _segments[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text('${seg.index}'),
                            ),
                            title: Text(seg.text),
                            subtitle: Text(
                              '${_formatMs(seg.startMs)} --> ${_formatMs(seg.endMs)}',
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
