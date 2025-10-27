import 'package:txt_invite/src/models/rsvp.dart';

class Guest {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String phoneNumber;
  final bool viewed;
  Rsvp? rsvp; // Will not be present unless added via withRsvp

  Guest({this.id, this.firstName, this.lastName, required this.phoneNumber, this.viewed = false});

  Map<String, dynamic> toJson() {
    return {'id': id, 'firstName': firstName, 'lastName': lastName, 'phoneNumber': phoneNumber, 'viewed': viewed};
  }

  factory Guest.fromMap(Map<String, dynamic> map) {
    return Guest(
      id: map['id'],
      firstName: map['firstName'],
      lastName: map['lastName'],
      phoneNumber: map['phoneNumber'],
      viewed: map['viewed'] ?? false,
    );
  }

  Guest copyWith({String? id, String? firstName, String? lastName, String? phoneNumber, bool? viewed}) {
    return Guest(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      viewed: viewed ?? this.viewed,
    );
  }

  withRsvp(Rsvp rsvp) {
    this.rsvp = rsvp;
    return this;
  }
}
