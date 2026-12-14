class BlogComment {
  const BlogComment({
    required this.id,
    required this.authorName,
    required this.text,
    required this.postedAt,
    this.likes = 0,
    this.replies = const [],
  });

  final String id;
  final String authorName;
  final String text;
  final DateTime postedAt;
  final int likes;
  final List<BlogComment> replies;

  BlogComment copyWith({int? likes, List<BlogComment>? replies}) {
    return BlogComment(
      id: id,
      authorName: authorName,
      text: text,
      postedAt: postedAt,
      likes: likes ?? this.likes,
      replies: replies ?? this.replies,
    );
  }
}

enum CommentSort { latest, mostLiked, mostCommented }

class BlogPost {
  const BlogPost({
    required this.id,
    required this.title,
    required this.category,
    required this.content,
    required this.authorName,
    required this.authorDesignation,
    required this.publishedAt,
    this.likes = 0,
    this.views = 0,
    this.rating = 0,
    this.referenceLinks = const [],
    this.comments = const [],
    this.sponsorName,
    this.liked = false,
  });

  final String id;
  final String title;
  final String category;
  final String content;
  final String authorName;
  final String authorDesignation;
  final DateTime publishedAt;
  final int likes;
  final int views;
  final double rating;
  final List<String> referenceLinks;
  final List<BlogComment> comments;
  final String? sponsorName;
  final bool liked;

  bool get isSponsored => sponsorName != null;

  BlogPost copyWith({int? likes, List<BlogComment>? comments, bool? liked}) {
    return BlogPost(
      id: id,
      title: title,
      category: category,
      content: content,
      authorName: authorName,
      authorDesignation: authorDesignation,
      publishedAt: publishedAt,
      likes: likes ?? this.likes,
      views: views,
      rating: rating,
      referenceLinks: referenceLinks,
      comments: comments ?? this.comments,
      sponsorName: sponsorName,
      liked: liked ?? this.liked,
    );
  }
}
