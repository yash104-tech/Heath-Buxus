import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../application/blog_providers.dart';

class BlogDetailScreen extends ConsumerStatefulWidget {
  const BlogDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<BlogDetailScreen> createState() => _BlogDetailScreenState();
}

class _BlogDetailScreenState extends ConsumerState<BlogDetailScreen> {
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final postAsync = ref.watch(blogPostControllerProvider(widget.postId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Article')),
      body: HBAsyncValueView(
        value: postAsync,
        data: (post) {
          if (post == null) {
            return const HBEmptyState(
              icon: Icons.error_outline,
              title: 'Article not found',
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(HBSpacing.lg),
                  children: [
                    Row(
                      children: [
                        Chip(label: Text(post.category)),
                        if (post.isSponsored) ...[
                          const SizedBox(width: HBSpacing.sm),
                          Chip(
                            label: Text('Sponsored • ${post.sponsorName}'),
                            backgroundColor: HBColors.amber500.withValues(
                              alpha: 0.15,
                            ),
                            labelStyle: const TextStyle(
                              color: HBColors.amber500,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: HBSpacing.md),
                    Text(post.title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: HBSpacing.md),
                    Row(
                      children: [
                        CircleAvatar(child: Text(post.authorName[0])),
                        const SizedBox(width: HBSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.authorName,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                post.authorDesignation,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${post.views} views',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: HBSpacing.lg),
                    Text(post.content, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: HBSpacing.lg),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            post.liked ? Icons.favorite : Icons.favorite_border,
                            color: HBColors.danger,
                          ),
                          onPressed: () => ref
                              .read(
                                blogPostControllerProvider(widget.postId)
                                    .notifier,
                              )
                              .toggleLike(),
                        ),
                        Text('${post.likes}'),
                      ],
                    ),
                    const Divider(height: HBSpacing.xxl),
                    Text(
                      'Comments (${post.comments.length})',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: HBSpacing.md),
                    for (final comment in post.comments)
                      Padding(
                        padding: const EdgeInsets.only(bottom: HBSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              comment.authorName,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(comment.text),
                            Text(
                              '${comment.postedAt.hour}:${comment.postedAt.minute.toString().padLeft(2, '0')}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(HBSpacing.lg),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: const InputDecoration(
                            hintText: 'Add a comment',
                          ),
                        ),
                      ),
                      const SizedBox(width: HBSpacing.sm),
                      IconButton.filled(
                        icon: const Icon(Icons.send),
                        onPressed: () {
                          ref
                              .read(
                                blogPostControllerProvider(widget.postId)
                                    .notifier,
                              )
                              .addComment(_commentController.text);
                          _commentController.clear();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
