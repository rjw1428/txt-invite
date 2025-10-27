import 'package:txt_invite/src/models/guest.dart';

class GuestGroup {
  final String? id;
  final Guest mainContact;
  final List<String> guests;
  GuestGroup({this.id, required this.mainContact, required this.guests});
  Map<String, dynamic> toJson() {
    return {'id': id, 'mainContact': mainContact.toJson(), 'guests': guests};
  }

  factory GuestGroup.fromMap(Map<String, dynamic> map) {
    return GuestGroup(
      id: map['id'],
      mainContact: Guest.fromMap(map['mainContact']),
      guests: List<String>.from((map['guests'] as List).map((guestName) => guestName as String)),
    );
  }

  GuestGroup copyWith({String? id, Guest? mainContact, List<String>? guests}) {
    return GuestGroup(id: id ?? this.id, mainContact: mainContact ?? this.mainContact, guests: guests ?? this.guests);
  }
}
