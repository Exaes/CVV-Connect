import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event_model.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection reference
  CollectionReference get _eventsCollection => _firestore.collection('events');

  // Get all events (for users)
  Stream<List<Event>> getEvents({bool activeOnly = true}) {
    Query query = _eventsCollection.orderBy('date', descending: false);
    
    if (activeOnly) {
      query = query.where('isActive', isEqualTo: true);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Event.fromFirestore(doc)).toList();
    });
  }

  // Get events for admin (all events)
  Stream<List<Event>> getAllEventsForAdmin() {
    return _eventsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Event.fromFirestore(doc)).toList();
    });
  }

  // Get event by ID
  Future<Event?> getEventById(String eventId) async {
    try {
      DocumentSnapshot doc = await _eventsCollection.doc(eventId).get();
      if (doc.exists) {
        return Event.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting event: $e');
      return null;
    }
  }

  // Create new event (admin only)
  Future<String?> createEvent({
    required String title,
    required String description,
    required String imageUrl,
    required DateTime date,
    required String location,
    required String category,
  }) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      DocumentReference docRef = await _eventsCollection.add({
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
        'date': Timestamp.fromDate(date),
        'location': location,
        'category': category,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': _auth.currentUser!.uid,
      });

      return docRef.id;
    } catch (e) {
      print('Error creating event: $e');
      throw 'Failed to create event: $e';
    }
  }

  // Update event (admin only)
  Future<void> updateEvent(String eventId, Map<String, dynamic> updates) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _eventsCollection.doc(eventId).update(updates);
    } catch (e) {
      print('Error updating event: $e');
      throw 'Failed to update event: $e';
    }
  }

  // Delete event (admin only)
  Future<void> deleteEvent(String eventId) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      await _eventsCollection.doc(eventId).delete();
    } catch (e) {
      print('Error deleting event: $e');
      throw 'Failed to delete event: $e';
    }
  }

  // Toggle event active status
  Future<void> toggleEventStatus(String eventId) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      DocumentSnapshot doc = await _eventsCollection.doc(eventId).get();
      if (doc.exists) {
        bool currentStatus = (doc.data() as Map<String, dynamic>)['isActive'] ?? true;
        await _eventsCollection.doc(eventId).update({
          'isActive': !currentStatus,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error toggling event status: $e');
      throw 'Failed to toggle event status: $e';
    }
  }

  // Get events by category
  Stream<List<Event>> getEventsByCategory(String category) {
    return _eventsCollection
        .where('category', isEqualTo: category)
        .where('isActive', isEqualTo: true)
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Event.fromFirestore(doc)).toList();
    });
  }

  // Get upcoming events
  Stream<List<Event>> getUpcomingEvents({int limit = 5}) {
    DateTime now = DateTime.now();
    return _eventsCollection
        .where('date', isGreaterThan: Timestamp.fromDate(now))
        .where('isActive', isEqualTo: true)
        .orderBy('date', descending: false)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Event.fromFirestore(doc)).toList();
    });
  }

  // Search events
  Future<List<Event>> searchEvents(String query) async {
    try {
      // Note: Firestore doesn't support full-text search natively
      // You might want to use Algolia or implement a simple solution
      QuerySnapshot snapshot = await _eventsCollection
          .where('isActive', isEqualTo: true)
          .get();

      List<Event> events = snapshot.docs
          .map((doc) => Event.fromFirestore(doc))
          .where((event) =>
              event.title.toLowerCase().contains(query.toLowerCase()) ||
              event.description.toLowerCase().contains(query.toLowerCase()) ||
              event.category.toLowerCase().contains(query.toLowerCase()))
          .toList();

      return events;
    } catch (e) {
      print('Error searching events: $e');
      return [];
    }
  }
}