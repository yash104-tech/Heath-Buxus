import '../../domain/blog_models.dart';
import '../../domain/blog_repository.dart';

/// [DEMO DATA] Seeded sample articles for UI preview only.
class MockBlogRepository implements BlogRepository {
  final List<BlogPost> _posts = [
    BlogPost(
      id: 'b1',
      title: 'We need seamless links between mental and physical health care',
      category: 'Mental Health',
      content:
          'It is widely known and accepted that physical activity is good for us — for '
          'our physical, mental, social, and emotional wellbeing. But often people are '
          'isolated from activities or cannot find the right one for them.\n\n'
          'That is the passion behind this piece — helping people be active in an '
          'environment and structure that works for them and their life.',
      authorName: 'Jessica Simpson',
      authorDesignation: 'Psychiatrist',
      publishedAt: DateTime(2026, 2, 2),
      likes: 67,
      views: 1420,
      rating: 4.6,
      comments: [
        BlogComment(
          id: 'c1',
          authorName: 'Anita Michaels',
          text: 'You always give good advice. What would you say to someone just starting out?',
          postedAt: DateTime(2026, 2, 2, 15, 0),
          likes: 4,
        ),
      ],
    ),
    BlogPost(
      id: 'b2',
      title: 'Multi-system inflammatory syndrome in children: what parents should know',
      category: 'COVID-19',
      content:
          'A general overview of what has been publicly reported about multi-system '
          'inflammatory syndrome following viral infection in children, and the kinds '
          'of symptoms that typically prompt a pediatrician visit.',
      authorName: 'Mark Daniel',
      authorDesignation: 'Virologist',
      publishedAt: DateTime(2026, 1, 21),
      likes: 52,
      views: 980,
      rating: 4.2,
    ),
    BlogPost(
      id: 'b3',
      title: 'Understanding your blood pressure readings',
      category: 'High Blood Pressure',
      content:
          'Blood pressure is reported as two numbers — systolic over diastolic. This '
          'article walks through what the standard categories (normal, elevated, '
          'stage 1, stage 2, and hypertensive crisis) generally mean, and why trends '
          'over time matter more than any single reading.',
      authorName: 'Dr. R. Fernandes',
      authorDesignation: 'Cardiologist',
      publishedAt: DateTime(2026, 3, 5),
      likes: 103,
      views: 2210,
      rating: 4.8,
    ),
    BlogPost(
      id: 'b4',
      title: 'Living well with diabetes: daily habits that help',
      category: 'Diabetes',
      content:
          'Small, consistent habits — regular meal timing, monitoring, light activity '
          'after meals — tend to matter more for day-to-day glucose stability than any '
          'single dramatic change.',
      authorName: 'Dr. Priya Nair',
      authorDesignation: 'Endocrinologist',
      publishedAt: DateTime(2026, 1, 10),
      likes: 88,
      views: 1765,
      rating: 4.5,
    ),
    BlogPost(
      id: 'b5',
      title: 'Choosing a daily multivitamin: what the label actually tells you',
      category: 'General Health',
      content:
          'A guide to reading supplement labels, written in partnership with a wellness '
          'brand. Always discuss new supplements with your doctor, especially if you '
          'take other medications.',
      authorName: 'Health Buxus Editorial Team',
      authorDesignation: 'Editorial',
      publishedAt: DateTime(2026, 2, 18),
      likes: 21,
      views: 640,
      rating: 3.9,
      sponsorName: 'Sample Wellness Co.',
    ),
  ];

  @override
  Future<List<BlogPost>> latest() async {
    await Future.delayed(const Duration(milliseconds: 200));
    final sorted = [..._posts]
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return sorted;
  }

  @override
  Future<List<BlogPost>> recommended() async {
    await Future.delayed(const Duration(milliseconds: 200));
    final sorted = [..._posts]..sort((a, b) => b.likes.compareTo(a.likes));
    return sorted;
  }

  @override
  Future<BlogPost?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      return _posts.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<BlogPost> toggleLike(String id) async {
    final index = _posts.indexWhere((p) => p.id == id);
    final post = _posts[index];
    final updated = post.copyWith(
      liked: !post.liked,
      likes: post.liked ? post.likes - 1 : post.likes + 1,
    );
    _posts[index] = updated;
    return updated;
  }

  @override
  Future<BlogPost> addComment(String postId, String text) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    final post = _posts[index];
    final comment = BlogComment(
      id: 'c${DateTime.now().microsecondsSinceEpoch}',
      authorName: 'You',
      text: text,
      postedAt: DateTime.now(),
    );
    final updated = post.copyWith(comments: [...post.comments, comment]);
    _posts[index] = updated;
    return updated;
  }
}
