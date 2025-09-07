import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:txt_invite/src/models/event.dart';
import 'package:txt_invite/src/models/event_status.dart';
import 'package:txt_invite/src/models/guest.dart';
import 'package:txt_invite/src/models/rsvp.dart';
import 'package:txt_invite/src/services/api.dart';
import 'package:txt_invite/src/ui/screens/add_edit_guest_screen.dart';
import 'package:txt_invite/src/ui/widgets/cancel_event_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:txt_invite/src/utils/constants.dart';
import 'package:txt_invite/src/utils/functions.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:txt_invite/src/models/location.dart';
import 'package:txt_invite/src/ui/widgets/create_event_steps/event_details_step.dart';
import 'package:txt_invite/src/ui/widgets/create_event_steps/event_settings_step.dart';

class EventCard extends StatefulWidget {
  final Event event;
  final bool limitedActionMenu;
  final VoidCallback onUpdate;

  const EventCard({
    super.key,
    required this.event,
    this.limitedActionMenu = false,
    required this.onUpdate,
  });

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  late Event event;

  @override
  void initState() {
    super.initState();
    event = widget.event;
  }

  Widget actionMenu(BuildContext context, {required bool limited}) {
    return PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == 'add_guest') {
          final guestList = await Api().events.getGuests(event.id);
          if (guestList.isNotEmpty) {
            final newGuest = await showDialog<Guest>(
              context: context,
              builder: (context) {
                return AlertDialog(
                  content: AddEditGuestScreen(
                    onSave: (guest) async {
                      // This onSave is for the single guest, not the list
                    },
                  ),
                );
              },
            );
            if (newGuest != null) {
              final existingGuest = guestList.firstWhere(
                (g) => g.phoneNumber == newGuest.phoneNumber,
                orElse: () => Guest(id: '', phoneNumber: ''),
              );
              if (existingGuest.id!.isNotEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Guest with phone number ${newGuest.phoneNumber} already exists.',
                    ),
                  ),
                );
                return;
              }
              final guestWithId = await Api().events.addGuest(
                event.id,
                newGuest,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Sending invitation to ${guestWithId.firstName} ${guestWithId.lastName}!',
                  ),
                ),
              );
              final success = await Api().messaging.sendMessage(
                guestWithId,
                event,
              );
              final statusMessage =
                  success
                      ? 'Invitation delivered to ${guestWithId.firstName} ${guestWithId.lastName}'
                      : 'Error: Invitation to ${guestWithId.firstName} ${guestWithId.lastName} failed to send.';
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(statusMessage)));
              setState(() {
                event = event.copyWith(
                  guestList: [...event.guestList, guestWithId],
                  inviteCount: event.inviteCount + 1,
                );
              });
            }
          }
        } else if (value == 'edit_event_settings') {
          showDialog(
            context: context,
            builder: (context) {
              final formKey = GlobalKey<FormState>();
              return StatefulBuilder(
                builder: (context, setState) {
                  return AlertDialog(
                    title: const Text('Edit Event Settings'),
                    content: EventSettingsStep(
                      formKey: formKey,
                      settings: event.settings,
                      onSettingsChanged: (settings) {
                        setState(() {
                            event = event.copyWith(settings: settings);
                          });
                      },
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            event = widget.event;
                          });
                          Navigator.of(context).pop();
                        },
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () async {
                          final createQrCode = event.settings.qrCodeEnabled && !widget.event.settings.qrCodeEnabled;
                          final qrCodeUrl = createQrCode ? await generateQrCode(event) : null;
                          final updatedEvent = event.copyWith(settings: event.settings, qrCodeImageUrl: qrCodeUrl);
                          await Api().events.updateEvent(updatedEvent);
                          Navigator.of(context).pop();
                        },
                        child: const Text('Save'),
                      ),
                    ],
                  );
                },
              );
            },
          );
        } else if (value == 'edit_event') {
          showDialog(
            context: context,
            builder: (context) {
              final formKey = GlobalKey<FormState>();
              final titleController = TextEditingController(text: event.title);
              final descriptionController = TextEditingController(text: event.description);
              final locationAddressController = TextEditingController(text: event.location?.address ?? '');
              final locationDisplayLabelController = TextEditingController(text: event.location?.displayLabel ?? '');

              return StatefulBuilder(
                builder: (context, setState) {
                  return AlertDialog(
                    title: const Text('Edit Event'),
                    content: EventDetailsStep(
                      formKey: formKey,
                      titleController: titleController,
                      descriptionController: descriptionController,
                      startTime: event.startTime,
                      endTime: event.endTime,
                      onStartTimeChanged: (dateTime) {
                        setState(() {
                          event = event.copyWith(startTime: dateTime);
                        });
                      },
                      onEndTimeChanged: (dateTime) {
                        setState(() {
                          event = event.copyWith(endTime: dateTime);
                        });
                      },
                      locationAddressController: locationAddressController,
                      locationDisplayLabelController: locationDisplayLabelController,
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            final updatedEvent = event.copyWith(
                              title: titleController.text,
                              description: descriptionController.text,
                              location: Location(
                                address: locationAddressController.text,
                                displayLabel: locationDisplayLabelController.text,
                              ),
                            );
                            await Api().events.updateEvent(updatedEvent);
                            widget.onUpdate();
                            Navigator.of(context).pop();
                          }
                        },
                        child: const Text('Save'),
                      ),
                    ],
                  );
                },
              );
            },
          );
        } else if (value == 'cancel_event') {
          showDialog(
            context: context,
            builder:
                (context) => CancelEventDialog(
                  onConfirm: (reason, skipDeclinedGuests) async {
                    await Api().events.cancelEvent(event.id);
                    final guestList = await Api().events.getGuests(event.id);
                    final rsvpList = await Api().events.getRsvps(event.id);
                    if (rsvpList.isNotEmpty) {
                      final guestsToSend =
                          rsvpList
                              .where((rsvp) {
                                if (!skipDeclinedGuests) {
                                  return true;
                                }
                                return rsvp.status != RsvpStatus.notAttending;
                              })
                              .map((rsvp) {
                                final guest = guestList.firstWhere(
                                  (g) => g.id == rsvp.id,
                                  orElse: () => Guest(id: '', phoneNumber: ''),
                                );
                                return (guest.id!.isNotEmpty) // This shouldn't happen
                                    ? guest
                                    : Guest(id: '', phoneNumber: '');
                              })
                              .toList();

                      for (final guest in guestsToSend) {
                        await Api().messaging.sendCancellationMessage(
                          guest,
                          event,
                          reason,
                        );
                      }
                    }
                    widget.onUpdate();
                  },
                ),
          );
          // For Debugging
        } else if (value == 'delete_event') {
          await Api().events.deleteEvent(event.id);
          widget.onUpdate();
        }
      },
      itemBuilder:
          (BuildContext context) => <PopupMenuEntry<String>>[
            if (!limited)
              const PopupMenuItem<String>(
                value: 'add_guest',
                child: Text('Add Guest'),
              ),
            const PopupMenuItem<String>(
              value: 'edit_event',
              child: Text('Edit Event'),
            ),
            const PopupMenuItem<String>(
              value: 'edit_event_settings',
              child: Text('Edit Event Settings'),
            ),
            if (!limited)
              const PopupMenuItem<String>(
                value: 'edit_invitation',
                child: Text('Edit Invitation'),
              ),
            if (!limited)
              const PopupMenuItem<String>(
                value: 'cancel_event',
                child: Text('Cancel Event'),
              ),
            const PopupMenuItem<String>(
              value: 'delete_event',
              child: Text('Delete Event'),
            ),
          ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        context.go('/events/${event.id}', extra: {'fromHome': true});
      },
      child: Card(
        margin: const EdgeInsets.all(8.0),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16.0),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                event.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actionMenu(context, limited: widget.limitedActionMenu),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (event.invitationImageThumbnailUrl != 'nothing')
                Image.network(
                  event.invitationImageThumbnailUrl,
                  width: 300,
                  height: 150,
                  fit: BoxFit.cover,
                ),
              const SizedBox(height: 8),
              SelectableLinkify(
                onOpen: (link) async {
                  if (await canLaunchUrl(Uri.parse(link.url))) {
                    await launchUrl(Uri.parse(link.url));
                  } else {
                    print('Could not launch ${link.url}');
                  }
                },
                text: event.description,
                style: const TextStyle(fontSize: 16),
                linkStyle: const TextStyle(color: Colors.blue),
              ),
              if (event.location != null) ...[
                const SizedBox(height: 8),
                const Text('Location:', style: TextStyle(
                  fontSize: 18,
                  ),
                ),
                if (event.location!.address != null && event.location!.displayLabel != null) 
                  GestureDetector(
                    onTap: () async {
                      if (event.location!.address!.startsWith('http')) {
                        final uri = Uri.parse(event.location!.address!);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                        else {
                          print('Could not launch $uri');
                        }
                      } else {
                        final query = Uri.encodeComponent(event.location!.address!,);
                        final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                        else {
                          print('Could not launch $uri');
                        }
                      }
                    },
                    child: Text(
                      '${event.location!.displayLabel}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  )
                else if (event.location!.displayLabel != null)
                  SelectableText(
                    '${event.location!.displayLabel}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else if (event.location!.address != null)
                  GestureDetector(
                    onTap: () async {
                      if (event.location!.address!.startsWith('http')) {
                        final uri = Uri.parse(event.location!.address!);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                        else {
                          print('Could not launch $uri');
                        }
                      } else {
                        final query = Uri.encodeComponent(event.location!.address!,);
                        final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                        else {
                          print('Could not launch $uri');
                        }
                      }
                    },
                    child: Text(
                      '${event.location!.address}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              Text(
                'Starts: ${dateTimeFormat.format(event.startTime.toLocal())}',
              ),
              Text('Ends: ${dateTimeFormat.format(event.endTime.toLocal())}'),
              const SizedBox(height: 8),
              if (event.settings.rsvpRequired) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Attending: ${event.rsvpCounts[RsvpStatus.attending] ?? 0}',
                    ),
                    Text('Maybe: ${event.rsvpCounts[RsvpStatus.maybe] ?? 0}'),
                    Text(
                      'Not Attending: ${event.rsvpCounts[RsvpStatus.notAttending] ?? 0}',
                    ),
                    Text('Pending: ${event.rsvpCounts[RsvpStatus.pending] ?? 0}'),
                  ],
                )
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text('Invited: ${event.inviteCount}'),
                  ],
                ),
              ],
              if (event.status == EventStatus.cancelled) ...[
                const SizedBox(height: 8),
                Center(
                  child: const Text(
                    'Event has been cancelled',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}