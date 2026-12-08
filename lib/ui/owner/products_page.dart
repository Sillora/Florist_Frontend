// lib/ui/owner/products_page.dart — GANTI SELURUH FILE

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/bloom_theme.dart';
import '../../data/models/catalog.dart';
import '../../providers/owner_provider.dart';
import 'product_form_page.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final o = context.watch<OwnerProvider>();
    final tabs = [('all', 'Semua'), ...o.categories.map((c) => (c.slug, c.name))];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('Koleksi', style: bSerif(size: 30, style: FontStyle.italic, ls: -1)),
            const Spacer(),
            GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProductFormPage())),
              child: Container(
                width: 40, height: 40,
                decoration: const BoxDecoration(color: B.dark, shape: BoxShape.circle),
                child: const Icon(Icons.add, size: 16, color: Colors.white),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          TextField(
            onChanged: o.setProductQuery,
            style: bSans(size: 11, w: FontWeight.w500, color: B.dark),
            decoration: InputDecoration(
              hintText: 'Cari koleksi buket...',
              isDense: true,
              hintStyle: bSans(size: 11, color: B.g400),
              prefixIcon: const Icon(Icons.search, size: 15, color: B.g400),
              enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: B.g300)),
              focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: B.dark, width: 2)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final t in tabs)
                  Padding(
                    padding: const EdgeInsets.only(right: 24),
                    child: GestureDetector(
                      onTap: () => o.setProductCat(t.$1),
                      child: Container(
                        padding: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: o.productCat == t.$1 ? B.dark : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Text(
                          t.$2,
                          style: bSans(
                            size: 12,
                            w: o.productCat == t.$1 ? FontWeight.w700 : FontWeight.w500,
                            color: o.productCat == t.$1 ? B.dark : B.g400,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: B.g200),
        ]),
      ),
      Expanded(
        child: RefreshIndicator(
          color: B.dark,
          onRefresh: o.refreshProducts,
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 110),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 32,
              childAspectRatio: 0.58,
            ),
            itemCount: o.products.length,
            itemBuilder: (_, i) => _ProductCard(p: o.products[i]),
          ),
        ),
      ),
    ]);
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel p;
  const _ProductCard({required this.p});

  @override
  Widget build(BuildContext context) {
    final o = context.read<OwnerProvider>();
    final low = p.stock <= 3;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Stack(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 176,
            width: double.infinity,
            child: p.imageUrl != null
                ? Image.network(p.imageUrl!, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _Placeholder())
                : const _Placeholder(),
          ),
        ),
        Positioned(
          left: 8,
          bottom: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text('STOK: ${p.stock}',
                style: bSans(size: 9, w: FontWeight.w700, color: low ? B.red500 : B.dark, ls: 0.8)),
          ),
        ),
      ]),
      const SizedBox(height: 10),
      Text(p.categoryName.toUpperCase(),
          style: bSans(size: 9, w: FontWeight.w700, color: B.g400, ls: 1.6)),
      const SizedBox(height: 4),
      Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: bSerif(size: 15, ls: -0.2)),
      const SizedBox(height: 4),
      Text(_rpLocal(p.basePrice), style: bSerif(size: 14, color: B.g800)),
      const Spacer(),
      Container(
        padding: const EdgeInsets.only(top: 8),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: B.g200))),
        child: Row(children: [
          GestureDetector(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ProductFormPage(product: p))),
            child: Text('EDIT',
                style: bSans(size: 10, w: FontWeight.w700, color: B.g500, ls: 1.2)),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () async {
              final ok = await showBloomConfirm(context,
                  title: 'Hapus Produk?', msg: 'Tindakan ini tidak dapat dibatalkan.');
              if (ok && context.mounted) {
                await o.deleteProduct(p.id);
                if (context.mounted) bloomToast(context, 'Produk dihapus');
              }
            },
            child: const Icon(Icons.delete_outline, size: 17, color: B.g400),
          ),
        ]),
      ),
    ]);
  }
}

// ✅ Class widget terpisah (bukan method) — ini memperbaiki error "_Ph isn't a class"
class _Placeholder extends StatelessWidget {
  const _Placeholder();
  @override
  Widget build(BuildContext context) => Container(
        color: B.g100,
        child: const Center(child: Icon(Icons.local_florist, size: 40, color: B.gray)),
      );
}

String _rpLocal(int n) =>
    'Rp ${n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';