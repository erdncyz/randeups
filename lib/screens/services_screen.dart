import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/user_model.dart';
import '../providers/session.dart';
import '../ui/kit.dart';
import 'create_appointment_screen.dart' show ServiceRow;

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  Future<void> _edit(BuildContext context, [ServiceModel? service]) async {
    final session = context.read<Session>();
    final result = await showSheet<(ServiceModel, bool)>(context,
        title: service == null
            ? context.t('Hizmet ekle', 'Add service')
            : context.t('Hizmeti düzenle', 'Edit service'),
        builder: (_) => _ServiceForm(service: service));
    if (result == null) return;
    final (value, remove) = result;
    final list = [...session.me.services];
    final i = list.indexWhere((s) => s.id == value.id);
    if (remove) {
      list.removeWhere((s) => s.id == value.id);
    } else if (i < 0) {
      list.add(value);
    } else {
      list[i] = value;
    }
    try {
      await session.auth.updateServices(list);
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = context.watch<Session>().me.services;
    return AppPage(
      title: context.t('Hizmetler', 'Services'),
      bottom: services.isEmpty
          ? null
          : AppButton(context.t('Hizmet ekle', 'Add service'),
              icon: Icons.add_rounded, onPressed: () => _edit(context)),
      body: services.isEmpty
          ? EmptyView(
              icon: Icons.list_alt_rounded,
              title: context.t('İlk hizmetini ekle', 'Add your first service'),
              message: context.t(
                  'Müşterilerin süreyi ve fiyatı görüp doğrudan randevu alır.',
                  'Customers see the duration and price, then book directly.'),
              action: context.t('Hizmet ekle', 'Add service'),
              onAction: () => _edit(context))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                for (final s in services)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ServiceRow(s,
                        trailing: Icon(Icons.edit_outlined,
                            size: 19, color: context.c.textTertiary),
                        onTap: () => _edit(context, s)),
                  ),
              ],
            ),
    );
  }
}

class _ServiceForm extends StatefulWidget {
  final ServiceModel? service;
  const _ServiceForm({this.service});
  @override
  State<_ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<_ServiceForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.service?.name);
  late final _price = TextEditingController(
      text: widget.service == null
          ? ''
          : widget.service!.price.toString().replaceFirst(RegExp(r'\.0$'), ''));
  late int _minutes = widget.service?.durationMinutes ?? 30;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  num? get _parsedPrice => _price.text.trim().isEmpty
      ? 0
      : num.tryParse(_price.text.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) => Form(
        key: _form,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AppField(
              controller: _name,
              label: context.t('Hizmet adı', 'Service name'),
              hint: context.t('Örn. Saç kesimi', 'e.g. Haircut'),
              maxLength: 50,
              capitalization: TextCapitalization.sentences,
              validator: (v) => v.trim().isEmpty
                  ? context.t('Hizmetin adını yaz.', 'Enter a name.')
                  : null),
          Text(context.t('Süre', 'Duration'),
              style: txt(13, 700, context.c.textSecondary)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final m in {15, 30, 45, 60, 90, 120, _minutes}.toList()..sort())
              PickChip(fmtDuration(context, m),
                  selected: m == _minutes,
                  onTap: () => setState(() => _minutes = m)),
          ]),
          const SizedBox(height: 16),
          AppField(
              controller: _price,
              label: context.t('Fiyat (₺)', 'Price (₺)'),
              hint: context.t('Ücretsizse boş bırak', 'Leave empty if free'),
              keyboard: const TextInputType.numberWithOptions(decimal: true),
              action: TextInputAction.done,
              formatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                LengthLimitingTextInputFormatter(9),
              ],
              validator: (_) => _parsedPrice == null
                  ? context.t('Geçerli bir fiyat gir.', 'Enter a valid price.')
                  : null),
          const SizedBox(height: 24),
          AppButton(context.t('Kaydet', 'Save'), onPressed: () {
            if (!_form.currentState!.validate()) return;
            Navigator.pop(context, (
              ServiceModel(
                  id: widget.service?.id ?? const Uuid().v4(),
                  name: _name.text.trim(),
                  durationMinutes: _minutes,
                  price: _parsedPrice!),
              false
            ));
          }),
          if (widget.service != null) ...[
            const SizedBox(height: 10),
            AppButton(context.t('Hizmeti sil', 'Delete service'),
                kind: ButtonKind.danger,
                onPressed: () =>
                    Navigator.pop(context, (widget.service!, true))),
          ],
        ]),
      );
}
