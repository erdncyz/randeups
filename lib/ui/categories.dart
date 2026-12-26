import 'package:flutter/material.dart';

import 'kit.dart';

/// Kayıtta saklanan kimlik → görünen ad ve ikon.
const businessCategories = <String, (String, String, IconData)>{
  'hair': ('Kuaför ve berber', 'Hair & barber', Icons.content_cut_rounded),
  'beauty': ('Güzellik ve bakım', 'Beauty & care', Icons.spa_outlined),
  'health': (
    'Sağlık ve klinik',
    'Health & clinic',
    Icons.medical_services_outlined
  ),
  'fitness': ('Spor ve antrenman', 'Fitness', Icons.fitness_center_rounded),
  'consulting': ('Danışmanlık', 'Consulting', Icons.work_outline_rounded),
  'education': ('Eğitim ve özel ders', 'Education', Icons.school_outlined),
  'auto': ('Oto servis', 'Auto service', Icons.directions_car_outlined),
  'pet': ('Veteriner ve evcil', 'Vet & pets', Icons.pets_outlined),
  'other': ('Diğer', 'Other', Icons.storefront_outlined),
};

String categoryName(BuildContext context, String id) {
  final c = businessCategories[id] ?? businessCategories['other']!;
  return context.t(c.$1, c.$2);
}

IconData categoryIcon(String id) =>
    (businessCategories[id] ?? businessCategories['other']!).$3;

class CategoryPicker extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const CategoryPicker(
      {super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.t('Kategori', 'Category'),
              style: txt(13, 700, context.c.textSecondary)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final id in businessCategories.keys)
              PickChip(categoryName(context, id),
                  selected: id == value, onTap: () => onChanged(id)),
          ]),
        ],
      );
}
