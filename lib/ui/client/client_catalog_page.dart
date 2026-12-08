import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/palettes.dart';
import '../../providers/catalog_provider.dart';
import '../shared/violet_widgets.dart';
import 'client_home_page.dart' show ProductCard;

class ClientCatalogPage extends StatelessWidget {
  const ClientCatalogPage({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final cat = context.watch<CatalogProvider>();
    final chips = [('all', 'Semua'), ...cat.categories.map((c) => (c.slug, c.name)), ('fav', 'Favorit')];
    final list = cat.visible;
    return Column(children: [
      VHeader(wm: Icons.local_florist, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Katalog Bunga', style: AppTheme.disp(size: 26, color: p.hdrInk)),
        const SizedBox(height: 4),
        Text('${list.length} produk ditampilkan · semua dirangkai segar oleh Florist',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.v300)),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 0), child: Column(children: [
        Row(children: [
          Expanded(child: VSearch(hint: 'Cari produk bunga...', value: cat.query, onChanged: cat.setQuery)),
          const SizedBox(width: 9),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.line), boxShadow: p.shadow),
            child: DropdownButtonHideUnderline(child: DropdownButton<String>(value: cat.sort, dropdownColor: p.card,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.ink),
              icon: Icon(Icons.expand_more, size: 16, color: p.muted),
              items: const [DropdownMenuItem(value: 'pop', child: Text('Terpopuler')),
                DropdownMenuItem(value: 'low', child: Text('Harga terendah')),
                DropdownMenuItem(value: 'high', child: Text('Harga tertinggi')),
                DropdownMenuItem(value: 'rate', child: Text('Rating tertinggi'))],
              onChanged: (v) => cat.setSort(v ?? 'pop')))),
        ]),
        const SizedBox(height: 11),
        SizedBox(height: 40, child: ListView.separated(scrollDirection: Axis.horizontal,
          itemCount: chips.length, separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final (k, l) = chips[i];
            final n = k == 'all' ? cat.products.length : k == 'fav' ? cat.favorites.length
                : cat.products.where((x) => x.categorySlug == k).length;
            return VFilterChip(label: l, count: n, on: cat.filter == k, onTap: () => cat.setFilter(k));
          })),
      ])),
      Expanded(child: RefreshIndicator(color: p.v600, onRefresh: cat.fetch,
        child: list.isEmpty
          ? ListView(padding: const EdgeInsets.all(16), children: [VEmpty(icon: Icons.local_florist_outlined,
              title: 'Belum ada produk di sini',
              msg: cat.filter == 'fav' ? 'Ketuk ikon hati pada produk untuk menyimpannya sebagai favorit.' : 'Coba ubah kata kunci atau kategori.',
              action: 'Lihat Semua Produk', onAction: () => cat.setFilter('all'))])
          : GridView.builder(padding: const EdgeInsets.fromLTRB(16, 8, 16, 64),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2,
                crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: .78),
              itemCount: list.length, itemBuilder: (_, i) => ProductCard(p: list[i])))),
    ]);
  }
}