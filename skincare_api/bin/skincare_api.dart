import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:mongo_dart/mongo_dart.dart';

Middleware corsMiddleware() {
  return (Handler innerHandler) {
    return (Request request) async {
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
        headers: {...response.headers, ...corsHeaders},
      );
    };
  };
}

Future<void> main() async {
  final db = await Db.create('mongodb://127.0.0.1:27017/skincare_db');

  await db.open();
  print('MongoDB connecte avec succes !');

  final products = db.collection('products');
  final categories = db.collection('categories');
  final cart = db.collection('carts');
  final orders = db.collection('orders');
  final users = db.collection('users');
  final favorites = db.collection('favorites');
  final router = Router();

  // =========================
  // UTILISATEURS
  // =========================

  // Ajouter ou mettre à jour un utilisateur
  router.post('/users', (Request request) async {
    try {
      final body = jsonDecode(await request.readAsString());

      final uid = body['uid']?.toString();
      final name = body['name']?.toString();
      final email = body['email']?.toString();

      if (uid == null || uid.isEmpty || email == null || email.isEmpty) {
        return Response(400, body: 'UID et email obligatoires');
      }

      final existingUser = await users.findOne(where.eq('uid', uid));

      if (existingUser != null) {
        await users.updateOne(
          where.eq('uid', uid),
          modify
              .set('name', name ?? '')
              .set('email', email)
              .set('updatedAt', DateTime.now().toIso8601String()),
        );
      } else {
        await users.insertOne({
          'uid': uid,
          'name': name ?? '',
          'email': email,
          'phone': '',
          'address': '',
          'createdAt': DateTime.now().toIso8601String(),
        });
      }

      return Response.ok(
        jsonEncode({'message': 'Utilisateur enregistré avec succès'}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(body: 'Erreur utilisateur : $e');
    }
  });

  // Récupérer un utilisateur par son UID
  router.get('/users/<uid>', (Request request, String uid) async {
    try {
      final user = await users.findOne(where.eq('uid', uid));

      if (user == null) {
        return Response.notFound('Utilisateur introuvable');
      }

      return Response.ok(
        jsonEncode({
          'uid': user['uid'],
          'name': user['name'],
          'email': user['email'],
          'phone': user['phone'],
          'address': user['address'],
        }),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: 'Erreur lors de la récupération : $e',
      );
    }
  });

  // =========================
  // FAVORIS
  // =========================

  // Récupérer les favoris d'un utilisateur
  router.get('/favorites/<uid>', (Request request, String uid) async {
    try {
      final favoriteItems = await favorites.find(where.eq('uid', uid)).toList();

      final result = <Map<String, dynamic>>[];

      for (final item in favoriteItems) {
        final product = await products.findOne(
          where.eq('id', item['productId'].toString()),
        );

        if (product != null) {
          result.add(product);
        }
      }

      return Response.ok(
        jsonEncode(result),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: 'Erreur lors du chargement des favoris : $e',
      );
    }
  });

  // Ajouter un favori
  router.post('/favorites', (Request request) async {
    try {
      final body = jsonDecode(await request.readAsString());

      final uid = body['uid']?.toString();
      final productId = body['productId']?.toString();

      if (uid == null || uid.isEmpty ||
          productId == null || productId.isEmpty) {
        return Response(400, body: 'UID et productId obligatoires');
      }

      final product = await products.findOne(where.eq('id', productId));

      if (product == null) {
        return Response.notFound('Produit introuvable');
      }

      final existing = await favorites.findOne(
        where.eq('uid', uid).eq('productId', productId),
      );

      if (existing != null) {
        return Response.ok(
          jsonEncode({'message': 'Produit déjà dans les favoris'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      await favorites.insertOne({
        'uid': uid,
        'productId': productId,
        'createdAt': DateTime.now().toIso8601String(),
      });

      return Response.ok(
        jsonEncode({'message': 'Produit ajouté aux favoris'}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: 'Erreur lors de l’ajout aux favoris : $e',
      );
    }
  });

  // Supprimer un favori
  router.delete('/favorites/<uid>/<productId>',
          (Request request, String uid, String productId) async {
        try {
          await favorites.deleteOne(
            where.eq('uid', uid).eq('productId', productId),
          );

          return Response.ok(
            jsonEncode({'message': 'Favori supprimé'}),
            headers: {'Content-Type': 'application/json'},
          );
        } catch (e) {
          return Response.internalServerError(
            body: 'Erreur lors de la suppression : $e',
          );
        }
      });

  // =========================
  // PRODUITS
  // =========================

  router.get('/products', (Request request) async {
    final data = await products.find().toList();

    return Response.ok(
      jsonEncode(data),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // =========================
  // CATEGORIES
  // =========================

  router.get('/categories', (Request request) async {
    final data = await categories.find().toList();

    return Response.ok(
      jsonEncode(data),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // =========================
  // PANIER
  // =========================

  // Récupérer le panier d'un utilisateur
  router.get('/cart/<uid>', (Request request, String uid) async {
    try {
      final data = await cart.find(where.eq('uid', uid)).toList();

      return Response.ok(
        jsonEncode(data),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: 'Erreur lors du chargement du panier : $e',
      );
    }
  });

  // Ajouter un produit au panier
  router.post('/cart', (Request request) async {
    try {
      final body = jsonDecode(await request.readAsString());

      final uid = body['uid']?.toString();
      final productId = body['productId']?.toString();

      if (uid == null || uid.isEmpty ||
          productId == null || productId.isEmpty) {
        return Response(400, body: 'UID et productId obligatoires');
      }

      final product = await products.findOne(where.eq('id', productId));

      if (product == null) {
        return Response.notFound('Produit introuvable');
      }

      final existingItem = await cart.findOne(
        where.eq('uid', uid).eq('productId', productId),
      );

      if (existingItem != null) {
        await cart.updateOne(
          where.eq('uid', uid).eq('productId', productId),
          modify.inc('quantity', 1),
        );
      } else {
        await cart.insertOne({
          'uid': uid,
          'productId': productId,
          'name': product['name'],
          'price': product['price'],
          'image': product['image'],
          'quantity': 1,
        });
      }

      return Response.ok(
        jsonEncode({'message': 'Produit ajouté au panier'}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(body: 'Erreur lors de l’ajout : $e');
    }
  });

  // Modifier la quantité
  router.put('/cart/<uid>/<productId>',
          (Request request, String uid, String productId) async {
        try {
          final body = jsonDecode(await request.readAsString());
          final quantity = body['quantity'];

          if (quantity is! int || quantity < 1) {
            return Response(400, body: 'Quantité invalide');
          }

          final result = await cart.updateOne(
            where.eq('uid', uid).eq('productId', productId),
            modify.set('quantity', quantity),
          );

          if (result.nMatched == 0) {
            return Response.notFound('Produit absent du panier');
          }

          return Response.ok(
            jsonEncode({'message': 'Quantité modifiée'}),
            headers: {'Content-Type': 'application/json'},
          );
        } catch (e) {
          return Response.internalServerError(
            body: 'Erreur lors de la modification : $e',
          );
        }
      });

  // Supprimer un produit du panier
  router.delete('/cart/<uid>/<productId>',
          (Request request, String uid, String productId) async {
        try {
          final result = await cart.deleteOne(
            where.eq('uid', uid).eq('productId', productId),
          );

          if (result.nRemoved == 0) {
            return Response.notFound('Produit absent du panier');
          }

          return Response.ok(
            jsonEncode({'message': 'Produit supprimé du panier'}),
            headers: {'Content-Type': 'application/json'},
          );
        } catch (e) {
          return Response.internalServerError(
            body: 'Erreur lors de la suppression : $e',
          );
        }
      });

  // =========================
  // COMMANDES
  // =========================

  // Récupérer uniquement les commandes d'un utilisateur
  router.get('/orders/<uid>', (Request request, String uid) async {
    try {
      final data = await orders.find(where.eq('uid', uid)).toList();

      return Response.ok(
        jsonEncode(data),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: 'Erreur lors du chargement des commandes : $e',
      );
    }
  });

  // Valider une commande pour l'utilisateur connecté

  router.post('/orders', (Request request) async {
    try {
      final body = jsonDecode(await request.readAsString());

      final uid = body['uid']?.toString();
      final customerName = body['customerName']?.toString();
      final phone = body['phone']?.toString();
      final city = body['city']?.toString();
      final address = body['address']?.toString();
      final paymentMethod = body['paymentMethod']?.toString();

      // Vérifier les informations
      if (uid == null || uid.isEmpty ||
          customerName == null || customerName.isEmpty ||
          phone == null || phone.isEmpty ||
          city == null || city.isEmpty ||
          address == null || address.isEmpty) {
        return Response(
          400,
          body: 'Veuillez remplir toutes les informations de livraison',
        );
      }
// Vérifier le format du numéro marocain
      if (!RegExp(r'^0[5-7][0-9]{8}$').hasMatch(phone)) {
        return Response(
          400,
          body: 'Numéro de téléphone marocain invalide',
        );
      }
      // Vérifier le mode de paiement
      if (paymentMethod != 'cash_on_delivery') {
        return Response(
          400,
          body: 'Mode de paiement invalide',
        );
      }

      // Récupérer le panier
      final cartItems = await cart.find(
        where.eq('uid', uid),
      ).toList();

      if (cartItems.isEmpty) {
        return Response(400, body: 'Votre panier est vide');
      }

      // Copier les produits
      final orderItems = cartItems.map((item) {
        return <String, dynamic>{
          'productId': item['productId'],
          'name': item['name'],
          'price': item['price'],
          'image': item['image'],
          'quantity': item['quantity'],
        };
      }).toList();

      // Calculer le total
      final total = orderItems.fold<num>(
        0,
            (sum, item) =>
        sum + (item['price'] as num) * (item['quantity'] as num),
      );

      // Enregistrer la commande
      await orders.insertOne({
        'uid': uid,

        'customerName': customerName,
        'phone': phone,
        'city': city,
        'address': address,

        'items': orderItems,
        'total': total,

        'paymentMethod': 'cash_on_delivery',
        'paymentStatus': 'pending',

        'status': 'En attente',

        'createdAt': DateTime.now().toIso8601String(),
      });

      // Vider le panier
      await cart.deleteMany(
        where.eq('uid', uid),
      );

      return Response.ok(
        jsonEncode({
          'message': 'Commande validée avec succès',
          'total': total,
          'status': 'En attente',
          'paymentMethod': 'cash_on_delivery',
          'paymentStatus': 'pending',
        }),
        headers: {
          'Content-Type': 'application/json',
        },
      );

    } catch (e) {
      return Response.internalServerError(
        body: 'Erreur lors de la validation : $e',
      );
    }
  });

  // =========================
  // ADMIN : PRODUITS ET CATEGORIES
  // =========================

  for (final entry in {'products': products, 'categories': categories}.entries) {
    final path = entry.key;
    final collection = entry.value;

    // Chercher un document par son id
    Future<Map<String, dynamic>?> findById(String id) async {
      final all = await collection.find().toList();
      for (final doc in all) {
        if ('${doc['id'] ?? doc['_id']}' == id) return doc;
      }
      return null;
    }

    // Ajouter
    router.post('/$path', (Request request) async {
      final body = Map<String, dynamic>.from(
          jsonDecode(await request.readAsString()));
      body.remove('_id');
      body['id'] = DateTime.now().millisecondsSinceEpoch.toString();
      await collection.insertOne(body);
      return Response.ok('Ajout effectué');
    });

    // Modifier
    router.put('/$path/<id>', (Request request, String id) async {
      final doc = await findById(id);
      if (doc == null) return Response.notFound('Introuvable');

      final body = Map<String, dynamic>.from(
          jsonDecode(await request.readAsString()));
      body.remove('_id');
      body.remove('id');
      await collection.updateOne(where.eq('_id', doc['_id']), {'\$set': body});

      // Renommer aussi la catégorie dans les produits
      if (path == 'categories') {
        await products.updateMany(where.eq('category', doc['name']),
            modify.set('category', body['name']));
      }
      return Response.ok('Modification effectuée');
    });

    // Supprimer
    router.delete('/$path/<id>', (Request request, String id) async {
      final doc = await findById(id);
      if (doc == null) return Response.notFound('Introuvable');

      if (path == 'categories' &&
          await products.findOne(where.eq('category', doc['name'])) != null) {
        return Response(409, body: 'Cette catégorie contient des produits');
      }
      await collection.deleteOne(where.eq('_id', doc['_id']));
      return Response.ok('Suppression effectuée');
    });
  }
  // =========================
  // ADMIN : GESTION DES COMMANDES
  // =========================

  // Récupérer toutes les commandes
  router.get('/admin/orders', (Request request) async {
    try {
      final data = await orders.find().toList();

      final result = data.map((order) {
        return {
          'id': order['_id'].toHexString(),
          'uid': order['uid'],
          'items': order['items'],
          'total': order['total'],
          'status': order['status'],
          'createdAt': order['createdAt'],
        };
      }).toList();

      return Response.ok(
        jsonEncode(result),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: 'Erreur lors du chargement des commandes : $e',
      );
    }
  });

  // Modifier le statut d'une commande
  router.put('/admin/orders/<id>', (Request request, String id) async {
    try {
      final body = jsonDecode(await request.readAsString());
      final status = body['status']?.toString();

      const allowedStatuses = [
        'Confirmée',
        'En préparation',
        'Expédiée',
        'Livrée',
        'Annulée',
      ];

      if (status == null || !allowedStatuses.contains(status)) {
        return Response(400, body: 'Statut invalide');
      }

      final orderId = ObjectId.parse(id);

      final result = await orders.updateOne(
        where.id(orderId),
        modify.set('status', status),
      );

      if (result.nMatched == 0) {
        return Response.notFound('Commande introuvable');
      }

      return Response.ok(
        jsonEncode({'message': 'Statut modifié avec succès'}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: 'Erreur lors de la modification : $e',
      );
    }
  });

  // =========================
  // DEMARRAGE DU SERVEUR
  // =========================

  final handler = Pipeline().addMiddleware(corsMiddleware()).addHandler(router);

  final server = await io.serve(handler, '0.0.0.0', 8080);

  print('API demarree sur le port ${server.port}');
}


