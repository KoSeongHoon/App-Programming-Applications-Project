import 'dart:io';

/// Browser calls to api.neople.co.kr are blocked by CORS.
/// This local proxy forwards them and adds an allow-origin header.
Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8787);
  stdout.writeln('Neople CORS proxy on http://127.0.0.1:8787');

  await for (final request in server) {
    if (request.method == 'OPTIONS') {
      request.response
        ..statusCode = HttpStatus.noContent
        ..headers.set('Access-Control-Allow-Origin', '*')
        ..headers.set('Access-Control-Allow-Methods', 'GET, OPTIONS')
        ..headers.set('Access-Control-Allow-Headers', '*');
      await request.response.close();
      continue;
    }

    if (request.method != 'GET') {
      request.response
        ..statusCode = HttpStatus.methodNotAllowed
        ..headers.set('Access-Control-Allow-Origin', '*');
      await request.response.close();
      continue;
    }

    final isImage = request.uri.path.startsWith('/img-proxy/');
    final targetPath = isImage
        ? request.uri.path.substring('/img-proxy'.length)
        : request.uri.path;
    final target = Uri.https(
      isImage ? 'img-api.neople.co.kr' : 'api.neople.co.kr',
      targetPath,
      request.uri.queryParameters,
    );
    final client = HttpClient();
    try {
      final proxied = await client.getUrl(target);
      final response = await proxied.close();
      final bytes = await response.fold<List<int>>(
        <int>[],
        (previous, chunk) => previous..addAll(chunk),
      );
      request.response.statusCode = response.statusCode;
      request.response.headers.set('Access-Control-Allow-Origin', '*');
      final contentType = response.headers.contentType;
      if (contentType != null) {
        request.response.headers.contentType = contentType;
      }
      request.response.add(bytes);
      await request.response.close();
    } catch (error) {
      request.response
        ..statusCode = HttpStatus.badGateway
        ..headers.set('Access-Control-Allow-Origin', '*')
        ..write(error.toString());
      await request.response.close();
    } finally {
      client.close(force: true);
    }
  }
}
