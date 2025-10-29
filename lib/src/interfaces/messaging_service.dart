import 'package:txt_invite/src/models/event.dart';
import 'package:txt_invite/src/models/guest_group.dart';

abstract class MessagingService {
  Future<bool> sendMessage(GuestGroup guest, Event event);
  Future<bool> sendCancellationMessage(GuestGroup guest, Event event, String reason);
}
