import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:txt_invite/src/interfaces/guest_list_service.dart';
import 'package:txt_invite/src/models/guest_group.dart';
import 'package:txt_invite/src/models/guest_list_info.dart';
import 'package:txt_invite/src/services/api.dart';

class FirebaseGuestListService implements GuestListService {
  final FirebaseFirestore _firestore;

  FirebaseGuestListService._internal() : _firestore = FirebaseFirestore.instance;

  FirebaseGuestListService() : this._internal();

  @override
  Future<List<GuestListInfo>> getGuestLists(String uid) async {
    final snapshot = await _firestore.collection('users').doc(uid).collection('guestLists').get();
    if (snapshot.docs.isEmpty) {
      return [];
    }

    return snapshot.docs.map((doc) => GuestListInfo.fromMap({'id': doc.id, ...doc.data()})).toList();
  }

  @override
  Future<GuestListInfo> createGuestList(List<GuestGroup> guestList, String name) async {
    final currentUser = Api().auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user found.');
    }
    final doc = _firestore.collection('users').doc(currentUser.id).collection('guestLists').doc();
    final guestlist = GuestListInfo(
      name: name,
      guests: guestList.fold(0, (int sum, GuestGroup guest) => sum + (guest.subContacts?.length ?? 0) + 1),
      created: DateTime.now(),
    );
    await doc.set(guestlist.toJson());
    return guestlist.copyWith(id: doc.id);
  }

  @override
  Future<void> deleteGuestList(String guestListId) async {
    final currentUser = Api().auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user found.');
    }
    await _firestore.collection('users').doc(currentUser.id).collection('guestLists').doc(guestListId).delete();
  }

  @override
  Future<List<GuestGroup>?> getGuestList(String guestListId) async {
    final currentUser = Api().auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user found.');
    }
    final snapshots =
        await _firestore
            .collection('users')
            .doc(currentUser.id)
            .collection('guestLists')
            .doc(guestListId)
            .collection('guests')
            .get();
    if (snapshots.docs.isNotEmpty) {
      return snapshots.docs.map((doc) => GuestGroup.fromMap({'id': doc.id, ...doc.data()})).toList();
    }
    return null;
  }

  @override
  Future<GuestGroup?> getGuest(String guestListId, String guestId) async {
    final currentUser = Api().auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user found.');
    }
    final doc =
        await _firestore
            .collection('users')
            .doc(currentUser.id)
            .collection('guestLists')
            .doc(guestListId)
            .collection('guests')
            .doc(guestId)
            .get();
    if (!doc.exists) {
      return null;
    }
    try {
      return GuestGroup.fromMap(doc.data()!);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> deleteGuest(String guestListId, GuestGroup guest) async {
    final currentUser = Api().auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user found.');
    }
    final docRef = _firestore
        .collection('users')
        .doc(currentUser.id)
        .collection('guestLists')
        .doc(guestListId)
        .collection('guests')
        .doc(guest.id);
    await docRef.delete();
  }

  @override
  Future<void> addGuest(String guestListId, GuestGroup guest) async {
    final currentUser = Api().auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user found.');
    }
    final docRef =
        _firestore
            .collection('users')
            .doc(currentUser.id)
            .collection('guestLists')
            .doc(guestListId)
            .collection('guests')
            .doc();
    final newGuestGroup = guest.copyWith(id: docRef.id);
    try {
      await docRef.set(newGuestGroup.toJson());
    } catch (e) {
      print(e);
    }
  }

  @override
  Future<void> updateGuest(String guestListId, GuestGroup guest) async {
    final currentUser = Api().auth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user found.');
    }
    final docRef = _firestore
        .collection('users')
        .doc(currentUser.id)
        .collection('guestLists')
        .doc(guestListId)
        .collection('guests')
        .doc(guest.id);
    final guestListSnapshot = await docRef.get();

    if (guestListSnapshot.exists) {
      await docRef.update(guest.toJson());
    }
  }
}
