import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/demo_data_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/blog_providers.dart';
import '../../domain/blog_models.dart';
import '../widgets/blog_card.dart';
import 'blog_detail_screen.dart';

class BlogFeedScreen extends ConsumerWidget {
  const BlogFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Health Education'),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: HBSpacing.lg),
              child: Center(child: HBDemoDataBadge()),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Latest'),
              Tab(text: 'Popular'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BlogList(provider: latestPostsProvider),
            _BlogList(provider: recommendedPostsProvider),
          ],
        ),
      ),
    );
  }
}

class _BlogList extends ConsumerWidget {
  const _BlogList({required this.provider});

  final FutureProvider<List<BlogPost>> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(provider);
    return HBAsyncValueView(
      value: posts,
      onRetry: () => ref.invalidate(provider),
      data: (list) {
        if (list.isEmpty) {
          return const HBEmptyState(
            icon: Icons.article_outlined,
            title: 'No articles yet',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(HBSpacing.lg),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final post = list[index];
            return BlogCard(
              post: post,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BlogDetailScreen(postId: post.id),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
