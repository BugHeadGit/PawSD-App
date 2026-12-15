import 'package:flutter/material.dart';

import '../content.dart';
import '../paw_mark.dart';
import '../theme.dart';
import '../ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageBar(title: 'About'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                children: [
                  Row(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Pal.amber,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const PawMark(size: 46, color: Pal.cream),
                      ),
                      const SizedBox(width: 18),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PawSD',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                                color: Pal.cream,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'System Dynamic, version $appVersion',
                              style: Typo.small,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  for (final fact in facts) ...[
                    Text(fact.title, style: Typo.title),
                    const SizedBox(height: 4),
                    Text(fact.body, style: Typo.body),
                    const SizedBox(height: 22),
                  ],
                  const SizedBox(height: 6),
                  const Text('Developer', style: Typo.section),
                  const SizedBox(height: 4),
                  const LinkRow(label: 'GitHub', url: githubUrl),
                  const LinkRow(label: 'TikTok', url: tiktokUrl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
