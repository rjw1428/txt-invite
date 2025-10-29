import 'package:txt_invite/src/models/guest_group.dart';
import 'package:txt_invite/src/models/guest_list_info.dart';

abstract class GuestListService {
  Future<List<GuestListInfo>> getGuestLists(String uid);
  Future<GuestListInfo> createGuestList(List<GuestGroup> guestList, String name);
  Future<void> deleteGuestList(String id);
  Future<List<GuestGroup>?> getGuestList(String eventId);
  Future<GuestGroup?> getGuest(String eventId, String guestId);
  Future<void> deleteGuest(String eventId, GuestGroup guest);
  Future<void> addGuest(String eventId, GuestGroup guest);
  Future<void> updateGuest(String eventId, GuestGroup guest);
}
