// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/chat/chat.dart';
import 'package:fluffychat/pages/chat/pinned_message_bar.dart';
import 'package:fluffychat/utils/matrix_sdk_extensions/matrix_locals.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

class PinnedEvents extends StatelessWidget {
  final ChatController controller;

  const PinnedEvents(this.controller, {super.key});

  // The preview is the raw body with no sender prefix: Telegram's message line
  // takes `messageText` (or the caption), caps it at 150 chars and turns
  // newlines into spaces (ChatActivity.java:28956-28966), while the name line
  // above carries "Pinned message" (:28900). The 150-char cap is not replicated:
  // the 1-line ellipsis binds earlier at 14 dp on a phone.
  String _preview(BuildContext context, Event? event) =>
      event
          ?.calcLocalizedBodyFallback(
            MatrixLocals(L10n.of(context)),
            withSenderNamePrefix: false,
            hideReply: true,
          )
          .replaceAll('\n', ' ') ??
      L10n.of(context).loadingPleaseWait;

  void _openPinnedMessages(BuildContext context) =>
      context.push('/rooms/${controller.room.id}/pinned');

  @override
  Widget build(BuildContext context) {
    final pinnedEventIds = controller.room.pinnedEventIds;

    if (pinnedEventIds.isEmpty || controller.activeThreadId != null) {
      return const SizedBox.shrink();
    }

    return FutureBuilder<Event?>(
      future: controller.room.getEventById(pinnedEventIds.last),
      builder: (context, snapshot) {
        final event = snapshot.data;
        return PinnedMessageBar(
          leading: FutureBuilder<User?>(
            // Telegram's leading element is the avatar of the sender of the
            // pinned message, not a pin glyph.
            future: event?.fetchSenderUser(),
            initialData: event?.senderFromMemoryOrFallback,
            builder: (context, snapshot) {
              final user = snapshot.data ?? event?.senderFromMemoryOrFallback;
              return Avatar(
                mxContent: user?.avatarUrl,
                name: user?.calcDisplayname() ?? '',
                size: PinnedMessageBar.avatarSize,
              );
            },
          ),
          label: L10n.of(context).pinnedMessage,
          preview: _preview(context, event),
          pinCount: pinnedEventIds.length,
          onTap: () => _openPinnedMessages(context),
          onOpenPinList: () => _openPinnedMessages(context),
        );
      },
    );
  }
}
