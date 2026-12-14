import 'package:flutter/material.dart';

import '../../../../app/theme/color_tokens.dart';
import '../../../../app/theme/spacing_tokens.dart';
import '../../domain/blog_models.dart';

class BlogCard extends StatelessWidget {
  const BlogCard({super.key, required this.post, required this.onTap});

  final BlogPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: HBSpacing.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(HBSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: HBColors.teal100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.image_outlined,
                  size: 36,
                  color: HBColors.teal500,
                ),
              ),
              const SizedBox(height: HBSpacing.md),
              Row(
                children: [
                  Chip(
                    label: Text(
                      post.category,
                      style: theme.textTheme.labelMedium,
                    ),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  if (post.isSponsored) ...[
                    const SizedBox(width: HBSpacing.sm),
                    Chip(
                      label: const Text('Sponsored'),
                      backgroundColor: HBColors.amber500.withValues(
                        alpha: 0.15,
                      ),
                      labelStyle: const TextStyle(
                        color: HBColors.amber500,
                        fontWeight: FontWeight.w700,
                      ),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                  const Spacer(),
                  Text(
                    '${post.publishedAt.day}/${post.publishedAt.month}/${post.publishedAt.year}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: HBSpacing.sm),
              Text(
                post.title,
                style: theme.textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: HBSpacing.sm),
              Row(
                children: [
                  CircleAvatar(radius: 12, child: Text(post.authorName[0])),
                  const SizedBox(width: HBSpacing.sm),
                  Expanded(
                    child: Text(
                      '${post.authorName} • ${post.authorDesignation}',
                      style: theme.textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    post.liked ? Icons.favorite : Icons.favorite_border,
                    size: 16,
                    color: HBColors.danger,
                  ),
                  const SizedBox(width: 2),
                  Text('${post.likes}', style: theme.textTheme.bodySmall),
                  const SizedBox(width: HBSpacing.sm),
                  const Icon(Icons.comment_outlined, size: 16),
                  const SizedBox(width: 2),
                  Text(
                    '${post.comments.length}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
