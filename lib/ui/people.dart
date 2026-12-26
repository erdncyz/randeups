import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/session.dart';
import 'kit.dart';

/// Kişinin adı; yüklenirken "…", hesabı silinmişse bunu söyler.
String personName(BuildContext context, String id) {
  final session = context.read<Session>();
  return session.person(id)?.displayName ??
      (session.isGone(id)
          ? context.t('Silinmiş hesap', 'Deleted account')
          : '…');
}
