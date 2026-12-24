// Compares the images of the three ports, see README.md.
//
//   dart run tool/compare.dart <folder with native/, web/ and flutter/> [names of the folders]
//
// The images may be compressed (.ppm.gz), as in reference/. The first folder is the reference (default: native web flutter). Writes
// <name>.png and points_<name>.png, side_by_side.png (the ports next to each
// other) and diff_<name>.png (black: ink in both, red: only in <name>,
// blue: only in the reference), and prints the largest distances.

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../lib/cases.dart';

class Picture {
  Picture(this.width, this.height) : rgb = Uint8List(width * height * 3)..fillRange(0, width * height * 3, 255);
  Picture.ppm(File file)
      : this._(file.existsSync()
            ? file.readAsBytesSync()
            : Uint8List.fromList(gzip.decode(File('${file.path}.gz').readAsBytesSync())));
  Picture._(Uint8List bytes)
      : width = _header(bytes)[1],
        height = _header(bytes)[2],
        rgb = Uint8List.sublistView(bytes, _header(bytes)[0]);
  final int width, height;
  final Uint8List rgb;

  static List<int> _header(Uint8List b) {
    int lines = 0, i = 0;
    while (lines < 3) {
      if (b[i++] == 10) lines++;
    }
    final size = String.fromCharCodes(b.sublist(0, i)).split('\n')[1].split(' ');
    return [i, int.parse(size[0]), int.parse(size[1])];
  }

  double ink(int x, int y) => 255.0 - rgb[(y * width + x) * 3 + 1];

  void set(int x, int y, int r, int g, int b) {
    final i = (y * width + x) * 3;
    rgb[i] = r;
    rgb[i + 1] = g;
    rgb[i + 2] = b;
  }

  void paste(Picture p, int dx, int dy) {
    for (int y = 0; y < p.height; y++) {
      rgb.setRange(((y + dy) * width + dx) * 3, ((y + dy) * width + dx + p.width) * 3, p.rgb, y * p.width * 3);
    }
  }

  void savePng(String path) {
    final raw = BytesBuilder();
    for (int y = 0; y < height; y++) {
      raw.addByte(0);
      raw.add(Uint8List.sublistView(rgb, y * width * 3, (y + 1) * width * 3));
    }
    final out = BytesBuilder()..add([137, 80, 78, 71, 13, 10, 26, 10]);
    void chunk(String type, List<int> data) {
      final body = [...type.codeUnits, ...data];
      int crc = 0xffffffff;
      for (final b in body) {
        crc ^= b;
        for (int k = 0; k < 8; k++) {
          crc = crc & 1 == 1 ? (crc >> 1) ^ 0xedb88320 : crc >> 1;
        }
      }
      crc ^= 0xffffffff;
      out.add((ByteData(4)..setUint32(0, data.length)).buffer.asUint8List());
      out.add(body);
      out.add((ByteData(4)..setUint32(0, crc)).buffer.asUint8List());
    }

    chunk('IHDR', [
      ...(ByteData(8)..setUint32(0, width)..setUint32(4, height)).buffer.asUint8List(), 8, 2, 0, 0, 0,
    ]);
    chunk('IDAT', ZLibCodec().encode(raw.takeBytes()));
    chunk('IEND', []);
    File(path).writeAsBytesSync(out.takeBytes());
  }
}

typedef P = (double, double);

/// The inked pixels of cell [i]; antialiased pixels count from 1/3 ink on.
List<P> inked(Picture p, int i) {
  final x0 = i % columns * cellWidth, y0 = i ~/ columns * cellHeight;
  return [
    for (int y = 0; y < cellHeight; y++)
      for (int x = 0; x < cellWidth; x++)
        if (p.ink(x0 + x, y0 + y) >= 85) (x.toDouble(), y.toDouble()),
  ];
}

/// The largest distance of a point of [a] to the nearest one of [b], and
/// the other way round (Hausdorff distance).
double distance(List<P> a, List<P> b) {
  double oneWay(List<P> from, List<P> to) {
    double worst = 0;
    for (final p in from) {
      double best = double.infinity;
      for (final q in to) {
        final dx = p.$1 - q.$1, dy = p.$2 - q.$2;
        final d = dx * dx + dy * dy;
        if (d < best) {
          best = d;
          if (best <= worst) break;
        }
      }
      if (best > worst) worst = best;
    }
    return worst;
  }

  if (a.isEmpty || b.isEmpty) return a.isEmpty && b.isEmpty ? 0 : double.infinity;
  return sqrt(max(oneWay(a, b), oneWay(b, a)));
}

/// Centre of the ink of cell [i]
P centre(Picture p, int i) {
  final x0 = i % columns * cellWidth, y0 = i ~/ columns * cellHeight;
  double sum = 0, sx = 0, sy = 0;
  for (int y = 0; y < cellHeight; y++) {
    for (int x = 0; x < cellWidth; x++) {
      final ink = p.ink(x0 + x, y0 + y);
      sum += ink;
      sx += ink * x;
      sy += ink * y;
    }
  }
  return (sx / sum, sy / sum);
}

/// Left, top, right and bottom edge of the ink in a cell of the simple
/// shapes, null without ink. An edge pixel with half the ink counts half.
List<double>? edges(Picture p, int column, int row) {
  final x0 = column * shapeCellWidth, y0 = row * shapeCellHeight;
  final byColumn = List<double>.filled(shapeCellWidth, 0), byRow = List<double>.filled(shapeCellHeight, 0);
  for (int y = 0; y < shapeCellHeight; y++) {
    for (int x = 0; x < shapeCellWidth; x++) {
      final ink = p.ink(x0 + x, y0 + y) / 255;
      byColumn[x] = max(byColumn[x], ink);
      byRow[y] = max(byRow[y], ink);
    }
  }
  double first(List<double> l) {
    final i = l.indexWhere((v) => v > 0.03);
    return i + 1 - l[i];
  }

  double last(List<double> l) {
    final i = l.lastIndexWhere((v) => v > 0.03);
    return i + l[i];
  }

  if (!byColumn.any((v) => v > 0.03)) return null;
  return [first(byColumn), first(byRow), last(byColumn), last(byRow)];
}

