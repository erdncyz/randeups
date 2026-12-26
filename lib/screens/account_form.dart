import 'package:flutter/material.dart';

import '../ui/categories.dart';
import '../ui/kit.dart';

/// Hesap türü ve işletme bilgileri; kayıt, sosyal kurulum ve işletmeye geçiş
/// aynı alanları kullanır.
class AccountDetails {
  String type;
  String category;
  final name = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();

  AccountDetails({this.type = 'personal', this.category = 'hair'});

  bool get isBusiness => type == 'business';

  Map<String, dynamic> get business => isBusiness
      ? {
          'category': category,
          'phone': phone.text.trim(),
          'address': address.text.trim(),
        }
      : const {};

  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
  }
}

class AccountTypePicker extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const AccountTypePicker(
      {super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Column(children: [
        _TypeCard(
          icon: Icons.person_outline_rounded,
          title: context.t('Normal hesap', 'Personal account'),
          subtitle: context.t(
              'Kişilerden ve işletmelerden randevu al, onlar da senden alsın.',
              'Book people and businesses, and let people book you.'),
          selected: value == 'personal',
          onTap: () => onChanged('personal'),
        ),
        const SizedBox(height: 10),
        _TypeCard(
          icon: Icons.storefront_outlined,
          title: context.t('İşletme hesabı', 'Business account'),
          subtitle: context.t(
              'Hizmetlerini ve boş saatlerini yayınla, talepleri yönet.',
              'List services and open times, manage requests.'),
          selected: value == 'business',
          onTap: () => onChanged('business'),
        ),
      ]);
}

class _TypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  const _TypeCard(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.brandSoft : c.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
              color: selected ? c.link : c.border, width: selected ? 1.8 : 1.2),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Icon(icon, size: 26, color: selected ? c.link : c.textSecondary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: txt(16, 700, c.textPrimary)),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: txt(13.5, 500, c.textSecondary, height: 1.4)),
                    ]),
              ),
              const SizedBox(width: 10),
              Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  size: 22,
                  color: selected ? c.link : c.border),
            ]),
          ),
        ),
      ),
    );
  }
}

class AccountFields extends StatelessWidget {
  final AccountDetails details;
  final VoidCallback onChanged;
  const AccountFields(
      {super.key, required this.details, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final business = details.isBusiness;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AppField(
        controller: details.name,
        label: business
            ? context.t('İşletme adı', 'Business name')
            : context.t('Ad soyad', 'Full name'),
        icon: business
            ? Icons.storefront_outlined
            : Icons.person_outline_rounded,
        capitalization: TextCapitalization.words,
        autofill: business
            ? const [AutofillHints.organizationName]
            : const [AutofillHints.name],
        validator: (v) => v.trim().length < 2
            ? context.t('En az 2 karakter gir.', 'Enter at least 2 characters.')
            : null,
      ),
      if (business) ...[
        const SizedBox(height: 16),
        CategoryPicker(
            value: details.category,
            onChanged: (v) {
              details.category = v;
              onChanged();
            }),
        const SizedBox(height: 16),
        AppField(
          controller: details.phone,
          label: context.t('Telefon', 'Phone'),
          hint: '05xx xxx xx xx',
          icon: Icons.phone_outlined,
          keyboard: TextInputType.phone,
          autofill: const [AutofillHints.telephoneNumber],
          validator: (v) => v.replaceAll(RegExp(r'\D'), '').length < 10
              ? context.t('Geçerli bir telefon numarası gir.',
                  'Enter a valid phone number.')
              : null,
        ),
        const SizedBox(height: 16),
        AppField(
          controller: details.address,
          label: context.t('Adres (isteğe bağlı)', 'Address (optional)'),
          icon: Icons.place_outlined,
          capitalization: TextCapitalization.sentences,
          autofill: const [AutofillHints.fullStreetAddress],
        ),
      ],
    ]);
  }
}
