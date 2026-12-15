import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../native.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';

class PositionScreen extends StatefulWidget {
  const PositionScreen({super.key, required this.store});

  final Store store;

  @override
  State<PositionScreen> createState() => _PositionScreenState();
}

class _PositionScreenState extends State<PositionScreen> {
  static const _refWidth = 411.0;
  static const _pillW = 160.0;
  static const _pillH = 36.0;
  static const _maxY = 160.0;
  static const _defaultY = 12.0;

  late double _rawX = widget.store.settings.posX;
  late double _rawY = widget.store.settings.posY;
  bool _dragging = false;

  double get _x => _rawX.abs() < 0.04 ? 0 : _rawX;
  double get _y => _rawY.roundToDouble();

  void _commit() {
    widget.store.update(widget.store.settings.copyWith(posX: _x, posY: _y));
  }

  void _reset() {
    setState(() {
      _rawX = 0;
      _rawY = _defaultY;
    });
    _commit();
  }

  Future<void> _preview() async {
    final shown = await Native.preview();
    if (!shown && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Allow display over other apps first.')),
      );
    }
  }

  Widget _phone(double w, double h) {
    final k = w / _refWidth;
    final scale = widget.store.settings.scale;
    final pw = _pillW * scale * k;
    final ph = _pillH * scale * k;
    final free = (w - pw) / 2;
    final left = free * (1 + _x);
    final top = _y * k;
    final centred = _x == 0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) => setState(() => _dragging = true),
      onPanUpdate: (d) => setState(() {
        _rawX = (_rawX + (free > 0 ? d.delta.dx / free : 0))
            .clamp(-1.0, 1.0)
            .toDouble();
        _rawY = (_rawY + d.delta.dy / k).clamp(0.0, _maxY).toDouble();
      }),
      onPanEnd: (_) {
        setState(() => _dragging = false);
        _commit();
      },
      onPanCancel: () {
        setState(() => _dragging = false);
        _commit();
      },
      child: Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: Pal.raised,
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: Pal.line, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            children: [
              Positioned(
                left: w / 2 - 0.5,
                top: 0,
                bottom: 0,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 120),
                  opacity: _dragging && centred ? 1 : 0,
                  child: Container(width: 1, color: Pal.amber),
                ),
              ),
              Positioned(
                left: left,
                top: top,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: pw,
                  height: ph,
                  decoration: BoxDecoration(
                    color: Pal.black,
                    borderRadius: BorderRadius.circular(ph / 2),
                    border: Border.all(
                      color: _dragging ? Pal.amber : Pal.line,
                      width: 1.5,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: ph * 0.2,
                        top: ph * 0.2,
                        child: Container(
                          width: ph * 0.6,
                          height: ph * 0.6,
                          decoration: BoxDecoration(
                            color: Pal.cream,
                            borderRadius: BorderRadius.circular(ph * 0.16),
                          ),
                        ),
                      ),
                      Positioned(
                        right: ph * 0.38,
                        top: ph * 0.38,
                        child: Container(
                          width: ph * 0.24,
                          height: ph * 0.24,
                          decoration: const BoxDecoration(
                            color: Pal.amber,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _readout(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: Typo.small),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Pal.cream,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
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
            const PageBar(title: 'Position'),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Drag anywhere on the screen to move the island. It snaps to the middle.',
                  style: Typo.body,
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  var w = math.min(box.maxWidth - 80, 280.0);
                  var h = w * 2.05;
                  if (h > box.maxHeight) {
                    h = box.maxHeight;
                    w = h / 2.05;
                  }
                  return Center(child: _phone(w, h));
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                children: [
                  _readout('Horizontal', _x.toStringAsFixed(2)),
                  _readout('From top', '${_y.round()} dp'),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinePill(label: 'Reset', onPressed: _reset),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PillButton(label: 'Preview', onPressed: _preview),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
