import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:txt_invite/src/models/event.dart';
import 'package:txt_invite/src/models/guest_group.dart';
import 'package:txt_invite/src/models/paginated_result.dart';
import 'package:txt_invite/src/models/rsvp.dart';

abstract class EventService {
  Future<Event> createEvent(Event event);
  Future<Event?> getEvent(String eventId);
  Future<PaginatedResult<Event>> getActiveEvents(String uid, DateTime filterTime, DocumentSnapshot? lastDocument);
  Future<PaginatedResult<Event>> getEventHistory(String uid, DateTime filterTime, DocumentSnapshot? lastDocument);
  Future<void> updateEvent(Event event);
  Future<void> deleteEvent(String eventId);
  Future<Rsvp?> getRsvp(String eventId, String guestId);
  Future<List<Rsvp>> getRsvps(String eventId);
  Future<void> updateRsvp({required String eventId, required String guestId, required RsvpStatus status});
  Future<void> cancelEvent(String eventId);
  Future<List<GuestGroup>> addGuestListToEvent(
    String eventId,
    List<GuestGroup> guestList,
  ); // Returns the guests with an ID assigned
  Future<GuestGroup> addGuest(String eventId, GuestGroup guest); // Returns guest with Id
  Future<List<GuestGroup>> getGuests(String eventId);
  Future<GuestGroup?> getGuest(String eventId, String guestId);
}
