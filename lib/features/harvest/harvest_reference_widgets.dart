import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'harvest_ui.dart';

/// Crop illustrations are separate from a grower's uploaded harvest photos.
class HarvestReferenceCropImage extends StatelessWidget {
  const HarvestReferenceCropImage({
    required this.crop,
    this.emoji = '🌱',
    this.size = 48,
    this.radius = 12,
    super.key,
  });

  final String crop;
  final String emoji;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final name = crop.toLowerCase();
    final asset = name.contains('tomato')
        ? 'assets/dashboard_tomato.png'
        : name.contains('cucumber')
            ? 'assets/dashboard_cucumber.png'
            : null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.square(
        dimension: size,
        child: asset == null
            ? ColoredBox(
                color: HarvestUi.greenLight,
                child: Center(
                  child: Text(emoji, style: TextStyle(fontSize: size * .52)),
                ),
              )
            : Image.asset(asset, fit: BoxFit.cover),
      ),
    );
  }
}

class HarvestReferenceBanner extends StatelessWidget {
  const HarvestReferenceBanner({
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          // Keep the original minimum height, but allow wrapped text and
          // larger accessibility text to increase the banner height.
          constraints: const BoxConstraints(minHeight: 86),
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/dashboard_greenhouse.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xEE075D13),
                  Color(0xB80D6D18),
                  Colors.transparent,
                ],
                stops: [0, .52, 1],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 16,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month_rounded,
                    color: Colors.white,
                    size: 33,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class HarvestReferencePhoto extends StatelessWidget {
  const HarvestReferencePhoto({
    this.url,
    this.bytes,
    this.width = 112,
    this.height = 80,
    super.key,
  });

  final String? url;
  final Uint8List? bytes;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    Widget fallback() => const ColoredBox(
          color: HarvestUi.greenLight,
          child: Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: HarvestUi.muted,
            ),
          ),
        );
    var imageBytes = bytes;
    final source = url;
    if (imageBytes == null && source != null && source.startsWith('data:')) {
      try {
        imageBytes = base64Decode(source.substring(source.indexOf(',') + 1));
      } on FormatException {
        imageBytes = null;
      }
    }
    final Widget image;
    if (imageBytes != null) {
      image = Image.memory(
        imageBytes,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback(),
      );
    } else if (source != null && !source.startsWith('data:')) {
      image = Image.network(
        source,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback(),
      );
    } else {
      image = fallback();
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(width: width, height: height, child: image),
    );
  }
}
