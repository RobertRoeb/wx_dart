import 'dart:io';
import 'dart:typed_data';

/// Writes the file to the folder in the environment variable SPLINES_OUT.
Future<void> saveOutput(String name, Uint8List bytes) async {
  final folder = Platform.environment['SPLINES_OUT'];
  if (folder == null) return;
  File('$folder/$name').writeAsBytesSync(bytes);
}
