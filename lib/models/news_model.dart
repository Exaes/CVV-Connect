import 'package:cloud_firestore/cloud_firestore.dart';

class NewsArticle {
  final String id;
  final String title;
  final String content;
  final String summary;
  final String imageUrl;
  final String category;
  final bool isBreaking;
  final bool isActive;
  final DateTime publishedAt;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String createdBy; // Admin user ID
  final List<String> tags;

  NewsArticle({
    required this.id,
    required this.title,
    required this.content,
    required this.summary,
    required this.imageUrl,
    required this.category,
    this.isBreaking = false,
    this.isActive = true,
    required this.publishedAt,
    required this.createdAt,
    this.updatedAt,
    required this.createdBy,
    this.tags = const [],
  });

  // Convert from Firestore document
  factory NewsArticle.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return NewsArticle(
      id: doc.id,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      summary: data['summary'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      category: data['category'] ?? '',
      isBreaking: data['isBreaking'] ?? false,
      isActive: data['isActive'] ?? true,
      publishedAt: (data['publishedAt'] as Timestamp).toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null 
          ? (data['updatedAt'] as Timestamp).toDate() 
          : null,
      createdBy: data['createdBy'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'content': content,
      'summary': summary,
      'imageUrl': imageUrl,
      'category': category,
      'isBreaking': isBreaking,
      'isActive': isActive,
      'publishedAt': Timestamp.fromDate(publishedAt),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'createdBy': createdBy,
      'tags': tags,
    };
  }

  // Copy with changes
  NewsArticle copyWith({
    String? id,
    String? title,
    String? content,
    String? summary,
    String? imageUrl,
    String? category,
    bool? isBreaking,
    bool? isActive,
    DateTime? publishedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    List<String>? tags,
  }) {
    return NewsArticle(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      summary: summary ?? this.summary,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      isBreaking: isBreaking ?? this.isBreaking,
      isActive: isActive ?? this.isActive,
      publishedAt: publishedAt ?? this.publishedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      tags: tags ?? this.tags,
    );
  }
}