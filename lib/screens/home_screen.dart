import 'package:flutter/material.dart';

import '../content.dart';
import '../native.dart';
import '../paw_mark.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import 'about_screen.dart';
import 'apps_screen.dart';
import 'behavior_screen.dart';
import 'position_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final Store store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.store.refreshAccess();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.store.refreshAccess();
    }
  }

  Future<void> _preview() async {
    final shown = await Native.preview();
    if (!shown && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Allow display over other apps first.')),
      );
    }
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Widget _grant() => const Text(
        'Allow',
        style: TextStyle(
          color: Pal.amber,
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final s = widget.store.settings;
          final a = widget.store.access;
          final missing = (a.listener ? 0 : 1) + (a.overlay ? 0 : 1);
          final headline = missing == 2
              ? 'Two permissions\nto go.'
              : missing == 1
                  ? 'One permission\nto go.'
                  : s.enabled
                      ? 'Listening.'
                      : 'Paused.';
          final lead = missing > 0
              ? 'PawSD needs these before it can draw over your screen.'
              : s.enabled
                  ? 'New notifications will show up on the island.'
                  : 'The island is switched off. Turn it on under Controls.';
          final muted = s.muted.length;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(24, top + 20, 24, 28),
                  decoration: const BoxDecoration(
                    color: Pal.amber,
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(40)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const PawMark(size: 28, color: Pal.black),
                          const SizedBox(width: 10),
                          const Text(
                            'PawSD',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              color: Pal.black,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Version $appVersion',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: Pal.inkSoft,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 56),
                      Text(headline, style: Typo.display),
                      const SizedBox(height: 14),
                      Text(
                        lead,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.4,
                          color: Pal.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 28),
                      PillButton(
                        label: 'Preview',
                        tone: PillTone.black,
                        onPressed: _preview,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (missing > 0) ...[
                        const Text('Permissions', style: Typo.section),
                        const SizedBox(height: 4),
                        PlainRow(
                          title: 'Notification access',
                          subtitle: 'Lets PawSD read incoming notifications.',
                          value: a.listener ? 'On' : null,
                          trailing: a.listener ? null : _grant(),
                          onTap: a.listener
                              ? null
                              : Native.openListenerSettings,
                        ),
                        PlainRow(
                          title: 'Display over other apps',
                          subtitle: 'Lets PawSD draw the island on top.',
                          value: a.overlay ? 'On' : null,
                          trailing: a.overlay ? null : _grant(),
                          onTap: a.overlay ? null : Native.openOverlaySettings,
                        ),
                        if (!a.listener)
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Can\'t switch on notification access? On Android 13 and newer, open App info, tap the three dots and choose Allow restricted settings.',
                                  style: Typo.small,
                                ),
                                TextButton(
                                  onPressed: Native.openAppInfo,
                                  style: TextButton.styleFrom(
                                    foregroundColor: Pal.amber,
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 40),
                                    textStyle: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  child: const Text('Open App info'),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 28),
                      ],
                      const Text('Controls', style: Typo.section),
                      const SizedBox(height: 4),
                      PlainRow(
                        title: 'Island',
                        subtitle: 'Turn off to pause everything.',
                        trailing: Switch(
                          value: s.enabled,
                          onChanged: (v) => widget.store
                              .update(s.copyWith(enabled: v)),
                        ),
                        onTap: () =>
                            widget.store.update(s.copyWith(enabled: !s.enabled)),
                      ),
                      PlainRow(
                        title: 'Position',
                        value:
                            'x ${s.posX.toStringAsFixed(2)}   y ${s.posY.round()}',
                        trailing: const Chevron(),
                        onTap: () =>
                            _open(PositionScreen(store: widget.store)),
                      ),
                      PlainRow(
                        title: 'Behavior',
                        value:
                            '${s.duration} s   ${(s.scale * 100).round()}%',
                        trailing: const Chevron(),
                        onTap: () =>
                            _open(BehaviorScreen(store: widget.store)),
                      ),
                      PlainRow(
                        title: 'Apps',
                        value: muted == 0 ? 'All allowed' : '$muted muted',
                        trailing: const Chevron(),
                        onTap: () => _open(AppsScreen(store: widget.store)),
                      ),
                      PlainRow(
                        title: 'About',
                        value: appVersion,
                        trailing: const Chevron(),
                        onTap: () => _open(const AboutScreen()),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
