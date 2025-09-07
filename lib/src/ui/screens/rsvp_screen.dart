
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:txt_invite/src/models/event.dart';
import 'package:txt_invite/src/models/guest.dart';
import 'package:txt_invite/src/models/rsvp.dart';
import 'package:txt_invite/src/services/api.dart';
import 'package:txt_invite/src/utils/constants.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:txt_invite/src/ui/widgets/loading_indicator.dart';

import 'package:txt_invite/src/ui/widgets/promo_footer.dart';

class RsvpScreen extends StatefulWidget {
  final String eventId;
  final String guestId;

  const RsvpScreen({super.key, required this.eventId, required this.guestId});

  @override
  State<RsvpScreen> createState() => _RsvpScreenState();
}

class _RsvpScreenState extends State<RsvpScreen> {
  final _formKey = GlobalKey<FormState>();
  RsvpStatus? _selectedStatus;
  Event? _event;
  Guest? _guest;
  bool _isLoading = true;
  bool _hasResponded = false;
  RsvpStatus? _initialStatus;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final event = await Api().events.getEvent(widget.eventId);
      if (event == null) {
        throw Exception('Event not found');
      }
      final guest = await Api().events.getGuest(event.id, widget.guestId);
      if (guest == null) {
        throw Exception('Guest not found');
      }

      Rsvp rsvp =
          await Api().events.getRsvp(event.id, widget.guestId) ??
              Rsvp(id: widget.guestId, status: RsvpStatus.pending);

      if (rsvp.status != RsvpStatus.pending || !event.settings.rsvpRequired) {
        GoRouter.of(
          context,
        ).go('/events/${widget.eventId}?guestId=${widget.guestId}');
        return;
      }

      setState(() {
        _event = event;
        _guest = guest;
        _selectedStatus = rsvp.status;
        _isLoading = false;
        _hasResponded = rsvp.status != RsvpStatus.pending;
        _initialStatus = rsvp.status;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading data: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('RSVP')),
        body: const LoadingIndicator(text: "Hang on while we get your invitation"),
      );
    }

    if (_event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('RSVP')),
        body: const Center(
          child: Text(
            'Error loading details: The event was not found. It may have been canceled. Check with the host',
          ),
        ),
      );
    }

    if (_guest == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('RSVP')),
        body: const Center(
          child: Text(
            'Error loading details: Your invitation was not found. Check wit hthe host',
          ),
        ),
      );
    }

    final event = _event!;
    final guest = _guest!;

    return Scaffold(
      appBar: AppBar(title: const Text('RSVP')),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: InteractiveViewer(
                          child: Image.network(
                            event.invitationImageThumbnailUrl,
                            width: 400,
                            height: 300,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SelectableText(
                        'Event: ${event.title}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SelectableText('Description: ${event.description}'),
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
                      Text(
                        'Date: ${dateTimeFormat.format(event.startTime)} - ${dateTimeFormat.format(event.endTime)}',
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Guest: ${guest.firstName} ${guest.lastName}',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 16),
                      if (_hasResponded)
                        Text(
                          'You have already RSVP\'d: ${RsvpStatus.values.firstWhere((status) => status == _initialStatus).toString().split('.').last}.',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<RsvpStatus>(
                        value:
                            _selectedStatus == RsvpStatus.pending
                                ? null
                                : _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Your RSVP',
                          border: OutlineInputBorder(),
                        ),
                        items:
                            RsvpStatus.values
                                .where((status) => status != RsvpStatus.pending)
                                .map((status) {
                                  return DropdownMenuItem(
                                    value: status,
                                    child: Text(status.toString().split('.').last),
                                  );
                                })
                                .toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Please select an RSVP status';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            try {
                              await Api().events.updateRsvp(
                                eventId: widget.eventId,
                                guestId: widget.guestId,
                                status: _selectedStatus!,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('RSVP submitted successfully!'),
                                ),
                              );
                              GoRouter.of(context).go(
                                '/events/${widget.eventId}?guestId=${widget.guestId}',
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Failed to submit RSVP: $e')),
                              );
                            }
                          }
                        },
                        child: Text(_hasResponded ? 'Update RSVP' : 'Submit RSVP'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (Api().auth.currentUser == null) const PromoFooter(),
        ],
      ),
    );
  }
}
