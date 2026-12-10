// SPDX-FileCopyrightText: 2026 FluffyGram contributors
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:matrix/matrix.dart';

/// Null-safe wraps for the Matrix ID extension types.
///
/// The Matrix IDs (`RoomId`, `UserId`, `EventId`, `DeviceId`, `RoomAlias`) are extension types over
/// `String`, and the subtype direction is one-way: an ID is a `String`, a `String` is not an ID.
/// `RoomId(value)` converts, but it rejects a nullable argument - the shape most call sites here
/// hold, where a route parameter, a JSON field or a widget field is what is in hand. These getters
/// do that conversion in one place instead of repeating a ternary at each site.
extension NullableMatrixIdWrap on String? {
  RoomId? get asRoomIdOrNull => this == null ? null : RoomId(this!);

  RoomAlias? get asRoomAliasOrNull => this == null ? null : RoomAlias(this!);

  UserId? get asUserIdOrNull => this == null ? null : UserId(this!);

  EventId? get asEventIdOrNull => this == null ? null : EventId(this!);

  DeviceId? get asDeviceIdOrNull => this == null ? null : DeviceId(this!);
}