/// Compares the simple shapes. Every edge should be where Native has it.
void compareShapes(String folder, List<String> names) {
  final pictures = {for (final n in names) n: Picture.ppm(File('$folder/$n/shapes.ppm'))};
  print('\nSimple shapes: shift of the left, top, right and bottom edge against ${names[0]};');
  print('ok: less than 0.25 pixels, or only the antialiased ends of thin lines');
  for (final n in names) {
    // four times as large, to see the pixels
    final p = pictures[n]!, big = Picture(shapesWidth * 4, shapesHeight * 4);
    for (int y = 0; y < big.height; y++) {
      for (int x = 0; x < big.width; x++) {
        final v = (255 - p.ink(x ~/ 4, y ~/ 4)).round();
        final r = (255 - pictures[names[0]]!.ink(x ~/ 4, y ~/ 4)).round();
        n == names[0] ? big.set(x, y, v, v, v) : big.set(x, y, r, min(v, r), v);
      }
    }
    big.savePng(n == names[0] ? '$folder/shapes_$n.png' : '$folder/diff_shapes_$n.png');
  }
  final wrong = {for (final n in names) n: 0};
  for (int row = 0; row < shapes.length; row++) {
    for (int column = 0; column < shapeStyles.length; column++) {
      final reference = edges(pictures[names[0]]!, column, row);
      final line = StringBuffer('${shapes[row]}, ${shapeStyles[column].$1}'.padRight(46));
      for (final n in names.skip(1)) {
        final e = edges(pictures[n]!, column, row);
        String text;
        if (e == null || reference == null) {
          text = e == null && reference == null ? 'ok (nothing drawn)' : 'only drawn in one port';
          if (e != reference) wrong[n] = wrong[n]! + 1;
        } else {
          final d = [for (int i = 0; i < 4; i++) e[i] - reference[i]];
          final ok = d.every((v) => v.abs() < 0.25);
          // The ends of thin lines and arcs fade out differently; a shift moves both edges.
          final faded = d.every((v) => v.abs() < 0.55) &&
              (d[0] + d[2]).abs() / 2 < 0.35 && (d[1] + d[3]).abs() / 2 < 0.35;
          if (!ok && !faded) wrong[n] = wrong[n]! + 1;
          text = ok ? 'ok' : '${d.map((v) => v.toStringAsFixed(1)).join('  ')}${faded ? ' ok' : ' WRONG'}';
        }
        line.write(text.padRight(30));
      }
      print(line);
    }
  }
  for (final n in names.skip(1)) {
    print('$n: ${wrong[n]} of ${shapes.length * shapeStyles.length} differ');
  }
}

void main(List<String> args) {
  final folder = args[0];
  final names = args.length > 1 ? args.sublist(1) : ['native', 'web', 'flutter'];
  final pictures = {for (final n in names) n: Picture.ppm(File('$folder/$n/curves.ppm'))};
  final withPoints = {for (final n in names) n: Picture.ppm(File('$folder/$n/points.ppm'))};
  for (final p in [...pictures.values, ...withPoints.values]) {
    if (p.width != imageWidth || p.height != imageHeight) throw 'wrong size ${p.width}x${p.height}';
  }
  final reference = pictures[names[0]]!;
  final row = Picture(names.length * (imageWidth + 10) - 10, imageHeight);
  for (int n = 0; n < names.length; n++) {
    pictures[names[n]]!.savePng('$folder/${names[n]}.png');
    withPoints[names[n]]!.savePng('$folder/points_${names[n]}.png');
    row.paste(withPoints[names[n]]!, n * (imageWidth + 10), 0);
  }
  row.savePng('$folder/side_by_side.png');

  print('Largest distance to ${names[0]} in pixels (shift of the centre of the ink)');
  print('${'curve'.padRight(26)}${names.skip(1).map((n) => n.padRight(24)).join()}');
  final cells = [for (int i = 0; i < splineCases.length; i++) inked(reference, i)];
  for (int i = 0; i < splineCases.length; i++) {
    final line = StringBuffer(splineCases[i].name.padRight(26));
    final c = centre(reference, i);
    for (final n in names.skip(1)) {
      final d = distance(cells[i], inked(pictures[n]!, i));
      final o = centre(pictures[n]!, i);
      line.write('${d.toStringAsFixed(1)} (${(o.$1 - c.$1).toStringAsFixed(2)}, ${(o.$2 - c.$2).toStringAsFixed(2)})'.padRight(24));
    }
    print(line);
  }
  for (final n in names.skip(1)) {
    final diff = Picture(imageWidth, imageHeight);
    final p = pictures[n]!;
    int most = 0;
    for (int y = 0; y < imageHeight; y++) {
      for (int x = 0; x < imageWidth; x++) {
        final a = reference.ink(x, y), b = p.ink(x, y);
        most = max(most, (a - b).abs().round());
        diff.set(x, y, (255 - a).round(), (255 - max(a, b)).round(), (255 - b).round());
      }
    }
    diff.savePng('$folder/diff_$n.png');
    print('$n: largest difference of a pixel $most of 255');
  }
  compareShapes(folder, names);
}
