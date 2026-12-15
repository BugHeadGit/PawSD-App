import 'package:flutter/material.dart';

import '../content.dart';
import '../paw_mark.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.store});

  final Store store;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _controller = PageController();
  int _page = 0;

  bool get _last => _page == facts.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_last) {
      widget.store.update(widget.store.settings.copyWith(onboarded: true));
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Pal.amber,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(28, 24, 28, 0),
              child: Row(
                children: [
                  PawMark(size: 28, color: Pal.black),
                  SizedBox(width: 10),
                  Text(
                    'PawSD',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: Pal.black,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: facts.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _FactPage(index: i, fact: facts[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Row(
                children: [
                  for (var i = 0; i < facts.length; i++)
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        height: 4,
                        margin: EdgeInsets.only(
                          right: i == facts.length - 1 ? 0 : 6,
                        ),
                        decoration: BoxDecoration(
                          color: i <= _page ? Pal.black : Pal.inkFaint,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 20, 28, 24),
              child: PillButton(
                label: _last ? 'I understand' : 'Next',
                tone: PillTone.black,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactPage extends StatelessWidget {
  const _FactPage({required this.index, required this.fact});

  final int index;
  final Fact fact;

  Widget _links() {
    const line = Pal.inkFaint;
    switch (index) {
      case 1:
        return const Padding(
          padding: EdgeInsets.only(top: 28),
          child: LinkRow(
            label: 'Official repository',
            url: githubUrl,
            ink: Pal.black,
            soft: Pal.inkSoft,
            line: line,
            accent: Pal.black,
          ),
        );
      case 2:
        return const Padding(
          padding: EdgeInsets.only(top: 28),
          child: Column(
            children: [
              LinkRow(
                label: 'GitHub',
                url: githubUrl,
                ink: Pal.black,
                soft: Pal.inkSoft,
                line: line,
                accent: Pal.black,
              ),
              LinkRow(
                label: 'TikTok',
                url: tiktokUrl,
                ink: Pal.black,
                soft: Pal.inkSoft,
                line: line,
                accent: Pal.black,
              ),
            ],
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(fact.title, style: Typo.display.copyWith(fontSize: 52)),
              const SizedBox(height: 18),
              Text(
                fact.body,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.42,
                  color: Pal.inkSoft,
                ),
              ),
              _links(),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}
