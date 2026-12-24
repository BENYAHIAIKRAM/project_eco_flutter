import 'package:flutter/material.dart';

class Product {
  final String id, name, category, description, image;
  final double price;
  const Product(this.id, this.name, this.category, this.description,
      this.price, this.image);
}

// Données provisoires : Y les remplacera par MongoDB
const products = [
  Product('1', 'Kit nettoyant', 'Nettoyants', 'Routine pour nettoyer le visage.', 189, 'nettoyant'),
  Product('2', 'Gel lavant visage et corps', 'Nettoyants', 'Nettoie en douceur.', 145, 'nettoyant1'),
  Product('3', 'Nettoyant moussant', 'Nettoyants', 'Mousse pour le visage.', 119, 'nettoyant2'),
  Product('4', 'Gel visage rafraîchissant', 'Nettoyants', 'Sensation de fraîcheur.', 85, 'nettoyant3'),
  Product('5', 'Gel nettoyant doux', 'Nettoyants', 'Pour un usage quotidien.', 89, 'nettoyant4'),
  Product('6', 'Lotion nettoyante', 'Nettoyants', 'Texture douce et légère.', 110, 'nettoyant5'),
  Product('7', 'Crème hydratante rose', 'Crèmes', 'Hydrate et adoucit.', 129, 'creme'),
  Product('8', 'Crème confort', 'Crèmes', 'Texture riche et onctueuse.', 149, 'creme2'),
  Product('9', 'Crème visage', 'Crèmes', 'Soin quotidien du visage.', 199, 'creme3'),
  Product('10', 'Crème légère', 'Crèmes', 'Pénètre facilement.', 99, 'creme4'),
  Product('11', 'Crème de nuit', 'Crèmes', 'Nourrit la peau la nuit.', 169, 'creme5'),
  Product('12', 'Sérum éclat', 'Sérums', 'Apporte de l’éclat.', 179, 'serum'),
  Product('13', 'Sérum niacinamide', 'Sérums', 'Aide à unifier le teint.', 159, 'serum2'),
  Product('14', 'Sérum rose', 'Sérums', 'Hydratation et douceur.', 149, 'serum3'),
  Product('15', 'Sérum anti-âge', 'Sérums', 'Soin des premiers signes de l’âge.', 219, 'serum5'),
  Product('16', 'Solution exfoliante', 'Sérums', 'À utiliser selon la notice.', 139, 'serum6'),
  Product('17', 'Lait solaire SPF 50+', 'Solaires', 'Protège contre les UV.', 159, 'solaire'),
  Product('18', 'Crème solaire teintée', 'Solaires', 'Protection et teint frais.', 165, 'solaire3'),
  Product('19', 'Écran solaire quotidien', 'Solaires', 'Protection de tous les jours.', 139, 'solaire4'),
  Product('20', 'Fluide solaire SPF 50', 'Solaires', 'Texture légère.', 149, 'solaire5'),
  Product('21', 'Écran solaire SPF 50+', 'Solaires', 'Haute protection.', 155, 'solaire6'),
];

// Panier en mémoire : produit -> quantité
final cart = ValueNotifier<Map<Product, int>>({});

void changeQty(Product p, int delta) {
  final next = Map<Product, int>.of(cart.value);
  final q = (next[p] ?? 0) + delta;
  q > 0 ? next[p] = q : next.remove(p);
  cart.value = next;
}

Widget photo(String name, {double? width, double? height}) => Image.asset(
  'assets/images/$name.jpg',
  width: width,
  height: height,
  fit: BoxFit.cover,
  errorBuilder: (_, __, ___) => SizedBox(
      width: width, height: height, child: const Icon(Icons.spa)),
);