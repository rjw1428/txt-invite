import 'package:txt_invite/src/models/location.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:txt_invite/src/models/comment.dart';
import 'package:txt_invite/src/models/event.dart';
import 'package:txt_invite/src/models/guest.dart';
import 'package:txt_invite/src/models/rsvp.dart';
import 'package:txt_invite/src/services/downloader/downloader_service.dart';
import 'package:txt_invite/src/ui/widgets/banner_ad/banner_ad.dart';
import 'package:txt_invite/src/ui/widgets/promo_footer.dart';
import 'package:txt_invite/src/ui/widgets/countdown_timer.dart';
import 'package:txt_invite/src/utils/constants.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:add_2_calendar/add_2_calendar.dart' as add2calendar;
import 'package:txt_invite/src/services/api.dart';
import 'package:enough_icalendar/enough_icalendar.dart';
import 'package:txt_invite/src/ui/widgets/loading_indicator.dart';

class EventDetailScreen extends StatefulWidget {
  final String eventId;
  final String? guestId;

  const EventDetailScreen({super.key, required this.eventId, this.guestId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late Future<Event> _eventFuture;
  late Future<List<Guest>> _guestListFuture;
  final _commentController = TextEditingController();

  // final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
  //   MediaQuery.sizeOf(context).width.truncate(),
  // );

  @override
  void initState() {
    super.initState();
    _eventFuture = _fetchEvent();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<Event> _fetchEvent() async {
    final event = await Api().events.getEvent(widget.eventId);
    if (event == null) {
      throw Exception('Event not found');
    }
    _guestListFuture = Api().events.getGuests(event.id).then((guestList) async {
      if (event.settings.rsvpRequired) {
        final rsvps = await Api().events.getRsvps(event.id);
        final rsvpMap = {for (var rsvp in rsvps) rsvp.id: rsvp};
        for (var guest in guestList) {
          guest = guest.withRsvp(
            rsvpMap[guest.id] ??
                Rsvp(id: guest.id!, status: RsvpStatus.pending),
          );
        }
      }
      return guestList;
    });

    return event;
  }

  String _getRsvpStatusString(RsvpStatus status) {
    switch (status) {
      case RsvpStatus.attending:
        return 'Attending';
      case RsvpStatus.notAttending:
        return 'Not Attending';
      case RsvpStatus.maybe:
        return 'Maybe';
      default:
        return 'Pending';
    }
  }

  Future<void> _addComment() async {
    if (_commentController.text.isNotEmpty) {
      String author = 'Unknown User';
      if (Api().auth.currentUser != null) {
        print(Api().auth.currentUser!.id);
        final profile = await Api().auth.getUserProfile(
          Api().auth.currentUser!.id,
        );
        author =
            profile != null
                ? '${profile.firstName} ${profile.lastName}'
                : 'Event Host';
      } else {
        if (widget.guestId != null) {
          final guestList = await _guestListFuture;
          if (guestList.isNotEmpty) {
            final guest = guestList.firstWhere((g) => g.id == widget.guestId);
            author = '${guest.firstName} ${guest.lastName}';
          }
        }
      }
      final comment = Comment(
        id: '', // Firestore will generate the ID
        text: _commentController.text,
        author: author,
        createdAt: Timestamp.now(),
      );
      await Api().comments.addComment(widget.eventId, comment);
      _commentController.clear();
    }
  }

  Future<void> _showRsvpConfirmationDialog(RsvpStatus newStatus) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm RSVP'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                  'Are you sure you want to change your RSVP to ${_getRsvpStatusString(newStatus)}?',
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Confirm'),
              onPressed: () async {
                await Api().events.updateRsvp(
                  eventId: widget.eventId,
                  guestId: widget.guestId!,
                  status: newStatus,
                );
                setState(() {
                  _eventFuture = _fetchEvent();
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _createIcsFile(Event event) async {
    final invite = VCalendar.createEvent(
      summary: event.title,
      description: _getEventDescriptionWithLink(event),
      location: _getLocationString(event.location),
      start: event.startTime,
      end: event.endTime,
      organizer: OrganizerProperty('"${event.createdByName}":'),
    );

    final bytes = Uint8List.fromList(invite.toString().codeUnits);
    await FileDownloader.downloadFile(
      bytes: bytes,
      fileName: '${event.title}.ics',
      mimeType: 'text/calendar',
    );
  }

  String _getEventDescriptionWithLink(Event event) {
    var description = event.description;
    String? link;

    if (kIsWeb && Api().auth.currentUser == null) {
      link = Uri.base.resolveUri(GoRouterState.of(context).uri).toString();
    } else {
      link = '${HOST}/events/${event.id}?guestId=${Api().auth.currentUser!.id}';
    }

    description += '\n\nView event details: $link';

    return description;
  }

  String? _getLocationString(Location? location) {
    if (location == null) {
      return null;
    }
    return location.displayLabel ?? location.address;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        leading:
            (GoRouterState.of(context).extra is Map &&
                    (GoRouterState.of(context).extra as Map)['fromHome'] ==
                        true)
                ? BackButton(
                  onPressed: () {
                    GoRouter.of(context).go('/dashboard');
                  },
                )
                : null,
      ),
      body: FutureBuilder<Event>(
        future: _eventFuture,
        builder: (context, eventSnapshot) {
          if (eventSnapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator(
              text: "Hang on while we get your invitation",
            );
          } else if (eventSnapshot.hasError) {
            return Center(child: Text('Error: ${eventSnapshot.error}'));
          } else if (!eventSnapshot.hasData) {
            return const Center(child: Text('Event not found.'));
          } else {
            final event = eventSnapshot.data!;
            return Column(
              children: [
                if (!event.settings.disableBannerAds)
                  AdBannerWidget(
                    adUnitId:
                        kIsWeb ? BANNER_AD_UNIT_ID_WEB : BANNER_AD_UNIT_ID,
                    onAdLoaded: () => print('Event Screen: Ad loaded!'),
                    onAdFailedToLoad:
                        () => print('Event Screen: Ad failed to load'),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Center(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InteractiveViewer(
                            child: Image.network(
                              event.invitationImageThumbnailUrl,
                              width: event.invitationWidth,
                              height: event.invitationHeight,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SelectableText(
                                  event.title,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SelectableLinkify(
                                  onOpen: (link) async {
                                    if (await canLaunchUrl(
                                      Uri.parse(link.url),
                                    )) {
                                      await launchUrl(Uri.parse(link.url));
                                    } else {
                                      print('Could not launch ${link.url}');
                                    }
                                  },
                                  text: event.description,
                                  style: const TextStyle(fontSize: 16),
                                  linkStyle: const TextStyle(
                                    color: Colors.blue,
                                  ),
                                ),
                                if (event.location != null) ...[
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Location:',
                                    style: TextStyle(fontSize: 18),
                                  ),
                                  if (event.location!.address != null &&
                                      event.location!.displayLabel != null)
                                    GestureDetector(
                                      onTap: () async {
                                        if (event.location!.address!.startsWith(
                                          'http',
                                        )) {
                                          final uri = Uri.parse(
                                            event.location!.address!,
                                          );
                                          if (await canLaunchUrl(uri)) {
                                            await launchUrl(uri);
                                          } else {
                                            print('Could not launch $uri');
                                          }
                                        } else {
                                          final query = Uri.encodeComponent(
                                            event.location!.address!,
                                          );
                                          final uri = Uri.parse(
                                            'https://www.google.com/maps/search/?api=1&query=$query',
                                          );
                                          if (await canLaunchUrl(uri)) {
                                            await launchUrl(uri);
                                          } else {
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
                                        if (event.location!.address!.startsWith(
                                          'http',
                                        )) {
                                          final uri = Uri.parse(
                                            event.location!.address!,
                                          );
                                          if (await canLaunchUrl(uri)) {
                                            await launchUrl(uri);
                                          } else {
                                            print('Could not launch $uri');
                                          }
                                        } else {
                                          final query = Uri.encodeComponent(
                                            event.location!.address!,
                                          );
                                          final uri = Uri.parse(
                                            'https://www.google.com/maps/search/?api=1&query=$query',
                                          );
                                          if (await canLaunchUrl(uri)) {
                                            await launchUrl(uri);
                                          } else {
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
                                const SizedBox(height: 16),
                                SelectableText(
                                  'Starts: ${dateTimeFormat.format(event.startTime.toLocal())}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                SelectableText(
                                  'Ends: ${dateTimeFormat.format(event.endTime.toLocal())}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                const SizedBox(height: 16),
                                if (kIsWeb &&
                                    event.endTime.toLocal().isAfter(
                                      DateTime.now(),
                                    ))
                                  ElevatedButton(
                                    onPressed: () {
                                      _createIcsFile(event);
                                    },
                                    child: const Text('Add to Calendar'),
                                  ),
                                if (!kIsWeb &&
                                    event.endTime.toLocal().isAfter(
                                      DateTime.now(),
                                    ))
                                  ElevatedButton(
                                    onPressed: () {
                                      final calEvent = add2calendar.Event(
                                        title: event.title,
                                        description:
                                            _getEventDescriptionWithLink(event),
                                        location:
                                            _getLocationString(
                                              event.location,
                                            ) ??
                                            '',
                                        startDate: event.startTime,
                                        endDate: event.endTime,
                                      );
                                      add2calendar.Add2Calendar.addEvent2Cal(
                                        calEvent,
                                      );
                                    },
                                    child: const Text('Add to Calendar'),
                                  ),
                                if (event.settings.showCountdownTimer) ...[
                                  const SizedBox(height: 16),
                                  CountdownTimer(targetDate: event.startTime),
                                ],
                                const SizedBox(height: 16),
                                if (event.qrCodeImageUrl != null &&
                                    event.settings.qrCodeEnabled) ...[
                                  const Text(
                                    'QR Code:',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Image.network(
                                    event.qrCodeImageUrl!,
                                    width: 200,
                                    height: 200,
                                  ),
                                  if (Api().auth.currentUser != null)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8.0),
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          final uri = Uri.parse(
                                            event.qrCodeImageUrl!,
                                          );
                                          if (await canLaunchUrl(uri)) {
                                            await launchUrl(uri);
                                          } else {
                                            throw 'Could not launch $uri';
                                          }
                                        },
                                        child: const Text('Download'),
                                      ),
                                    ),
                                  const SizedBox(height: 16),
                                ],
                                Text(
                                  'Created By:',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(event.createdByName),
                                const SizedBox(height: 16),
                                if (event.settings.guestListVisible) ...[
                                  const Text(
                                    'Guests:',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  FutureBuilder<List<Guest>>(
                                    future: _guestListFuture,
                                    builder: (context, guestListSnapshot) {
                                      if (guestListSnapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      } else if (guestListSnapshot.hasError) {
                                        return Center(
                                          child: Text(
                                            'Error: ${guestListSnapshot.error}',
                                          ),
                                        );
                                      } else if (!guestListSnapshot.hasData ||
                                          guestListSnapshot.data!.isEmpty) {
                                        return const Text('No guests invited.');
                                      } else {
                                        final guestList =
                                            guestListSnapshot.data!;
                                        return event.settings.rsvpRequired
                                            ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children:
                                                  guestList.map((guest) {
                                                    if (guest.id ==
                                                        widget.guestId) {
                                                      return Row(
                                                        children: [
                                                          Text(
                                                            '- ${guest.firstName} ${guest.lastName}',
                                                          ),
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                          DropdownButton<
                                                            RsvpStatus
                                                          >(
                                                            value:
                                                                guest
                                                                    .rsvp!
                                                                    .status,
                                                            onChanged: (
                                                              newStatus,
                                                            ) {
                                                              if (newStatus !=
                                                                  null) {
                                                                _showRsvpConfirmationDialog(
                                                                  newStatus,
                                                                );
                                                              }
                                                            },
                                                            items:
                                                                RsvpStatus
                                                                    .values
                                                                    .map(
                                                                      (
                                                                        status,
                                                                      ) => DropdownMenuItem(
                                                                        value:
                                                                            status,
                                                                        child: Text(
                                                                          _getRsvpStatusString(
                                                                            status,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    )
                                                                    .toList(),
                                                          ),
                                                        ],
                                                      );
                                                    } else {
                                                      return Text(
                                                        '- ${guest.firstName} ${guest.lastName} (${_getRsvpStatusString(guest.rsvp!.status)})',
                                                      );
                                                    }
                                                  }).toList(),
                                            )
                                            : Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children:
                                                  guestList.map((guest) {
                                                    return Text(
                                                      '- ${guest.firstName} ${guest.lastName}',
                                                    );
                                                  }).toList(),
                                            );
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                if (event.settings.allowComments) ...[
                                  const Text(
                                    'Comments:',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  StreamBuilder<List<Comment>>(
                                    stream: Api().comments.getComments(
                                      widget.eventId,
                                    ),
                                    builder: (context, commentSnapshot) {
                                      if (commentSnapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      } else if (commentSnapshot.hasError) {
                                        return Center(
                                          child: Text(
                                            'Error: ${commentSnapshot.error}',
                                          ),
                                        );
                                      } else if (!commentSnapshot.hasData ||
                                          commentSnapshot.data!.isEmpty) {
                                        return const Text('No comments yet.');
                                      } else {
                                        final comments = commentSnapshot.data!;
                                        return ListView.builder(
                                          shrinkWrap: true,
                                          itemCount: comments.length,
                                          itemBuilder: (context, index) {
                                            final comment = comments[index];
                                            return Container(
                                              padding: const EdgeInsets.all(
                                                8.0,
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        "${comment.author} - ",
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                                      ),
                                                      Text(
                                                        dateTimeFormat.format(
                                                          comment.createdAt
                                                              .toDate(),
                                                        ),
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.grey,
                                                          fontStyle:
                                                              FontStyle.italic,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Text(
                                                    comment.text,
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        );
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _commentController,
                                          decoration: const InputDecoration(
                                            labelText: 'Add a comment',
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.send),
                                        onPressed: _addComment,
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (Api().auth.currentUser == null) const PromoFooter(),
              ],
            );
          }
        },
      ),
    );
  }
}
