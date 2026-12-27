# Skin Care E-Commerce

## Présentation
Skin Care E-Commerce est une application e-commerce développée avec Flutter. Elle permet aux utilisateurs de consulter et d'acheter des produits de soins de la peau. L'administrateur peut gérer les produits, les catégories et les commandes.

## Technologies utilisées
- Frontend : Flutter, Dart
- Backend : Dart
- Base de données : MongoDB
- Authentification : Firebase Authentication
- Graphiques et statistiques : fl_chart
- Environnement de développement : Android Studio
- Gestion de versions : Git et GitHub

## Fonctionnalités

### Espace utilisateur
- Inscription et connexion
- Consultation et recherche de produits
- Gestion du panier et des favoris
- Création et suivi des commandes

### Espace administrateur
- Tableau de bord avec statistiques et graphiques
- Gestion des produits et des catégories
- Consultation et gestion des commandes

## Installation et exécution

### 1. Installer les dépendances
Depuis le dossier principal :

```bash
flutter pub get
```

### 2. Configurer Firebase et MongoDB
Configurer Firebase Authentication et l'URI de connexion MongoDB dans le backend.

### 3. Lancer le backend
Depuis le dossier `skincare_api` :

```bash
dart pub get
dart run
```

Le serveur démarre sur le port **8080**.

### 4. Lancer l'application Flutter
Depuis le dossier principal :

```bash
flutter run -d chrome
```

## Base de données
La base MongoDB `skincare_db` contient les collections suivantes :
- users
- products
- categories
- carts
- favorites
- orders

## Équipe
Projet réalisé en binôme par **Salma et Ikram**.