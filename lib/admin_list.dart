import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'product.dart';
import 'services/admin_api.dart';

class AdminList extends StatefulWidget {
  final String type; // products wla categories
  const AdminList(this.type, {super.key});
  @override
  State<AdminList> createState() => _AdminListState();
}

class _AdminListState extends State<AdminList> {
  List items = [];
  bool get isProduct => widget.type == 'products';
  String idOf(Map item) => '${item['id'] ?? item['_id']}';

  @override
  void initState() {
    super.initState();
    run(() async {});
  }

  void message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> run(Future<void> Function() action) async {
    try {
      await action();
      final data = await send('GET', '/${widget.type}');
      if (mounted) setState(() => items = data as List);
    } catch (e) {
      message('$e');
    }
  }

  // Ouvre les dossiers et convertit l'image en texte
  Future<String?> pickImage() async {
    final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 600, imageQuality: 70);
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return 'data:${file.mimeType ?? 'image/jpeg'};base64,${base64Encode(bytes)}';
  }

  Future<void> edit([Map? item]) async {
    final labels = {
      'name': 'Nom',
      if (isProduct) ...{
        'category': 'Catégorie',
        'price': 'Prix (DH)',
        'description': 'Description',
      }
    };
    final values = {
      for (final key in labels.keys) key: '${item?[key] ?? ''}',
      if (isProduct) 'image': '${item?['image'] ?? ''}',
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, refresh) => AlertDialog(
          title: Text(item == null ? 'Ajouter' : 'Modifier'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final f in labels.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                      initialValue: values[f.key],
                      decoration: InputDecoration(labelText: f.value),
                      onChanged: (v) => values[f.key] = v),
                ),
              if (isProduct) ...[
                if (values['image']!.isNotEmpty)
                  photo(values['image']!, width: 140, height: 140),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.image),
                  label: const Text('Choisir une image'),
                  onPressed: () async {
                    final image = await pickImage();
                    if (image != null && c.mounted) {
                      refresh(() => values['image'] = image);
                    }
                  },
                ),
              ],
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Annuler')),
            TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Enregistrer')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final price = double.tryParse((values['price'] ?? '').replaceAll(',', '.'));
    if (values.values.any((v) => v.trim().isEmpty) ||
        (isProduct && price == null)) {
      message('Champs vides, image manquante ou prix invalide');
      return;
    }
    final body = <String, dynamic>{...values, if (isProduct) 'price': price};
    await run(() => item == null
        ? send('POST', '/${widget.type}', body)
        : send('PUT', '/${widget.type}/${idOf(item)}', body));
  }

  Future<void> remove(Map item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Supprimer ${item['name']} ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true) {
      await run(() => send('DELETE', '/${widget.type}/${idOf(item)}'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isProduct ? 'Produits' : 'Catégories')),
      floatingActionButton: FloatingActionButton(
          onPressed: edit, child: const Icon(Icons.add)),
      body: ListView(children: [
        for (final item in items.cast<Map>())
          ListTile(
            leading: isProduct
                ? photo('${item['image']}', width: 50, height: 50)
                : null,
            title: Text('${item['name']}'),
            subtitle: isProduct ? Text('${item['price']} DH') : null,
            onTap: () => edit(item),
            trailing: IconButton(
                onPressed: () => remove(item), icon: const Icon(Icons.delete)),
          ),
      ]),
    );
  }
}