// Automatic FlutterFlow imports
// ignore_for_file: unused_import, unnecessary_new, use_super_parameters
// ignore_for_file: prefer_const_constructors

import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import 'package:flutter/material.dart';
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:painter/painter.dart';

class CustomPainter extends StatefulWidget {
  const CustomPainter({
    Key? key,
    this.width,
    this.height,
    this.thickness,
    this.backgroundColor,
    this.drawColor,
    this.onControllerCreated,
  }) : super(key: key);

  final double? width;
  final double? height;
  final double? thickness;
  final Color? backgroundColor;
  final Color? drawColor;
  final void Function(PainterController controller, Future<Uint8List?> Function() capture)? onControllerCreated;

  @override
  _CustomPainterState createState() => _CustomPainterState();
}

class _CustomPainterState extends State<CustomPainter> {
  late PainterController _controller;
  final GlobalKey _repaintKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller = _newController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onControllerCreated?.call(_controller, captureImage);
    });
  }

  PainterController _newController() {
    PainterController controller = PainterController();
    controller.thickness = widget.thickness ?? 5.0;
    controller.backgroundColor = widget.backgroundColor ?? Colors.white;
    return controller;
  }

  Future<Uint8List?> captureImage() async {
    try {
      final boundary = _repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 1.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: _repaintKey,
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Painter(_controller),
      ),
    );
  }
}
