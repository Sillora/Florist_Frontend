import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/bloom_theme.dart';
import '../../data/models/catalog.dart';
import '../../providers/owner_provider.dart';

class ProductFormPage extends StatefulWidget {
  final ProductModel? product;
  const ProductFormPage({super.key, this.product});
  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  late final _name = TextEditingController(text: widget.product?.name ?? '');
  late final _price = TextEditingController(text: widget.product?.basePrice.toString() ?? '');
  late final _stock = TextEditingController(text: widget.product?.stock.toString() ?? '');
  String? _cat; File? _photo; bool _busy = false;
  bool get isEdit => widget.product != null;

  @override
  Widget build(BuildContext context) {
    final o = context.watch<OwnerProvider>();
    _cat ??= widget.product?.categorySlug ?? (o.categories.isNotEmpty ? o.categories.first.slug : null);
    return Scaffold(backgroundColor: B.cream, body: SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
        child: Row(children: [
          GestureDetector(onTap: () => Navigator.pop(context),
            child: Container(width: 40, height: 40,
              decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle,
                border: Border.all(color: B.g100), boxShadow: B.shadow),
              child: const Icon(Icons.arrow_back, size: 16, color: B.dark))),
          const SizedBox(width: 16),
          Expanded(child: Text(isEdit ? 'Edit Koleksi' : 'Koleksi Baru', style: bSerif(size: 24, style: FontStyle.italic))),
        ])),
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(24, 16, 24, 24), children: [
        GestureDetector(onTap: () async {
          final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
          if (x != null) setState(() => _photo = File(x.path));
        }, child: Container(height: 208, width: double.infinity,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: B.g300, width: 2, style: BorderStyle.solid)),
          child: _photo != null ? ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(_photo!, fit: BoxFit.cover))
            : (isEdit && widget.product!.imageUrl != null)
              ? ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.network(widget.product!.imageUrl!, fit: BoxFit.cover))
              : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(width: 48, height: 48, decoration: const BoxDecoration(color: B.g100, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt_outlined, size: 20, color: B.g400)),
                  const SizedBox(height: 12),
                  Text('UPLOAD FOTO', style: bSans(size: 12, w: FontWeight.w700, color: B.dark, ls: 1.5)),
                  const SizedBox(height: 4),
                  Text('Rasio 4:5 Disarankan', style: bSans(size: 9, color: B.g400)),
                ]))),
        const SizedBox(height: 32),
        BloomField(label: 'Nama Buket', controller: _name, hint: 'Misal: Mawar Merah Premium'),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(child: BloomField(label: 'Harga (Rp)', controller: _price, number: true, hint: '150000')),
          const SizedBox(width: 24),
          Expanded(child: BloomField(label: 'Stok', controller: _stock, number: true, hint: '10')),
        ]),
        const SizedBox(height: 24),
        Text('KATEGORI', style: bSans(size: 10, w: FontWeight.w700, color: B.g500, ls: 1.5)),
        const SizedBox(height: 4),
        DropdownButtonHideUnderline(child: DropdownButton<String>(
          value: _cat, isExpanded: true, dropdownColor: Colors.white,
          style: bSans(size: 13, w: FontWeight.w600, color: B.dark),
          items: o.categories.map((c) => DropdownMenuItem(value: c.slug, child: Text(c.name))).toList(),
          onChanged: (v) => setState(() => _cat = v))),
        const Divider(color: B.g300),
        const SizedBox(height: 32),
        BloomButton(label: 'SIMPAN KE KATALOG', radius: 12, ls: 2,
          onTap: _busy ? null : _save),
      ])),
    ])));
  }

  Future<void> _save() async {
    final o = context.read<OwnerProvider>();
    if (_name.text.trim().isEmpty || _price.text.isEmpty || _cat == null) {
      bloomToast(context, 'Lengkapi nama, harga, dan kategori', error: true); return;
    }
    setState(() => _busy = true);
    try {
      if (isEdit) {
        await o.updateProduct(widget.product!.id, name: _name.text.trim(),
          price: int.tryParse(_price.text) ?? 0, photo: _photo);
      } else {
        await o.createProduct(name: _name.text.trim(), price: int.tryParse(_price.text) ?? 0,
          catSlug: _cat!, sku: 'SKU-${DateTime.now().millisecondsSinceEpoch}',
          stock: int.tryParse(_stock.text) ?? 0, photo: _photo);
      }
      if (mounted) { Navigator.pop(context); bloomToast(context, 'Produk berhasil disimpan!'); }
    } catch (e) { if (mounted) bloomToast(context, e.toString(), error: true); }
    finally { if (mounted) setState(() => _busy = false); }
  }
}