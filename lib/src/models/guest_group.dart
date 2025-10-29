import 'package:txt_invite/src/models/guest.dart';
import 'package:txt_invite/src/models/rsvp.dart';

class GuestGroup {
  final String? id;
  final Guest mainContact;
  final List<String>? subContacts;
  final bool viewed;
  Rsvp? rsvp; // Will not be present unless added via withRsvp

  GuestGroup({this.id, required this.mainContact, this.subContacts = const [], this.viewed = false});

  Map<String, dynamic> toJson() {
    return {'id': id, 'mainContact': mainContact.toJson(), 'subContacts': subContacts, 'viewed': viewed};
  }

  factory GuestGroup.fromMap(Map<String, dynamic> map) {
    return GuestGroup(
      id: map['id'],
      mainContact: Guest.fromMap(map['mainContact']),
      subContacts: List<String>.from(((map['subContacts'] ?? []) as List).map((guestName) => guestName as String)),
      viewed: map['viewed'] ?? false,
    );
  }

  GuestGroup copyWith({String? id, Guest? mainContact, List<String>? subContacts, bool? viewed}) {
    return GuestGroup(
      id: id ?? this.id,
      mainContact: mainContact ?? this.mainContact,
      subContacts: subContacts ?? this.subContacts,
      viewed: viewed ?? this.viewed,
    );
  }

  withRsvp(Rsvp rsvp) {
    this.rsvp = rsvp;
    return this;
  }

  String mainContactName() {
    final firstName = mainContact.firstName ?? '';
    final lastName = mainContact.lastName ?? '';
    return '$firstName $lastName'.trim();
  }

  String phoneNumber() {
    return mainContact.phoneNumber!;
  }
}
