import 'package:flutter/material.dart';
import 'package:txt_invite/src/models/guest_group.dart';
import 'package:txt_invite/src/ui/screens/add_edit_guest_screen.dart';
import 'package:txt_invite/src/ui/widgets/add_group_members_screen.dart';
import 'package:txt_invite/src/models/guest.dart';

class AddEditGuestGroupDialog extends StatefulWidget {
  final GuestGroup? guestGroup;
  final Function(GuestGroup) onSave;

  const AddEditGuestGroupDialog({super.key, this.guestGroup, required this.onSave});

  @override
  _AddEditGuestGroupDialogState createState() => _AddEditGuestGroupDialogState();
}

class _AddEditGuestGroupDialogState extends State<AddEditGuestGroupDialog> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  Guest? _mainContact;
  List<String> _groupMembers = [];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (int page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                children: [
                  // Step 1: Add Main Contact
                  AddEditGuestScreen(
                    onSave: (guest) async {
                      setState(() {
                        _mainContact = guest;
                      });
                      print('Main contact saved: \${guest.name}');
                    },
                  ),
                  // Step 2: Add Group Members
                  AddGroupMembersScreen(
                    onUpdate: (members) {
                      setState(() {
                        _groupMembers = members;
                      });
                      print('Group members saved: \$members');
                    },
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentPage > 0)
                  ElevatedButton(
                    onPressed: () {
                      _pageController.previousPage(duration: Duration(milliseconds: 300), curve: Curves.ease);
                    },
                    child: Text('Back'),
                  ),
                ElevatedButton(
                  onPressed: () {
                    if (_currentPage < 1) {
                      _pageController.nextPage(duration: Duration(milliseconds: 300), curve: Curves.ease);
                    } else {
                      widget.onSave(GuestGroup(mainContact: _mainContact!, subContacts: _groupMembers));
                      Navigator.of(context).pop();
                    }
                  },
                  child: Text(_currentPage < 1 ? 'Next' : 'Create Group'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
