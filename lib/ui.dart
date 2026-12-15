import 'package:flutter/material.dart';

import 'native.dart';
import 'theme.dart';

enum PillTone { black, amber }

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.tone = PillTone.amber,
  });

  final String label;
  final VoidCallback? onPressed;
  final PillTone tone;

  @override
  Widget build(BuildContext context) {
    final dark = tone == PillTone.black;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: dark ? Pal.black : Pal.amber,
        foregroundColor: dark ? Pal.cream : Pal.black,
        minimumSize: const Size.fromHeight(58),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }
}

class OutlinePill extends StatelessWidget {
  const OutlinePill({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: Pal.cream,
        side: const BorderSide(color: Pal.line, width: 1.5),
        minimumSize: const Size.fromHeight(58),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }
}

class PlainRow extends StatelessWidget {
  const PlainRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.leading,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Pal.line)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 17),
        child: Row(
          children: [
            if (leading != null)
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: leading,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Typo.title),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(subtitle!, style: Typo.small),
                    ),
                ],
              ),
            ),
            if (value != null)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(value!, style: Typo.small),
              ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: trailing,
              ),
          ],
        ),
      ),
    );
  }
}

class Chevron extends StatelessWidget {
  const Chevron({super.key});

  @override
  Widget build(BuildContext context) =>
      const Icon(Icons.chevron_right, color: Pal.dim, size: 22);
}

class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.label,
    required this.url,
    this.ink = Pal.cream,
    this.soft = Pal.dim,
    this.line = Pal.line,
    this.accent = Pal.amber,
  });

  final String label;
  final String url;
  final Color ink;
  final Color soft;
  final Color line;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Native.openUrl(url),
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: line)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Typo.title.copyWith(color: ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    url,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Typo.small.copyWith(color: soft, fontSize: 12.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.arrow_outward, size: 20, color: accent),
          ],
        ),
      ),
    );
  }
}

class PageBar extends StatelessWidget {
  const PageBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 24, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: Pal.cream),
          ),
          const SizedBox(width: 4),
          Text(
            title,
            style: Typo.title.copyWith(fontSize: 21, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
