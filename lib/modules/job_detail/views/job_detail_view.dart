import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../controllers/job_detail_controller.dart';
import '../widgets/apply_button.dart';
import 'package:flutter_html/flutter_html.dart';

/// Full job detail screen rendered from the [JobModel] received via navigation.
class JobDetailView extends GetView<JobDetailController> {
  const JobDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Obx(() {
        final job = controller.job.value;

        if (job == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return CustomScrollView(
          slivers: [
            // ── Collapsible App Bar ─────────────────────────────────────
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              stretch: true,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.fromLTRB(
                  AppConstants.spacing16,
                  0,
                  AppConstants.spacing16,
                  AppConstants.spacing16,
                ),
                title: Text(
                  job.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    shadows: const [
                      Shadow(blurRadius: 8, color: Colors.black54),
                    ],
                  ),
                ),
                background: _AppBarGradient(
                  colorScheme: colorScheme,
                  companyName: job.companyName,
                ),
                stretchModes: const [
                  StretchMode.zoomBackground,
                  StretchMode.fadeTitle,
                ],
              ),
            ),

            // ── Content ─────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spacing16,
                  AppConstants.spacing24,
                  AppConstants.spacing16,
                  100, // space for the bottom button
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Company + Location Row
                    _InfoRow(
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                      companyName: job.companyName,
                      location: job.location,
                      remote: job.remote,
                    ),

                    const SizedBox(height: AppConstants.spacing24),

                    // Tags
                    if (job.tags.isNotEmpty)
                      _TagRow(tags: job.tags, colorScheme: colorScheme),

                    if (job.tags.isNotEmpty)
                      const SizedBox(height: AppConstants.spacing24),

                    // Section title
                    Text(
                      'Job Description',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacing12),

                    // HTML Description
                    _HtmlDescription(
                      html: job.description,
                      colorScheme: colorScheme,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),

      // ── Fixed Apply Button ──────────────────────────────────────────────
      bottomNavigationBar: Obx(() {
        final job = controller.job.value;
        if (job == null) return const SizedBox.shrink();
        return ApplyButton(jobUrl: job.url);
      }),
    );
  }
}

// ── Private Widgets ───────────────────────────────────────────────────────────

class _AppBarGradient extends StatelessWidget {
  const _AppBarGradient({
    required this.colorScheme,
    required this.companyName,
  });

  final ColorScheme colorScheme;
  final String companyName;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary,
            colorScheme.tertiary,
          ],
        ),
      ),
      child: Align(
        alignment: Alignment.center,
        child: Text(
          companyName.isNotEmpty
              ? companyName.substring(0, companyName.length.clamp(0, 2)).toUpperCase()
              : '?',
          style: TextStyle(
            fontSize: 72,
            fontWeight: FontWeight.w900,
            color: Colors.white.withValues(alpha: 0.15),
            height: 1,
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.colorScheme,
    required this.textTheme,
    required this.companyName,
    required this.location,
    required this.remote,
  });

  final ColorScheme colorScheme;
  final TextTheme textTheme;
  final String companyName;
  final String location;
  final bool remote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacing16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.business_rounded, size: 18, color: colorScheme.primary),
              const SizedBox(width: AppConstants.spacing8),
              Expanded(
                child: Text(
                  companyName,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing8),
          Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppConstants.spacing8),
              Expanded(
                child: Text(
                  location,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (remote)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.tertiaryContainer,
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusSmall),
                  ),
                  child: Text(
                    '🌐 Remote',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onTertiaryContainer,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({required this.tags, required this.colorScheme});
  final List<String> tags;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppConstants.spacing8,
      runSpacing: AppConstants.spacing8,
      children: tags
          .take(8)
          .map(
            (tag) => Chip(
              label: Text(
                tag,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
              backgroundColor: colorScheme.secondaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              side: BorderSide.none,
            ),
          )
          .toList(),
    );
  }
}

class _HtmlDescription extends StatelessWidget {
  const _HtmlDescription({
    required this.html,
    required this.colorScheme,
  });

  final String html;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (html.trim().isEmpty) {
      return Text(
        'No description available.',
        style: textTheme.bodyMedium
            ?.copyWith(color: colorScheme.onSurfaceVariant),
      );
    }

    return Html(
      data: html,
      style: {
        'body': Style(
          fontSize: FontSize(15),
          color: colorScheme.onSurface,
          lineHeight: LineHeight.number(1.6),
          fontFamily: 'Outfit',
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
        ),
        'h1, h2, h3': Style(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        'a': Style(
          color: colorScheme.primary,
          textDecoration: TextDecoration.underline,
        ),
        'ul, ol': Style(
          margin: Margins.only(left: 16),
        ),
        'li': Style(
          margin: Margins.only(bottom: 4),
        ),
        'strong, b': Style(
          fontWeight: FontWeight.w700,
        ),
        'p': Style(
          margin: Margins.only(bottom: 8),
        ),
      },
    );
  }
}
