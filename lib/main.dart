import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MusicPlayerScreen(),
    );
  }
}

// ── Song data ──────────────────────────────────────────────────────────────
// Each song has a title, an audio file (inside assets/audio/), and an image.
const List<Map<String, String>> songs = [
  {
    'title': 'Irllylikeu khalas2',
    'audio': 'audio/Irllylikeu khalas2.m4a.mp4',
    'image': 'assets/images/Irllylikeu.jpeg',
  },
  {
    'title': 'Misery',
    'audio': 'audio/Misery.m4a.mp4',
    'image': 'assets/images/Misery.jpeg',
  },
  {
    'title': 'Pain',
    'audio': 'audio/Pain.m4a.mp4',
    'image': 'assets/images/pain.jpeg',
  },
];

// ── Screen ─────────────────────────────────────────────────────────────────
class MusicPlayerScreen extends StatefulWidget {
  const MusicPlayerScreen({super.key});

  @override
  State<MusicPlayerScreen> createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends State<MusicPlayerScreen> {
  final _player = AudioPlayer();

  int _index = 0;                       // index of the current song
  bool _isPlaying = false;
  Duration _position = Duration.zero;   // how far into the song we are
  Duration _duration = Duration.zero;   // total song length

  @override
  void initState() {
    super.initState();

    // Update state whenever the player fires an event
    _player.onPlayerStateChanged.listen((s) => setState(() => _isPlaying = s == PlayerState.playing));
    _player.onDurationChanged.listen((d)    => setState(() => _duration = d));
    _player.onPositionChanged.listen((p)    => setState(() => _position = p));
    _player.onPlayerComplete.listen((_)     => _changeSong(1)); // auto-advance

    _loadSong();
  }

  // Load (but don't play) the song at _index
  Future<void> _loadSong() async {
    await _player.setSource(AssetSource(songs[_index]['audio']!));
  }

  // direction: +1 = next song, -1 = previous song
  void _changeSong(int direction) {
    setState(() => _index = (_index + direction + songs.length) % songs.length);
    _loadSong().then((_) => _player.resume());
  }

  // Turn a Duration into a readable string like "0:03:45"
  String _formatTime(Duration d) => d.toString().split('.').first;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final song = songs[_index];

    return Scaffold(
      appBar: AppBar(title: const Text('Music Player'), centerTitle: true),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            // Album art
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(song['image']!, width: 200, height: 200, fit: BoxFit.cover),
            ),
            const SizedBox(height: 20),

            // Song title & artist
            Text(song['title']!, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('Artist: Alaskrrt', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 20),

            // Progress slider — drag to seek
            Slider(
              min: 0,
              max: _duration.inSeconds.toDouble(),
              value: _position.inSeconds.clamp(0, _duration.inSeconds).toDouble(),
              onChanged: (value) async {
                await _player.seek(Duration(seconds: value.toInt()));
                await _player.resume();
              },
            ),

            // Current time / total time
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatTime(_position)),
                  Text(_formatTime(_duration)),
                ],
              ),
            ),

            // Controls: ⏮  ▶/⏸  ⏭
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(icon: const Icon(Icons.skip_previous), iconSize: 48, onPressed: () => _changeSong(-1)),
                IconButton(
                  icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                  iconSize: 64,
                  onPressed: () => _isPlaying ? _player.pause() : _player.resume(),
                ),
                IconButton(icon: const Icon(Icons.skip_next), iconSize: 48, onPressed: () => _changeSong(1)),
              ],
            ),

          ],
        ),
      ),
    );
  }
}
