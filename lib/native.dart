import 'dart:typed_data';

import 'package:flutter/services.dart';

class IslandSettings {
  const IslandSettings({
    required this.onboarded,
    required this.enabled,
    required this.posX,
    required this.posY,
    required this.duration,
    required this.scale,
    required this.hideBody,
    required this.charging,
    required this.muted,
  });

  final bool onboarded;
  final bool enabled;
  final double posX;
  final double posY;
  final int duration;
  final double scale;
  final bool hideBody;
  final bool charging;
  final Set<String> muted;

  factory IslandSettings.fromMap(Map<Object?, Object?> map) {
    return IslandSettings(
      onboarded: map['onboarded'] as bool? ?? false,
      enabled: map['enabled'] as bool? ?? true,
      posX: (map['posX'] as num?)?.toDouble() ?? 0,
      posY: (map['posY'] as num?)?.toDouble() ?? 12,
      duration: (map['duration'] as num?)?.toInt() ?? 5,
      scale: (map['scale'] as num?)?.toDouble() ?? 1,
      hideBody: map['hideBody'] as bool? ?? false,
      charging: map['charging'] as bool? ?? true,
      muted: ((map['muted'] as List?) ?? const []).map((e) => '$e').toSet(),
    );
  }

  Map<String, Object?> toMap() => {
        'onboarded': onboarded,
        'enabled': enabled,
        'posX': posX,
        'posY': posY,
        'duration': duration,
        'scale': scale,
        'hideBody': hideBody,
        'charging': charging,
        'muted': muted.toList(),
      };

  IslandSettings copyWith({
    bool? onboarded,
    bool? enabled,
    double? posX,
    double? posY,
    int? duration,
    double? scale,
    bool? hideBody,
    bool? charging,
    Set<String>? muted,
  }) {
    return IslandSettings(
      onboarded: onboarded ?? this.onboarded,
      enabled: enabled ?? this.enabled,
      posX: posX ?? this.posX,
      posY: posY ?? this.posY,
      duration: duration ?? this.duration,
      scale: scale ?? this.scale,
      hideBody: hideBody ?? this.hideBody,
      charging: charging ?? this.charging,
      muted: muted ?? this.muted,
    );
  }
}

class AccessState {
  const AccessState({required this.listener, required this.overlay});

  final bool listener;
  final bool overlay;
}

class AppEntry {
  const AppEntry({required this.pkg, required this.label, required this.icon});

  final String pkg;
  final String label;
  final Uint8List icon;
}

abstract final class Native {
  static const _channel = MethodChannel('pawsd/native');

  static Future<IslandSettings> settings() async {
    final raw = await _channel.invokeMapMethod<Object?, Object?>('settings');
    return IslandSettings.fromMap(raw ?? const {});
  }

  static Future<void> save(IslandSettings settings) =>
      _channel.invokeMethod<void>('save', settings.toMap());

  static Future<AccessState> access() async {
    final raw = await _channel.invokeMapMethod<String, Object?>('access');
    return AccessState(
      listener: raw?['listener'] == true,
      overlay: raw?['overlay'] == true,
    );
  }

  static Future<bool> preview() async =>
      await _channel.invokeMethod<bool>('preview') ?? false;

  static Future<void> openListenerSettings() =>
      _channel.invokeMethod<void>('openListener');

  static Future<void> openOverlaySettings() =>
      _channel.invokeMethod<void>('openOverlay');

  static Future<void> openAppInfo() => _channel.invokeMethod<void>('openAppInfo');

  static Future<void> openUrl(String url) =>
      _channel.invokeMethod<void>('openUrl', url);

  static Future<List<AppEntry>> apps() async {
    final raw =
        await _channel.invokeListMethod<Map<Object?, Object?>>('apps') ??
            const [];
    return raw
        .map((m) => AppEntry(
              pkg: m['pkg'] as String,
              label: m['label'] as String,
              icon: m['icon'] as Uint8List,
            ))
        .toList();
  }
}
