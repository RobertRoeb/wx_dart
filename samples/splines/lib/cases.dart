// The test curves, without wxDart so that tool/compare.dart can use them too.
// Every curve has its own cell of the bitmap; the points are relative to it.

import 'dart:math';

const int cellWidth = 225;
const int cellHeight = 175;
const int columns = 4;

class SplineCase {
  const SplineCase(this.name, this.width, this.points);
  final String name;
  final int width; // of the pen
  final List<(int, int)> points;
}

const List<(int, int)> _four = [(25, 145), (60, 25), (150, 150), (200, 30)];

final List<SplineCase> splineCases = [
  const SplineCase('2 points', 1, [(25, 145), (200, 30)]),
  const SplineCase('3 points', 1, [(25, 145), (112, 20), (200, 145)]),
  const SplineCase('4 points', 1, _four),
  const SplineCase('9 points, zigzag', 1,
      [(20, 140), (43, 30), (66, 140), (89, 30), (112, 140), (135, 30), (158, 140), (181, 30), (204, 140)]),
  SplineCase('40 points, sine', 1,
      [for (int i = 0; i < 40; i++) (15 + i * 5, (87 - 60 * sin(i * pi / 10)).round())]),
  SplineCase('closed octagon', 1,
      [for (int i = 0; i <= 8; i++) ((112 + 70 * cos(i * pi / 4)).round(), (87 + 70 * sin(i * pi / 4)).round())]),
  const SplineCase('closed square', 1, [(50, 25), (175, 25), (175, 150), (50, 150), (50, 25)]),
  const SplineCase('sharp spike', 1, [(25, 150), (105, 145), (112, 20), (119, 145), (200, 150)]),
  const SplineCase('there and back', 1, [(25, 90), (200, 90), (60, 90), (60, 30)]),
  const SplineCase('doubled first and last', 1,
      [(25, 145), (25, 145), (60, 25), (150, 150), (200, 30), (200, 30)]),
  const SplineCase('doubled inner point', 1, [(25, 145), (112, 20), (112, 20), (200, 145)]),
  const SplineCase('tripled inner point', 1, [(25, 145), (112, 20), (112, 20), (112, 20), (200, 145)]),
  const SplineCase('4 points, pen 2', 2, _four),
  const SplineCase('4 points, pen 3', 3, _four),
  const SplineCase('4 points, pen 10', 10, _four),
  const SplineCase('sharp spike, pen 6', 6, [(25, 150), (105, 145), (112, 20), (119, 145), (200, 150)]),
];

int get imageWidth => columns * cellWidth;
int get imageHeight => (splineCases.length + columns - 1) ~/ columns * cellHeight;

// The simple shapes: a row for every shape, a column for every pen and brush

const int shapeCellWidth = 76;
const int shapeCellHeight = 60;

const List<String> shapes = [
  'drawLine horizontal', 'drawLine vertical', 'drawLine diagonal', 'drawLines', 'drawRectangle',
  'drawRoundedRectangle', 'drawPolygon', 'drawCircle', 'drawEllipse', 'drawPoint',
  'drawArc', 'drawArc, long way', 'drawArc, full circle', 'drawEllipticArc', 'drawEllipticArc, start > end',
  'drawEllipticArc, full', 'drawRectangle 2x2', 'drawRectangle 2x30',
];

/// Name, width of the pen (0: none), with brush, user scale. With a scale of 2
/// the coordinates are half as large.
const List<(String, int, bool, int)> shapeStyles = [
  ('pen 1', 1, false, 1), ('pen 2', 2, false, 1), ('pen 3', 3, false, 1), ('pen 4', 4, false, 1),
  ('brush only', 0, true, 1), ('brush, pen 1', 1, true, 1), ('brush, pen 2', 2, true, 1),
  ('scale 2, pen 1', 1, false, 2), ('scale 2, pen 2', 2, false, 2), ('scale 2, brush, pen 1', 1, true, 2),
];

int get shapesWidth => shapeStyles.length * shapeCellWidth;
int get shapesHeight => shapes.length * shapeCellHeight;
