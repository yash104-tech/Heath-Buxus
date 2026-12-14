import 'blog_models.dart';

/// Boundary for the blog/health-education feed. A real implementation
/// would call the Health Buxus content API, with "Popular/Recommended"
/// personalized using the user's medical history and family history —
/// that personalization logic is a future integration point and is NOT
/// implemented by [MockBlogRepository], which just sorts by likes.
abstract interface class BlogRepository {
  Future<List<BlogPost>> latest();
  Future<List<BlogPost>> recommended();
  Future<BlogPost?> getById(String id);
  Future<BlogPost> toggleLike(String id);
  Future<BlogPost> addComment(String postId, String text);
}
