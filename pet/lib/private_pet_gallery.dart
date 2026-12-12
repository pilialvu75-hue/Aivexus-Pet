import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

const _path = 'assets/private_pet';
const privatePetCharacters = ['Lamù', 'Ataru'];
const privatePetScenes = <String, String>{
  'La mezzaluna con Shinobu': 'moon.webp',
  'La fiammata di Ten': 'ten.webp',
  'Lamù e l’elettricità': 'electric.webp',
  'Lamù e Ataru: la scossa': 'shock.webp',
};

class PrivatePetGallery extends StatelessWidget {
  const PrivatePetGallery({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Lamù e Ataru • beta privata'),
        bottom: const TabBar(tabs: [Tab(text: 'Personaggi'), Tab(text: 'Teatrini')]),
      ),
      body: const TabBarView(children: [_Characters(), _Scenes()]),
    ),
  );
}

class _Characters extends StatefulWidget {
  const _Characters();
  @override
  State<_Characters> createState() => _CharactersState();
}

class _CharactersState extends State<_Characters> {
  int selection = 0;
  @override
  Widget build(BuildContext context) => Column(children: [
    Padding(
      padding: const EdgeInsets.all(12),
      child: SegmentedButton<int>(
        segments: [
          for (var i = 0; i < privatePetCharacters.length; i++)
            ButtonSegment(value: i, label: Text(privatePetCharacters[i])),
        ],
        selected: {selection},
        onSelectionChanged: (value) => setState(() => selection = value.single),
      ),
    ),
    Expanded(child: _SpriteGallery(
      key: ValueKey(selection), id: selection == 0 ? 'lamu' : 'ataru',
    )),
  ]);
}

class _SpriteGallery extends StatefulWidget {
  const _SpriteGallery({super.key, required this.id});
  final String id;
  @override
  State<_SpriteGallery> createState() => _SpriteGalleryState();
}

class _SpriteGalleryState extends State<_SpriteGallery>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _frame = ValueNotifier<int>(0);
  ui.Image? _atlas;
  String? _error;
  Map<String, List<(int, int)>>? _actions;
  String _chosen = 'riposo';
  Duration _start = Duration.zero;
  Duration _elapsed = Duration.zero;
  bool _playing = true;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_advance);
    _load();
  }

  Future<void> _load() async {
    ui.Image? image;
    try {
      final id = widget.id;
      final manifest = jsonDecode(await rootBundle.loadString('$_path/$id/manifest.json')) as Map<String, dynamic>;
      if (manifest['frameWidth'] != 64 || manifest['frameHeight'] != 64 ||
          manifest['columnCount'] != 8 || manifest['frameCount'] != 22) {
        throw const FormatException('Atlante incompatibile');
      }
      final actions = (manifest['actions'] as Map<String, dynamic>).map((name, value) {
        final rows = (value as List<dynamic>).map((item) {
          final row = item as List<dynamic>;
          final index = row[0] as int;
          final duration = row[1] as int;
          if (index < 0 || index >= 22 || duration < 40 || duration > 10000) {
            throw const FormatException('Fotogramma incompatibile');
          }
          return (index, duration);
        }).toList(growable: false);
        if (rows.isEmpty) throw const FormatException('Azione vuota');
        return MapEntry(name, rows);
      });
      if (!actions.containsKey('riposo')) {
        throw const FormatException('Riposo assente');
      }
      final bytes = await rootBundle.load('$_path/$id/$id-atlas-64.png');
      final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
      try {
        image = (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
      if (!mounted) return;
      if (image.width != 512 || image.height != 192) {
        throw const FormatException('Dimensioni atlante incompatibili');
      }
      setState(() {
        _atlas = image;
        _actions = actions;
      });
      image = null;
      _ticker.start();
    } catch (_) {
      if (mounted) setState(() => _error = 'Sprite non disponibile.');
    } finally {
      image?.dispose();
    }
  }

  void _advance(Duration elapsed) {
    _elapsed = elapsed;
    if (!_playing) return;
    final sequence = _actions?[_chosen];
    if (sequence == null) return;
    final total = sequence.fold<int>(0, (sum, row) => sum + row.$2);
    var ms = (elapsed - _start).inMilliseconds % total;
    for (final (index, duration) in sequence) {
      if (ms < duration) {
        _frame.value = index;
        return;
      }
      ms -= duration;
    }
  }

  void _select(String value) {
    setState(() {
      _chosen = value;
      _start = _elapsed;
      _playing = true;
      _frame.value = _actions![value]!.first.$1;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return Center(child: Text(_error!));
    if (_atlas == null) return const Center(child: CircularProgressIndicator());
    return Column(children: [
      const SizedBox(height: 8),
      Expanded(
        child: Center(
          child: RepaintBoundary(
            child: CustomPaint(size: const Size.square(192), painter: _AtlasPainter(_atlas!, _frame)),
          ),
        ),
      ),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        children: [
          for (final action in _actions!.keys)
            ChoiceChip(
              label: Text(action.replaceAll('_', ' ')),
              selected: action == _chosen,
              onSelected: (_) => _select(action),
            ),
        ],
      ),
      TextButton.icon(
        onPressed: () => setState(() {
          _playing = !_playing;
          if (_playing) _start = _elapsed;
        }),
        icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
        label: Text(_playing ? 'Pausa' : 'Riprendi'),
      ),
    ]);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    _atlas?.dispose();
    super.dispose();
  }
}

class _AtlasPainter extends CustomPainter {
  _AtlasPainter(this.atlas, this.frame) : super(repaint: frame);
  final ui.Image atlas;
  final ValueNotifier<int> frame;
  @override
  void paint(Canvas canvas, Size size) {
    final i = frame.value;
    canvas.drawImageRect(atlas,
      Rect.fromLTWH((i % 8) * 64.0, (i ~/ 8) * 64.0, 64, 64),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.none,
    );
  }
  @override
  bool shouldRepaint(_AtlasPainter oldDelegate) => oldDelegate.atlas != atlas;
}

class _Scenes extends StatelessWidget {
  const _Scenes();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(12),
    children: [
      for (final scene in privatePetScenes.entries)
        ListTile(
          leading: const Icon(Icons.theater_comedy),
          title: Text(scene.key),
          trailing: const Icon(Icons.play_arrow),
          onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(
            builder: (_) => _ScenePlayer(title: scene.key, file: scene.value),
          )),
        ),
    ],
  );
}

class _ScenePlayer extends StatefulWidget {
  const _ScenePlayer({required this.title, required this.file});
  final String title;
  final String file;
  @override
  State<_ScenePlayer> createState() => _ScenePlayerState();
}

class _ScenePlayerState extends State<_ScenePlayer> {
  int _play = 0;
  bool _visible = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: Column(children: [
      Expanded(child: Center(child: _visible ? Image.asset(
        '$_path/${widget.file}', key: ValueKey(_play), fit: BoxFit.contain,
        semanticLabel: widget.title,
        errorBuilder: (context, error, stackTrace) => const Text('Teatrino non disponibile.'),
      ) : const Text('In pausa'))),
      SafeArea(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        TextButton.icon(
          onPressed: () => setState(() => _visible = false),
          icon: const Icon(Icons.pause), label: const Text('Pausa'),
        ),
        TextButton.icon(
          onPressed: () => setState(() {
            _visible = true;
            _play++;
          }),
          icon: const Icon(Icons.replay), label: const Text('Ripeti'),
        ),
      ])),
    ]),
  );
}
