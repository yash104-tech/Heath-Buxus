import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_blog_repository.dart';
import '../domain/blog_models.dart';
import '../domain/blog_repository.dart';

final blogRepositoryProvider = Provider<BlogRepository>(
  (ref) => MockBlogRepository(),
);

final latestPostsProvider = FutureProvider<List<BlogPost>>((ref) {
  return ref.watch(blogRepositoryProvider).latest();
});

final recommendedPostsProvider = FutureProvider<List<BlogPost>>((ref) {
  return ref.watch(blogRepositoryProvider).recommended();
});

final blogPostByIdProvider = FutureProvider.family<BlogPost?, String>((
  ref,
  id,
) {
  return ref.watch(blogRepositoryProvider).getById(id);
});

class BlogPostController extends FamilyAsyncNotifier<BlogPost?, String> {
  @override
  Future<BlogPost?> build(String arg) {
    return ref.read(blogRepositoryProvider).getById(arg);
  }

  Future<void> toggleLike() async {
    final repo = ref.read(blogRepositoryProvider);
    state = AsyncData(await repo.toggleLike(arg));
  }

  Future<void> addComment(String text) async {
    if (text.trim().isEmpty) return;
    final repo = ref.read(blogRepositoryProvider);
    state = AsyncData(await repo.addComment(arg, text.trim()));
  }
}

final blogPostControllerProvider =
    AsyncNotifierProvider.family<BlogPostController, BlogPost?, String>(
      BlogPostController.new,
    );
