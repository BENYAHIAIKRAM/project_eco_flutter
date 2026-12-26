
import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:mongo_dart/mongo_dart.dart';

Middleware corsMiddleware() {
  return (Handler innerHandler) {
    return (Request request) async {
      print('CORS MIDDLEWARE ACTIVE : ${request.method} ${request.url}');
      const corsHeaders = {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
        'Access-Control-Allow-Headers':
        'Origin, Content-Type, Accept, Authorization',
      };

      if (request.method == 'OPTIONS') {
        return Response(204, headers: corsHeaders);
      }

      final response = await innerHandler(request);

      return response.change(
        headers: {
          ...response.headers,
          ...corsHeaders,
        },
      );
    };
  };
}

Future<void> main() async {
  final db = await Db.create(
    'mongodb://127.0.0.1:27017/skincare_db',
  );

  await db.open();
  print('MongoDB connecte avec succes !');

  final products = db.collection('products');
  final categories = db.collection('categories');

  final router = Router();

  router.get('/products', (Request request) async {
    final data = await products.find().toList();

    return Response.ok(
      jsonEncode(data),
      headers: {'Content-Type': 'application/json'},
    );
  });

  router.get('/categories', (Request request) async {
    final data = await categories.find().toList();

    return Response.ok(
      jsonEncode(data),
      headers: {'Content-Type': 'application/json'},
    );
  });

  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsMiddleware())
      .addHandler(router);

  final server = await io.serve(
    handler,
    '0.0.0.0',
    8080,
  );

  print('API demarree sur le port ${server.port}');
}
