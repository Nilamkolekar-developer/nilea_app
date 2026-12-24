import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:jewellery_app/common_widgets/nila_logo_data.dart';

/// The round N and the name next to each other, without a background.
class NilaLogo extends StatelessWidget {
  const NilaLogo({super.key, required this.height, this.onDark = false});

  static const _ratio = 796 / 288;
  static final _light = base64Decode(nilaLogoLight);
  static final _dark = base64Decode(nilaLogoDark);

  final double height;

  /// True if the logo is on a dark colour, such as in the footer.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Image.memory(
      onDark ? _dark : _light,
      width: height * _ratio,
      height: height,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      semanticLabel: 'Nila Jewellery',
    );
  }
}