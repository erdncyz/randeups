import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import '../ui/categories.dart';
import '../ui/kit.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _me = context.read<Session>().me;
  late final _name = TextEditingController(text: _me.displayName);
  late final _bio = TextEditingController(text: _me.bio);
  late final _phone = TextEditingController(text: _me.phone);
  late final _address = TextEditingController(text: _me.address);
  late final _links =
      TextEditingController(text: _me.socialMediaLinks.join('\n'));
  final _interest = TextEditingController();
  late final List<String> _interests = [..._me.interests];
  late String _category = _me.category.isEmpty ? 'other' : _me.category;
  bool _busy = false;
  bool _photoBusy = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    for (final t in [_name, _bio, _phone, _address, _links]) {
      t.addListener(_touch);
    }
  }

  void _touch() {
    if (!_dirty) setState(() => _dirty = true);
  }

  @override
  void dispose() {
    for (final t in [_name, _bio, _phone, _address, _links, _interest]) {
      t.dispose();
    }
    super.dispose();
  }

  Future<void> _photoAction(Future<void> Function() f) async {
    setState(() => _photoBusy = true);
    try {
      await f();
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  void _photoMenu() {
    final auth = context.read<Session>().auth;
    Future<void> pick(ImageSource source) => _photoAction(() async {
          final file = await ImagePicker().pickImage(
              source: source, maxWidth: 512, maxHeight: 512, imageQuality: 78);
          if (file != null) await auth.updateProfilePhoto(file);
        });
    showSheet<void>(context,
        title: context.t('Profil fotoğrafı', 'Profile photo'),
        builder: (sheet) => TileGroup(children: [
              AppTile(
                  icon: Icons.photo_library_outlined,
                  title: context.t('Galeriden seç', 'Choose from gallery'),
                  onTap: () {
                    Navigator.pop(sheet);
                    pick(ImageSource.gallery);
                  }),
              if (ImagePicker().supportsImageSource(ImageSource.camera))
                AppTile(
                    icon: Icons.photo_camera_outlined,
                    title: context.t('Fotoğraf çek', 'Take a photo'),
                    onTap: () {
                      Navigator.pop(sheet);
                      pick(ImageSource.camera);
                    }),
              if ((context.read<Session>().me.photoURL ?? '').isNotEmpty)
                AppTile(
                    icon: Icons.delete_outline_rounded,
                    danger: true,
                    title: context.t('Fotoğrafı kaldır', 'Remove photo'),
                    onTap: () {
                      Navigator.pop(sheet);
                      _photoAction(auth.removeProfilePhoto);
                    }),
            ]));
  }

  void _addInterest(String raw) {
    final v = raw.trim();
    _interest.clear();
    if (v.isEmpty ||
        _interests.length >= 12 ||
        _interests.any((i) => i.toLowerCase() == v.toLowerCase())) {
      return;
    }
    setState(() {
      _interests.add(v);
      _dirty = true;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    _addInterest(_interest.text);
    setState(() => _busy = true);
    try {
      await context.read<Session>().auth.updateProfile({
        'displayName': _name.text.trim(),
        'bio': _bio.text.trim(),
        'interests': _interests,
        'socialMediaLinks': _links.text
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        if (_me.isBusiness)
          'business': {
            'category': _category,
            'phone': _phone.text.trim(),
            'address': _address.text.trim(),
          },
      });
      if (!mounted) return;
      _dirty = false;
      context.toast(context.t('Profilin güncellendi.', 'Profile updated.'));
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        context.toastError(e);
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final me = context.watch<Session>().me;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (popped, _) async {
        if (popped || _busy) return;
        final leave = await confirm(context,
            title: context.t('Değişiklikler atılsın mı?', 'Discard changes?'),
            message: context.t('Kaydetmediğin değişiklikler kaybolur.',
                'Your unsaved changes will be lost.'),
            action: context.t('Değişiklikleri at', 'Discard'));
        if (leave && context.mounted) {
          setState(() => _dirty = false);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) Navigator.pop(context);
          });
        }
      },
      child: AppPage(
        title: context.t('Profili düzenle', 'Edit profile'),
        bottom: AppButton(context.t('Kaydet', 'Save'),
            loading: _busy, onPressed: _dirty ? _save : null),
        body: Form(
          key: _form,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Center(
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: _photoBusy ? null : _photoMenu,
                  child: Column(children: [
                    Stack(alignment: Alignment.center, children: [
                      Avatar(me, size: 96),
                      if (_photoBusy) const CircularProgressIndicator(),
                    ]),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(context.t('Fotoğrafı değiştir', 'Change photo'),
                          style: txt(14.5, 700, c.link)),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              AppField(
                  controller: _name,
                  label: me.isBusiness
                      ? context.t('İşletme adı', 'Business name')
                      : context.t('Ad soyad', 'Full name'),
                  capitalization: TextCapitalization.words,
                  validator: (v) => v.trim().length < 2
                      ? context.t('En az 2 karakter gir.',
                          'Enter at least 2 characters.')
                      : null),
              const SizedBox(height: 16),
              AppField(
                  controller: _bio,
                  label: context.t('Hakkında', 'About'),
                  maxLines: 3,
                  maxLength: 160,
                  capitalization: TextCapitalization.sentences),
              if (me.isBusiness) ...[
                const SizedBox(height: 8),
                CategoryPicker(
                    value: _category,
                    onChanged: (v) => setState(() {
                          _category = v;
                          _dirty = true;
                        })),
                const SizedBox(height: 16),
                AppField(
                    controller: _phone,
                    label: context.t('Telefon', 'Phone'),
                    keyboard: TextInputType.phone,
                    validator: (v) =>
                        v.replaceAll(RegExp(r'\D'), '').length < 10
                            ? context.t('Geçerli bir telefon numarası gir.',
                                'Enter a valid phone number.')
                            : null),
                const SizedBox(height: 16),
                AppField(
                    controller: _address,
                    label: context.t('Adres', 'Address'),
                    capitalization: TextCapitalization.sentences),
              ],
              const SizedBox(height: 16),
              AppField(
                  controller: _interest,
                  label: context.t('İlgi alanı ekle', 'Add an interest'),
                  hint: context.t('Yaz ve klavyeden onayla', 'Type and press done'),
                  action: TextInputAction.done,
                  capitalization: TextCapitalization.sentences,
                  onSubmitted: _addInterest),
              if (_interests.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final i in _interests)
                    InputChip(
                        label: Text(i, style: txt(14, 600, c.textPrimary)),
                        backgroundColor: c.surface,
                        side: BorderSide(color: c.border),
                        shape: const StadiumBorder(),
                        deleteIconColor: c.textSecondary,
                        deleteButtonTooltipMessage:
                            context.t('Kaldır', 'Remove'),
                        onDeleted: () => setState(() {
                              _interests.remove(i);
                              _dirty = true;
                            })),
                ]),
              ],
              const SizedBox(height: 16),
              AppField(
                  controller: _links,
                  label: context.t(
                      'Bağlantılar (her satıra bir tane)', 'Links (one per line)'),
                  hint: 'instagram.com/randeups',
                  keyboard: TextInputType.multiline,
                  maxLines: 3),
            ],
          ),
        ),
      ),
    );
  }
}
