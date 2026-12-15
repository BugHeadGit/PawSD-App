import 'package:flutter/material.dart';

import '../native.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';

class AppsScreen extends StatefulWidget {
  const AppsScreen({super.key, required this.store});

  final Store store;

  @override
  State<AppsScreen> createState() => _AppsScreenState();
}

class _AppsScreenState extends State<AppsScreen> {
  List<AppEntry>? _apps;
  String _query = '';

  @override
  void initState() {
    super.initState();
    Native.apps().then((list) {
      if (mounted) setState(() => _apps = list);
    });
  }

  void _toggle(String pkg, bool allowed) {
    final next = {...widget.store.settings.muted};
    if (allowed) {
      next.remove(pkg);
    } else {
      next.add(pkg);
    }
    widget.store.update(widget.store.settings.copyWith(muted: next));
  }

  @override
  Widget build(BuildContext context) {
    final apps = _apps;
    final needle = _query.trim().toLowerCase();
    final shown = apps == null
        ? const <AppEntry>[]
        : apps
            .where((a) =>
                needle.isEmpty ||
                a.label.toLowerCase().contains(needle) ||
                a.pkg.toLowerCase().contains(needle))
            .toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageBar(title: 'Apps'),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Turn an app off and its notifications will skip the island.',
                  style: Typo.body,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                cursorColor: Pal.amber,
                style: const TextStyle(color: Pal.cream, fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Search apps',
                  hintStyle: const TextStyle(color: Pal.dim),
                  prefixIcon: const Icon(Icons.search, color: Pal.dim),
                  filled: true,
                  fillColor: Pal.raised,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: apps == null
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Pal.amber,
                        strokeWidth: 3,
                      ),
                    )
                  : shown.isEmpty
                      ? const Center(
                          child: Text('No app matches that search.',
                              style: Typo.body),
                        )
                      : ListenableBuilder(
                          listenable: widget.store,
                          builder: (context, _) {
                            final muted = widget.store.settings.muted;
                            return ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(24, 0, 24, 24),
                              itemCount: shown.length,
                              itemBuilder: (context, i) {
                                final app = shown[i];
                                final allowed = !muted.contains(app.pkg);
                                return PlainRow(
                                  title: app.label,
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.memory(
                                      app.icon,
                                      width: 40,
                                      height: 40,
                                      gaplessPlayback: true,
                                    ),
                                  ),
                                  onTap: () => _toggle(app.pkg, !allowed),
                                  trailing: Switch(
                                    value: allowed,
                                    onChanged: (v) => _toggle(app.pkg, v),
                                  ),
                                );
                              },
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
