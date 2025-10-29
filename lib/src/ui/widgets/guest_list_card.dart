import 'package:flutter/material.dart';
import 'package:txt_invite/src/models/guest_group.dart';
import 'package:txt_invite/src/models/guest_list_info.dart';
import 'package:txt_invite/src/services/api.dart';
import 'package:txt_invite/src/ui/widgets/add_edit_guest_group_dialog.dart';

class GuestListCard extends StatefulWidget {
  final GuestListInfo guestList;
  final VoidCallback onDelete;
  final Function(GuestGroup) onDeleteGuest;
  final Function(GuestGroup) onSaveGuest;

  const GuestListCard({
    super.key,
    required this.guestList,
    required this.onDelete,
    required this.onDeleteGuest,
    required this.onSaveGuest,
  });

  @override
  State<GuestListCard> createState() => _GuestListCardState();
}

class _GuestListCardState extends State<GuestListCard> {
  late List<GuestGroup>? _guestList;

  void _addGuestToList(GuestGroup guest, StateSetter setState) {
    // if (_guestList != null) {
    //   if (guest.id != null) {
    //     final copy = List<GuestGroup>.from(_guestList!.guests);
    //     final index = copy.indexWhere((g) => g.id == guest.id);
    //     if (index != -1) {
    //       copy[index] = guest;
    //       final updatedGuestList = _guestList!.copyWith(id: _guestList!.id!, guests: copy);
    //       setState(() {
    //         _guestList = updatedGuestList;
    //       });
    //       return;
    //     }
    //   }
    //   final updatedGuests = List<GuestGroup>.from(_guestList!.guests)..add(guest);
    //   final updatedGuestList = _guestList!.copyWith(id: _guestList!.id!, guests: updatedGuests);
    //   setState(() {
    //     _guestList = updatedGuestList;
    //   });
    // }
  }

  Future showGuestList() async {
    _guestList = await Api().guestLists.getGuestList(widget.guestList.id!);
    return await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(widget.guestList.name),
              content: SizedBox(
                width: double.maxFinite,
                child:
                    _guestList == null
                        ? const Text('This guest list is empty.')
                        : ListView.builder(
                          shrinkWrap: true,
                          itemCount: _guestList!.length,
                          itemBuilder: (BuildContext context, int index) {
                            final guest = _guestList![index];
                            return ListTile(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text('Edit Guest'),
                                      content: AddEditGuestGroupDialog(
                                        guestGroup: guest,
                                        onSave: (updatedGuest) async {
                                          await widget.onSaveGuest(updatedGuest);
                                          _addGuestToList(updatedGuest, setState);
                                        },
                                      ),
                                    );
                                  },
                                );
                              },
                              title: Text(guest.mainContactName()),
                              subtitle: Text(guest.phoneNumber()),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () {
                                  widget.onDeleteGuest(guest);
                                  // final updatedGuests = List<GuestGroup>.from(_guestList!.guests)..remove(guest);
                                  // final updatedGuestList = _guestList!.copyWith(
                                  //   id: _guestList!.id!,
                                  //   guests: updatedGuests,
                                  // );
                                  // setState(() {
                                  //   _guestList = updatedGuestList;
                                  // });
                                },
                              ),
                            );
                          },
                        ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Add Guest'),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text('Add Guest'),
                          content: AddEditGuestGroupDialog(
                            onSave: (newGuestGroup) async {
                              await widget.onSaveGuest(newGuestGroup);
                              _addGuestToList(newGuestGroup, setState);
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
                TextButton(
                  child: const Text('Close'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(widget.guestList.name),
        subtitle: Text('${widget.guestList.guests} guests'),
        trailing: IconButton(icon: const Icon(Icons.delete), onPressed: widget.onDelete),
        onTap: showGuestList,
      ),
    );
  }
}
