import 'dart:js_interop';
import 'dart:typed_data';

@JS('fetch')
external JSPromise<JSAny?> _fetch(String url, JSObject options);
@JS('Object.fromEntries')
external JSObject _object(JSArray<JSAny?> entries);

/// Sends the file to tool/serve.dart. Other web servers refuse it, the app
/// then only shows the curves.
Future<void> saveOutput(String name, Uint8List bytes) async {
  final options = _object([
    ['method'.toJS, 'POST'.toJS].toJS,
    ['body'.toJS, bytes.toJS].toJS,
  ].toJS);
  await _fetch('output/$name', options).toDart;
}
