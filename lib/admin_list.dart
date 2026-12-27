import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'product.dart';
import 'services/admin_api.dart';

const _green = Color(0xFF0F3D2E);
const _sage = Color(0xFF52796F);
const _light = Color(0xFFCAD8C5);
const _bg = Color(0xFFF2F5EF);
const _danger = Color(0xFFB4533C);

class AdminList extends StatefulWidget {
  final String type;

  const AdminList(this.type, {super.key});

  @override
  State<AdminList> createState() => _AdminListState();
}

class _AdminListState extends State<AdminList> {
  List items = [];
  List products = []; // pour compter les produits par catégorie
  String search = '';
  bool loading = true;

  bool get isProduct => widget.type == 'products';

  String idOf(Map item) => '${item['id'] ?? item['_id']}';

  bool same(Object? a, Object? b) =>
      '$a'.trim().toLowerCase() == '$b'.trim().toLowerCase();

  @override
  void initState() {
    super.initState();
    run(() async {});
  }

  void message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> run(Future<void> Function() action) async {
    try {
      await action();
      final data = await send('GET', '/${widget.type}') as List;
      final related =
      isProduct ? [] : await send('GET', '/products') as List;
      if (mounted) {
        setState(() {
          items = data;
          products = related;
        });
      }
    } catch (e) {
      message('$e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<String?> pickImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 70,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return 'data:${file.mimeType ?? 'image/jpeg'};base64,${base64Encode(bytes)}';
  }

  // Style commun des pages et des formulaires
  ThemeData get pageTheme => Theme.of(context).copyWith(
    colorScheme: ColorScheme.fromSeed(seedColor: _green)
        .copyWith(primary: _green),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _bg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );

  Widget themed(Widget child) => Theme(data: pageTheme, child: child);

  // ---------------- AJOUTER / MODIFIER ----------------

  Future<String?> askCategoryName(BuildContext parent) {
    var name = '';
    return showDialog<String>(
      context: parent,
      builder: (d) => themed(AlertDialog(
        title: const Text('Nouvelle catégorie'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nom de la catégorie'),
          onChanged: (v) => name = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(d, name.trim()),
            child: const Text('Ajouter'),
          ),
        ],
      )),
    );
  }

  Future<void> edit([Map? item]) async {
    List<String> categoryNames = [];

    if (isProduct) {
      try {
        final data = await send('GET', '/categories') as List;
        categoryNames = data
            .map((c) => '${c['name']}')
            .where((n) => n.trim().isNotEmpty)
            .toSet()
            .toList();
      } catch (e) {
        message('Erreur lors du chargement des catégories : $e');
        return;
      }
    }

    if (!mounted) return;

    final labels = {
      'name': 'Nom',
      if (isProduct) ...{
        'price': 'Prix (DH)',
        'description': 'Description',
      }
    };

    final Map<String, String> values = {
      for (final key in labels.keys) key: '${item?[key] ?? ''}',
      if (isProduct) ...{
        'category': '${item?['category'] ?? ''}',
        'image': '${item?['image'] ?? ''}',
      }
    };

    final kind = isProduct ? 'un produit' : 'une catégorie';

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => themed(StatefulBuilder(
        builder: (c, refresh) => AlertDialog(
          title: Text(item == null ? 'Ajouter $kind' : 'Modifier $kind'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isProduct) ...[
                    if (values['image']!.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: photo(values['image']!,
                            width: 160, height: 160),
                      ),
                    TextButton.icon(
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Choisir une image'),
                      onPressed: () async {
                        final image = await pickImage();
                        if (image != null && c.mounted) {
                          refresh(() => values['image'] = image);
                        }
                      },
                    ),
                  ],
                  for (final f in labels.entries)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: TextFormField(
                        initialValue: values[f.key],
                        maxLines: f.key == 'description' ? 3 : 1,
                        keyboardType: f.key == 'price'
                            ? const TextInputType.numberWithOptions(
                            decimal: true)
                            : null,
                        decoration: InputDecoration(labelText: f.value),
                        onChanged: (v) => values[f.key] = v,
                      ),
                    ),
                  if (isProduct) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: categoryNames.contains(values['category'])
                          ? values['category']
                          : null,
                      isExpanded: true,
                      decoration:
                      const InputDecoration(labelText: 'Catégorie'),
                      items: [
                        for (final n in categoryNames)
                          DropdownMenuItem(value: n, child: Text(n)),
                      ],
                      onChanged: (v) {
                        if (v != null) refresh(() => values['category'] = v);
                      },
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter une catégorie'),
                      onPressed: () async {
                        final name = await askCategoryName(c);
                        if (name == null || name.isEmpty || !c.mounted) return;

                        final existing =
                        categoryNames.where((n) => same(n, name));
                        if (existing.isNotEmpty) {
                          refresh(
                                  () => values['category'] = existing.first);
                          return;
                        }

                        try {
                          await send('POST', '/categories', {'name': name});
                          if (!c.mounted) return;
                          refresh(() {
                            categoryNames.add(name);
                            values['category'] = name;
                          });
                          message('Catégorie ajoutée avec succès');
                        } catch (e) {
                          message('Erreur lors de l’ajout : $e');
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      )),
    );

    if (ok != true) return;

    final price =
    double.tryParse((values['price'] ?? '').replaceAll(',', '.'));

    if (values.values.any((v) => v.trim().isEmpty) ||
        (isProduct && (price == null || categoryNames.isEmpty))) {
      message('Champs vides, image manquante ou prix invalide');
      return;
    }

    final body = <String, dynamic>{
      ...values,
      if (isProduct) 'price': price,
    };

    await run(() => item == null
        ? send('POST', '/${widget.type}', body)
        : send('PUT', '/${widget.type}/${idOf(item)}', body));
  }

  // ---------------- SUPPRIMER ----------------

  Future<void> remove(Map item) async {
    var used = 0;

    if (!isProduct) {
      try {
        final list = await send('GET', '/products') as List;
        used = list.where((p) => same(p['category'], item['name'])).length;
      } catch (e) {
        message('Erreur lors de la vérification : $e');
        return;
      }
    }

    if (!mounted) return;

    final blocked = used > 0;

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => themed(AlertDialog(
        icon: Icon(
          blocked ? Icons.warning_amber_rounded : Icons.delete_outline,
          color: blocked ? Colors.orange : _danger,
          size: 44,
        ),
        title: Text(
            blocked ? 'Suppression impossible' : 'Supprimer ${item['name']} ?'),
        content: Text(blocked
            ? 'Cette catégorie est associée à $used produit(s).\n\n'
            'Veuillez d’abord modifier ou supprimer ces produits.'
            : 'Voulez-vous vraiment supprimer cet élément ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(blocked ? 'Compris' : 'Annuler'),
          ),
          if (!blocked)
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _danger),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Supprimer'),
            ),
        ],
      )),
    );

    if (ok == true) {
      await run(() => send('DELETE', '/${widget.type}/${idOf(item)}'));
    }
  }

  // ---------------- CARTES ----------------

  Widget deleteButton(Map item) => IconButton(
    tooltip: 'Supprimer',
    onPressed: () => remove(item),
    icon: const Icon(Icons.delete_outline, color: _danger),
  );

  Widget card(Map item, Widget child) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: InkWell(onTap: () => edit(item), child: child),
  );

  Widget productCard(Map item) => card(
    item,
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (_, box) => photo('${item['image']}',
                width: box.maxWidth, height: box.maxHeight),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${item['name']}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: _green),
              ),
              Text(
                '${item['category'] ?? ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: _sage),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item['price']} DH',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: _green,
                      ),
                    ),
                  ),
                  deleteButton(item),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget categoryCard(Map item) {
    final name = '${item['name']}';
    final count =
        products.where((p) => same(p['category'], item['name'])).length;

    return card(
      item,
      Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: _light,
                  child: Text(
                    name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _green,
                    ),
                  ),
                ),
                const Spacer(),
                deleteButton(item),
              ],
            ),
            const Spacer(),
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: _green,
              ),
            ),
            Text('$count produit(s)',
                style: const TextStyle(fontSize: 12, color: _sage)),
          ],
        ),
      ),
    );
  }

  // ---------------- PAGE ----------------

  @override
  Widget build(BuildContext context) {
    final visible = items.cast<Map>().where((item) {
      final text = '${item['name']} ${item['category'] ?? ''}';
      return text.toLowerCase().contains(search.trim().toLowerCase());
    }).toList();

    return themed(Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        title: Text(isProduct ? 'Gestion des produits' : 'Gestion des catégories'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        onPressed: edit,
        icon: const Icon(Icons.add),
        label: Text(isProduct ? 'Nouveau produit' : 'Nouvelle catégorie'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              // En-tête avec compteur et recherche
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _light,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${items.length} ${isProduct ? 'produit(s)' : 'catégorie(s)'}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _green,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Rechercher...',
                        prefixIcon: Icon(Icons.search),
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => search = v),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : visible.isEmpty
                    ? Center(
                  child: Text(
                    search.isEmpty
                        ? 'Rien ici pour le moment. Ajoutez un élément.'
                        : 'Aucun résultat pour « $search »',
                    style: const TextStyle(color: _sage),
                  ),
                )
                    : GridView.builder(
                  padding:
                  const EdgeInsets.fromLTRB(16, 0, 16, 90),
                  gridDelegate:
                  SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    mainAxisExtent: isProduct ? 280 : 170,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (_, i) => isProduct
                      ? productCard(visible[i])
                      : categoryCard(visible[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}