import 'package:flutter/material.dart';

import '../native.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';

class BehaviorScreen extends StatefulWidget {
  const BehaviorScreen({super.key, required this.store});

  final Store store;

  @override
  State<BehaviorScreen> createState() => _BehaviorScreenState();
}

class _BehaviorScreenState extends State<BehaviorScreen> {
  late int _duration = widget.store.settings.duration;
  late double _scale = widget.store.settings.scale;

  IslandSettings get _s => widget.store.settings;

  Future<void> _preview() async {
    final shown = await Native.preview();
    if (!shown && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Allow display over other apps first.')),
      );
    }
  }

  Widget _slider({
    required String title,
    required String value,
    required Slider slider,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: Typo.title)),
              Text(value, style: Typo.title.copyWith(color: Pal.amber)),
            ],
          ),
          slider,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageBar(title: 'Behavior'),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.store,
                builder: (context, _) => ListView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  children: [
                    _slider(
                      title: 'Display time',
                      value: '$_duration s',
                      slider: Slider(
                        min: 2,
                        max: 10,
                        divisions: 8,
                        value: _duration.toDouble(),
                        onChanged: (v) => setState(() => _duration = v.round()),
                        onChangeEnd: (v) => widget.store
                            .update(_s.copyWith(duration: v.round())),
                      ),
                    ),
                    _slider(
                      title: 'Size',
                      value: '${(_scale * 100).round()}%',
                      slider: Slider(
                        min: 0.8,
                        max: 1.25,
                        divisions: 9,
                        value: _scale,
                        onChanged: (v) => setState(() => _scale = v),
                        onChangeEnd: (v) =>
                            widget.store.update(_s.copyWith(scale: v)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    PlainRow(
                      title: 'Hide message text',
                      subtitle:
                          'Show only the app name, not what the message says.',
                      trailing: Switch(
                        value: _s.hideBody,
                        onChanged: (v) =>
                            widget.store.update(_s.copyWith(hideBody: v)),
                      ),
                      onTap: () => widget.store
                          .update(_s.copyWith(hideBody: !_s.hideBody)),
                    ),
                    PlainRow(
                      title: 'Charger events',
                      subtitle: 'Show the island when a charger is plugged in or removed.',
                      trailing: Switch(
                        value: _s.charging,
                        onChanged: (v) =>
                            widget.store.update(_s.copyWith(charging: v)),
                      ),
                      onTap: () => widget.store
                          .update(_s.copyWith(charging: !_s.charging)),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: PillButton(label: 'Preview', onPressed: _preview),
            ),
          ],
        ),
      ),
    );
  }
}
