import 'package:flutter/material.dart';
import 'package:txt_invite/src/models/guest_group.dart';
import 'package:txt_invite/src/models/guest_list_info.dart';
import 'package:txt_invite/src/services/api.dart';
import 'package:txt_invite/src/ui/screens/add_edit_guest_screen.dart';
import 'package:txt_invite/src/ui/widgets/add_edit_guest_group_dialog.dart';

class GuestListDetailDialog extends StatefulWidget {
  final GuestListInfo guestList;
  final Function(GuestGroup) onDeleteGuest;
  final Function(GuestGroup) onSaveGuest;

  const GuestListDetailDialog({
    super.key,
    required this.guestList,
    required this.onDeleteGuest,
    required this.onSaveGuest,
  });

  @override
  State<GuestListDetailDialog> createState() => _GuestListDetailDialogState();
}

class _GuestListDetailDialogState extends State<GuestListDetailDialog> {
  late GuestListInfo _currentGuestList;

  @override
  void initState() {
    super.initState();
    _currentGuestList = widget.guestList;
  }

  void _refreshGuestList() async {
    // final updatedGuestList = await Api().guestLists.getGuestList(_currentGuestList.id!);
    // if (updatedGuestList != null) {
    //   setState(() {
    //     _currentGuestList = updatedGuestList;
    //   });
    // }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_currentGuestList.name),
      // content: SizedBox(
      //   width: double.maxFinite,
      //   child:
      //       _currentGuestList.guests == 0
      //           ? const Text('This guest list is empty.')
      //           : ListView.builder(
      //             shrinkWrap: true,
      //             itemCount: _currentGuestList.guests,
      //             itemBuilder: (BuildContext context, int index) {
      //               final guest = _currentGuestList.guests[index];
      //               return ListTile(
      //                 onTap: () {
      //                   Navigator.push(
      //                     context,
      //                     MaterialPageRoute(
      //                       builder:
      //                           (context) => AddEditGuestScreen(
      //                             guest: guest.mainContact,
      //                             onSave: (updatedGuest) async {
      //                               await widget.onSaveGuest(GuestGroup(mainContact: updatedGuest));
      //                               Navigator.of(context).pop();
      //                             },
      //                           ),
      //                     ),
      //                   ).then((_) => _refreshGuestList());
      //                 },
      //                 title: Text(guest.mainContactName()),
      //                 subtitle: Text(guest.phoneNumber()),
      //                 trailing: IconButton(
      //                   icon: const Icon(Icons.delete),
      //                   onPressed: () {
      //                     widget.onDeleteGuest(guest);
      //                     _refreshGuestList(); // Refresh the dialog
      //                     Navigator.of(context).pop();
      //                   },
      //                 ),
      //               );
      //             },
      //           ),
      // ),
      actions: <Widget>[
        TextButton(
          child: const Text('Add Guest'),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => AddEditGuestScreen(
                      onSave: (newGuest) async {
                        await widget.onSaveGuest(GuestGroup(mainContact: newGuest));
                        Navigator.of(context).pop();
                      },
                    ),
              ),
            ).then((_) => _refreshGuestList());
          },
        ),
        TextButton(
          child: const Text('Add Guest Group'),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => AddEditGuestGroupDialog(
                      onSave: (newGuestGroup) async {
                        print(newGuestGroup);
                      },
                    ),
              ),
            ).then((_) => _refreshGuestList());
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
  }
}
