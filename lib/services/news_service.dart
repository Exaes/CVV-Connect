import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/news_model.dart';

class NewsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collection reference
  CollectionReference get _newsCollection => _firestore.collection('news');

  // Get all news articles (for users)
  Stream<List<NewsArticle>> getNewsArticles({bool activeOnly = true}) {
    Query query = _newsCollection.orderBy('publishedAt', descending: true);
    
    if (activeOnly) {
      query = query.where('isActive', isEqualTo: true);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => NewsArticle.fromFirestore(doc)).toList();
    });
  }

  // Get all news for admin
  Stream<List<NewsArticle>> getAllNewsForAdmin() {
    return _newsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => NewsArticle.fromFirestore(doc)).toList();
    });
  }

  // Get breaking news
  Stream<List<NewsArticle>> getBreakingNews() {
    return _newsCollection
        .where('isBreaking', isEqualTo: true)
        .where('isActive', isEqualTo: true)
        .orderBy('publishedAt', descending: true)
        .limit(3)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => NewsArticle.fromFirestore(doc)).toList();
    });
  }

  // Get news by category
  Stream<List<NewsArticle>> getNewsByCategory(String category) {
    return _newsCollection
        .where('category', isEqualTo: category)
        .where('isActive', isEqualTo: true)
        .orderBy('publishedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => NewsArticle.fromFirestore(doc)).toList();
    });
  }

  // Get recent news (limited)
  Stream<List<NewsArticle>> getRecentNews({int limit = 5}) {
    return _newsCollection
        .where('isActive', isEqualTo: true)
        .orderBy('publishedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => NewsArticle.fromFirestore(doc)).toList();
    });
  }

  // Get news article by ID
  Future<NewsArticle?> getNewsById(String newsId) async {
    try {
      DocumentSnapshot doc = await _newsCollection.doc(newsId).get();
      if (doc.exists) {
        return NewsArticle.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting news article: $e');
      return null;
    }
  }

  // Create new news article (admin only)
  Future<String?> createNews({
    required String title,
    required String content,
    required String summary,
    required String imageUrl,
    required String category,
    bool isBreaking = false,
    DateTime? publishedAt,
    List<String> tags = const [],
  }) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      DocumentReference docRef = await _newsCollection.add({
        'title': title,
        'content': content,
        'summary': summary,
        'imageUrl': imageUrl,
        'category': category,
        'isBreaking': isBreaking,
        'isActive': true,
        'publishedAt': Timestamp.fromDate(publishedAt ?? DateTime.now()),
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': _auth.currentUser!.uid,
        'tags': tags,
      });

      return docRef.id;
    } catch (e) {
      print('Error creating news: $e');
      throw 'Failed to create news: $e';
    }
  }

  // Update news article (admin only)
  Future<void> updateNews(String newsId, Map<String, dynamic> updates) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _newsCollection.doc(newsId).update(updates);
    } catch (e) {
      print('Error updating news: $e');
      throw 'Failed to update news: $e';
    }
  }

  // Delete news article (admin only)
  Future<void> deleteNews(String newsId) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      await _newsCollection.doc(newsId).delete();
    } catch (e) {
      print('Error deleting news: $e');
      throw 'Failed to delete news: $e';
    }
  }

  // Toggle news active status
  Future<void> toggleNewsStatus(String newsId) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      DocumentSnapshot doc = await _newsCollection.doc(newsId).get();
      if (doc.exists) {
        bool currentStatus = (doc.data() as Map<String, dynamic>)['isActive'] ?? true;
        await _newsCollection.doc(newsId).update({
          'isActive': !currentStatus,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error toggling news status: $e');
      throw 'Failed to toggle news status: $e';
    }
  }

  // Toggle breaking news status
  Future<void> toggleBreakingStatus(String newsId) async {
    if (_auth.currentUser == null) {
      throw 'User not authenticated';
    }

    try {
      DocumentSnapshot doc = await _newsCollection.doc(newsId).get();
      if (doc.exists) {
        bool currentStatus = (doc.data() as Map<String, dynamic>)['isBreaking'] ?? false;
        await _newsCollection.doc(newsId).update({
          'isBreaking': !currentStatus,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error toggling breaking status: $e');
      throw 'Failed to toggle breaking status: $e';
    }
  }

  // Search news articles
  Future<List<NewsArticle>> searchNews(String query) async {
    try {
      QuerySnapshot snapshot = await _newsCollection
          .where('isActive', isEqualTo: true)
          .get();

      List<NewsArticle> articles = snapshot.docs
          .map((doc) => NewsArticle.fromFirestore(doc))
          .where((article) =>
              article.title.toLowerCase().contains(query.toLowerCase()) ||
              article.content.toLowerCase().contains(query.toLowerCase()) ||
              article.summary.toLowerCase().contains(query.toLowerCase()) ||
              article.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase())))
          .toList();

      return articles;
    } catch (e) {
      print('Error searching news: $e');
      return [];
    }
  }

  // Get news by tag
  Stream<List<NewsArticle>> getNewsByTag(String tag) {
    return _newsCollection
        .where('tags', arrayContains: tag)
        .where('isActive', isEqualTo: true)
        .orderBy('publishedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => NewsArticle.fromFirestore(doc)).toList();
    });
  }
}