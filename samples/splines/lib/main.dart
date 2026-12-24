// splines: draws the same curves with WxDC.drawSpline() in all three ports
// into a bitmap, to compare them with tool/compare.dart, see README.md.

import 'dart:typed_data';

import 'package:wx_dart/wx_dart.dart';

import 'cases.dart';
import 'output_io.dart' if (dart.library.js_interop) 'output_web.dart';

/// Draws all curves, black on white. With [withPoints] the control points
/// and the lines between them are drawn below the curves.
WxBitmap drawCurves({required bool withPoints}) {
  final dc = WxMemoryDC(imageWidth, imageHeight);
  dc.setPen(wxTRANSPARENT_PEN);
  dc.setBrush(wxWHITE_BRUSH);
  dc.drawRectangle(0, 0, imageWidth, imageHeight);
  for (int i = 0; i < splineCases.length; i++) {
    final test = splineCases[i];
    final x = i % columns * cellWidth, y = i ~/ columns * cellHeight;
    final points = [for (final p in test.points) WxPoint(x + p.$1, y + p.$2)];
    if (withPoints) {
      dc.setPen(WxPen(WxColour(200, 215, 235)));
      dc.drawLines(points);
      dc.setPen(wxTRANSPARENT_PEN);
      dc.setBrush(WxBrush(WxColour(220, 60, 40)));
      for (final p in points) {
        dc.drawCircle(p.x, p.y, 3);
      }
    }
    dc.setPen(WxPen(wxBLACK, width: test.width));
    dc.drawSpline(points);
  }
  return dc.getBitmap();
}

/// Draws the simple shapes, all with the same coordinates in their cells
WxBitmap drawShapes() {
  final dc = WxMemoryDC(shapesWidth, shapesHeight);
  dc.setPen(wxTRANSPARENT_PEN);
  dc.setBrush(wxWHITE_BRUSH);
  dc.drawRectangle(0, 0, shapesWidth, shapesHeight);
  for (int row = 0; row < shapes.length; row++) {
    for (int column = 0; column < shapeStyles.length; column++) {
      final (_, width, brush, scale) = shapeStyles[column];
      final x = (column * shapeCellWidth + 16) ~/ scale, y = (row * shapeCellHeight + 16) ~/ scale;
      final w = 40 ~/ scale, h = 28 ~/ scale, r = 14 ~/ scale;
      dc.setUserScale(scale.toDouble(), scale.toDouble());
      dc.setPen(width == 0 ? wxTRANSPARENT_PEN : WxPen(wxBLACK, width: width));
      dc.setBrush(brush ? wxBLACK_BRUSH : wxTRANSPARENT_BRUSH);
      switch (shapes[row]) {
        case 'drawLine horizontal':
          dc.drawLine(x, y, x + w, y);
        case 'drawLine vertical':
          dc.drawLine(x, y, x, y + h);
        case 'drawLine diagonal':
          dc.drawLine(x, y, x + w, y + h);
        case 'drawLines':
          dc.drawLines([WxPoint(x, y), WxPoint(x + w, y), WxPoint(x + w, y + h)]);
        case 'drawRectangle':
          dc.drawRectangle(x, y, w, h);
        case 'drawRoundedRectangle':
          dc.drawRoundedRectangle(x, y, w, h, 6 / scale);
        case 'drawPolygon':
          dc.drawPolygon([WxPoint(x, y), WxPoint(x + w, y), WxPoint(x + w, y + h), WxPoint(x, y + h)]);
        case 'drawCircle':
          dc.drawCircle(x + r, y + r, r);
        case 'drawEllipse':
          dc.drawEllipse(x, y, w, h);
        case 'drawPoint':
          dc.drawPoint(x, y);
        case 'drawArc':
          dc.drawArc(x + 2 * r, y + r, x + r, y, x + r, y + r);
        case 'drawArc, long way':
          dc.drawArc(x + r, y, x + 2 * r, y + r, x + r, y + r);
        case 'drawArc, full circle':
          dc.drawArc(x + r, y, x + r, y, x + r, y + r);
        case 'drawEllipticArc': // as wide as high: Native draws with an uneven pen otherwise
          dc.drawEllipticArc(x, y, h, h, 30, 200);
        case 'drawEllipticArc, start > end':
          dc.drawEllipticArc(x, y, h, h, 200, 30);
        case 'drawEllipticArc, full':
          dc.drawEllipticArc(x, y, h, h, 45, 45);
        case 'drawRectangle 2x2':
          dc.drawRectangle(x, y, 2 ~/ scale, 2 ~/ scale);
        case 'drawRectangle 2x30':
          dc.drawRectangle(x, y, 2 ~/ scale, h);
      }
    }
  }
  dc.setUserScale(1, 1);
  return dc.getBitmap();
}

/// The bitmap as a PPM file (binary RGB).
Future<Uint8List> toPpm(WxBitmap bitmap) async {
  await bitmap.waitUntilOk();
  final image = (await bitmap.convertToImage())!;
  final header = 'P6\n${image.getWidth()} ${image.getHeight()}\n255\n';
  return Uint8List.fromList([...header.codeUnits, ...image.getData()]);
}

class TestFrame extends WxFrame {
  TestFrame() : super(null, -1, 'splines', size: WxSize(imageWidth + 20, imageHeight + 40)) {
    _bitmap = drawCurves(withPoints: true);
    final panel = WxPanel(this, -1);
    panel.bindPaintEvent((_) {
      final dc = WxPaintDC(panel);
      dc.drawBitmap(_bitmap, 0, 0);
    });
    _save();
  }

  late final WxBitmap _bitmap;

  Future<void> _save() async {
    await saveOutput('points.ppm', await toPpm(_bitmap));
    await saveOutput('curves.ppm', await toPpm(drawCurves(withPoints: false)));
    await saveOutput('shapes.ppm', await toPpm(drawShapes()));
    print('splines: done');
  }
}

class TestApp extends WxApp {
  @override
  bool onInit() {
    TestFrame().show();
    return true;
  }
}

void main() {
  final TestApp app = TestApp();
  app.run();
  app.dispose();
}
