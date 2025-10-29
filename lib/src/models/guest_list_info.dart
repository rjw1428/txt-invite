import 'package:cloud_firestore/cloud_firestore.dart';

class GuestListInfo {
  final String? id;
  final String name;
  final int guests;
  final DateTime created;

  GuestListInfo({this.id, required this.name, required this.guests, required this.created});

  Map<String, dynamic> toJson() {
    return {'name': name, 'guests': guests, 'created': created};
  }

  factory GuestListInfo.fromMap(Map<String, dynamic> data) {
    return GuestListInfo(
      id: data['id'],
      name: data['name'],
      guests: data['guests'],
      created: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  GuestListInfo copyWith({required String id, String? name, int? guests, String? createdBy, DateTime? createdAt}) {
    return GuestListInfo(
      id: id,
      name: name ?? this.name,
      guests: guests ?? this.guests,
      created: createdAt ?? this.created,
    );
  }
}
