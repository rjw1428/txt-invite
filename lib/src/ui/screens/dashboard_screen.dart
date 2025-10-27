import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:txt_invite/src/models/event.dart';
import 'package:txt_invite/src/models/paginated_result.dart';
import 'package:txt_invite/src/services/api.dart';
import 'package:txt_invite/src/ui/screens/create_event_screen.dart';
import 'package:txt_invite/src/ui/widgets/app_drawer.dart';
import 'package:txt_invite/src/ui/widgets/event_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<_EventsListState> _upcomingEventsKey = GlobalKey<_EventsListState>();

  Future<PaginatedResult<Event>> fetchCurrentEvents(DocumentSnapshot? lastDocument) async {
    final user = Api().auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }
    final currentUserId = user.id;
    final now = DateTime.now();
    final result = await Api().events.getActiveEvents(currentUserId, now, lastDocument);
    return result;
  }

  Future<PaginatedResult<Event>> fetchPastEvents(DocumentSnapshot? lastDocument) async {
    final user = Api().auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }
    final currentUserId = user.id;
    final now = DateTime.now();
    final result = await Api().events.getEventHistory(currentUserId, now, lastDocument);
    return result;
  }

  Future<void> _refreshFCMToken() async {
    final userId = Api().auth.currentUser?.id;
    if (userId == null) {
      return;
    }
    final user = await Api().auth.getUserProfile(userId);
    if (user == null) {
      return;
    }
    final fcmToken = await Api().notifications.getDeviceToken(userId);
    if (fcmToken != null && fcmToken != user.fcmToken) {
      await Api().notifications.updateFcmToken(userId, fcmToken);
    }
  }

  @override
  void initState() {
    super.initState();
    _refreshFCMToken();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard'),
          bottom: const TabBar(tabs: [Tab(text: 'Upcoming Events'), Tab(text: 'Event History')]),
        ),
        body: TabBarView(
          children: [
            _EventsList(key: _upcomingEventsKey, fetchEvents: fetchCurrentEvents),
            _EventsList(fetchEvents: fetchPastEvents),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder:
                    (context) => CreateEventScreen(
                      onComplete: () {
                        _upcomingEventsKey.currentState?.refresh();
                      },
                    ),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
        drawer: const AppDrawer(),
      ),
    );
  }
}

class _EventsList extends StatefulWidget {
  const _EventsList({super.key, required this.fetchEvents});

  final Future<PaginatedResult<Event>> Function(DocumentSnapshot?) fetchEvents;

  @override
  State<_EventsList> createState() => _EventsListState();
}

class _EventsListState extends State<_EventsList> {
  final List<Event> _events = [];
  DocumentSnapshot? _lastDocument;
  bool _isLoading = false;
  bool _isAllLoaded = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchEvents();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200 && !_isLoading) {
        _fetchEvents();
      }
    });
  }

  Future<void> _fetchEvents() async {
    if (_isLoading || _isAllLoaded) return;

    setState(() {
      _isLoading = true;
    });

    final result = await widget.fetchEvents(_lastDocument);

    if (result.results.isEmpty) {
      setState(() {
        _isAllLoaded = true;
        _isLoading = false;
      });
      return;
    }

    if (mounted) {
      setState(() {
        _events.addAll(result.results);
        _lastDocument = result.lastDocument;
        _isLoading = false;
      });
    }
  }

  void refresh() {
    if (mounted) {
      setState(() {
        _events.clear();
        _lastDocument = null;
        _isAllLoaded = false;
      });
    }
    _fetchEvents();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_events.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return _events.isEmpty && _isAllLoaded
        ? const Center(child: Text('No events found'))
        : RefreshIndicator(
          onRefresh: () async {
            refresh();
          },
          child: ListView.builder(
            controller: _scrollController,
            itemCount: _events.length + (_isLoading ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == _events.length) {
                return const Center(child: CircularProgressIndicator());
              }
              final event = _events[index];
              return EventCard(
                event: event,
                onUpdate: () {
                  refresh();
                },
              );
            },
          ),
        );
  }
}
