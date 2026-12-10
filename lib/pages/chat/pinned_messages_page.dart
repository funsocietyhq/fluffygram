// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/date_time_extension.dart';
import 'package:fluffychat/utils/matrix_sdk_extensions/matrix_locals.dart';
import 'package:fluffychat/widgets/adaptive_dialogs/show_ok_cancel_alert_dialog.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/future_loading_dialog.dart';
import 'package:fluffychat/widgets/layouts/max_width_body.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

/// The full-screen list of a room's pinned messages: one row per pin, a row
/// tap goes to `/rooms/<id>?event=<eventId>` and the chat screen scrolls to
/// and highlights the message, and the trailing button unpins it.
/// Telegram's counterpart is a `ChatActivity` with `chatMode = MODE_PINNED`
/// (ChatActivity.java:11741, `MODE_PINNED = 2` at :684).
class PinnedMessagesPage extends StatefulWidget {
  final String roomId;

  const PinnedMessagesPage({required this.roomId, super.key});

  @override
  PinnedMessagesController createState() => PinnedMessagesController();
}

class PinnedMessagesController extends State<PinnedMessagesPage> {
  Room? get room =>
      Matrix.of(context).client.getRoomById(RoomId(widget.roomId));

  late final Future<List<Event?>> _events = Future.wait(
    room!.pinnedEventIds.map((id) => room!.getEventById(id)),
  );

  Future<void> _unpin(Event event) async {
    final response = await showOkCancelAlertDialog(
      context: context,
      title: L10n.of(context).unpin,
      message: L10n.of(context).confirmEventUnpin,
      okLabel: L10n.of(context).unpin,
      cancelLabel: L10n.of(context).cancel,
    );
    if (!mounted) return;
    if (response == OkCancelResult.ok) {
      final events = room!.pinnedEventIds
        ..removeWhere((oldEvent) => oldEvent == event.eventId);
      showFutureLoadingDialog(
        context: context,
        future: () => room!.setPinnedEvents(events),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final room = this.room;

    return Scaffold(
      appBar: AppBar(
        leading: const Center(child: BackButton()),
        title: Text(l10n.pinnedMessage),
      ),
      body: MaxWidthBody(
        withScrolling: false,
        child: room == null
            ? Center(child: Text(l10n.oopsSomethingWentWrong))
            : FutureBuilder<List<Event?>>(
                future: _events,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final events = (snapshot.data ?? const <Event?>[])
                      .whereType<Event>()
                      .toList();
                  if (events.isEmpty) {
                    return Center(child: Text(l10n.pinnedMessage));
                  }
                  final canPin = room.canSendEvent(EventTypes.RoomPinnedEvents);
                  return ListView.separated(
                    itemCount: events.length,
                    separatorBuilder: (context, _) => Divider(
                      color: Theme.of(context).dividerColor,
                      height: 1,
                    ),
                    itemBuilder: (context, index) {
                      final event = events[index];
                      final sender = event.senderFromMemoryOrFallback;
                      final displayname = sender.calcDisplayname(
                        i18n: MatrixLocals(l10n),
                      );
                      return ListTile(
                        title: Row(
                          children: [
                            Avatar(
                              mxContent: sender.avatarUrl,
                              name: displayname,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(displayname),
                            Expanded(
                              child: Text(
                                ' | ${event.originServerTs.localizedTimeShort(context)}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          event
                              .calcLocalizedBodyFallback(
                                plaintextBody: true,
                                removeMarkdown: true,
                                MatrixLocals(l10n),
                              )
                              .trim(),
                          maxLines: 7,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => context.go(
                          '/${Uri(pathSegments: ['rooms', room.id], queryParameters: {'event': event.eventId})}',
                        ),
                        trailing: canPin
                            ? IconButton(
                                icon: const Icon(Icons.push_pin),
                                tooltip: l10n.unpin,
                                onPressed: () => _unpin(event),
                              )
                            : null,
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}
