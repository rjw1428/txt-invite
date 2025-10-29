import 'package:flutter/material.dart';

class AddGroupMembersScreen extends StatefulWidget {
  final Function(List<String>) onUpdate;

  const AddGroupMembersScreen({Key? key, required this.onUpdate}) : super(key: key);

  @override
  _AddGroupMembersScreenState createState() => _AddGroupMembersScreenState();
}

class _AddGroupMembersScreenState extends State<AddGroupMembersScreen> {
  final TextEditingController _nameController = TextEditingController();
  final List<String> _members = [];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addMember() {
    if (_nameController.text.isNotEmpty) {
      setState(() {
        _members.add(_nameController.text);
        _nameController.clear();
      });
      widget.onUpdate(_members);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: 'Member Name',
            suffixIcon: IconButton(icon: Icon(Icons.add), onPressed: _addMember),
          ),
          onSubmitted: (_) => _addMember(),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _members.length,
            itemBuilder: (context, index) {
              final member = _members[index];
              return ListTile(
                title: Text(member),
                trailing: IconButton(
                  icon: Icon(Icons.remove_circle),
                  onPressed: () {
                    setState(() {
                      _members.removeAt(index);
                    });
                    widget.onUpdate(_members);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
