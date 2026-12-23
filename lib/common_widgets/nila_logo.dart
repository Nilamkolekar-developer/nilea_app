import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:jewellery_app/common_widgets/nila_logo_data.dart';

/// The flower and the name next to each other, without a background. It is
/// readable on light and dark colours.
class NilaLogo extends StatelessWidget {
  const NilaLogo({super.key, required this.height});

  static const _ratio = 764 / 288;
  static final _picture = base64Decode(nilaLogoData);

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.memory(
      _picture,
      width: height * _ratio,
      height: height,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      semanticLabel: 'Nila',
    );
  }
}