// Serves build/html on localhost and saves the images that the app sends:
//
//   dart tool/serve.dart <folder for the images> [port, default 8716]
//
// Ends after the last image, or after three minutes.

import 'dart:async';
import 'dart:io';

const names = ['points.ppm', 'curves.ppm', 'shapes.ppm'];
const types = {'html': 'text/html; charset=utf-8', 'js': 'text/javascript; charset=utf-8', 'css': 'text/css; charset=utf-8'};

Future<void> main(List<String> args) async {
  final port = args.length > 1 ? int.parse(args[1]) : 8716;
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  print('open http://localhost:$port/');
  Timer(const Duration(minutes: 3), () {
    print('no images after three minutes');
    exit(1);
  });
  await for (final request in server) {
    final name = request.uri.pathSegments.isEmpty ? '' : request.uri.pathSegments.last;
    final response = request.response;
    if (request.method == 'POST' && names.contains(name)) {
      final bytes = await request.fold(BytesBuilder(), (b, part) => b..add(part));
      File('${args[0]}/$name').writeAsBytesSync(bytes.takeBytes());
      await response.close();
      print('saved $name');
      if (name == names.last) exit(0);
      continue;
    }
    final file = File('build/html/${name.isEmpty ? 'index.html' : name}');
    if (request.uri.pathSegments.length <= 1 && file.existsSync()) {
      response.headers.set('Content-Type', types[file.path.split('.').last] ?? 'application/octet-stream');
      response.headers.set('Cache-Control', 'no-store');
      response.add(file.readAsBytesSync());
    } else {
      response.statusCode = 404;
    }
    await response.close();
  }
}
