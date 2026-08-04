import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '/utils/color.dart';
import '/utils/dimens.dart';
import '../provider/vote_provider.dart';
import '../model/voting_category_model.dart';
import 'contest_hosts_screen.dart';

class VoteCategoriesScreen extends StatefulWidget {
  final dynamic contest;

  const VoteCategoriesScreen({super.key, required this.contest});

  @override
  State<VoteCategoriesScreen> createState() => _VoteCategoriesScreenState();
}

class _VoteCategoriesScreenState extends State<VoteCategoriesScreen> {
  bool _autoNavigated = false;

  @override
  void initState() {
    debugPrint(
      'VoteCategoriesScreen initState called '
      'for contest: ${widget.contest}',
    );
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<VoteProvider>();
      final int contestId = (widget.contest['id'] as num).toInt();
      provider.resetCategories();
      provider.fetchCategories(contestId);
    });
  }

  void _goToHosts({int? categoryId, String? categoryName}) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<VoteProvider>(),
          child: ContestHostsScreen(
            contest: widget.contest,
            categoryId: categoryId,
            categoryName: categoryName,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        title: Text(
          'Select Category',
          style: TextStyle(
            color: Colors.white,
            fontSize: Dimens.textTitle,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Stack(
        children: [
          Consumer<VoteProvider>(
            builder: (context, provider, _) {
              // ── Loading State ───────────────────────────────────
              if (provider.categoriesLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: colorPrimary),
                );
              }

              // ── Error State ─────────────────────────────────────
              if (provider.categoriesError.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          provider.categoriesError,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorPrimary,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () => provider.fetchCategories(
                            (widget.contest['id'] as num).toInt(),
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // ── Auto-navigate when empty ─────────────────────────
              if (provider.categories.isEmpty) {
                if (!_autoNavigated) {
                  _autoNavigated = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _goToHosts();
                  });
                }
                return const Center(
                  child: CircularProgressIndicator(color: colorPrimary),
                );
              }

              // ── Categories Grid ─────────────────────────────────
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.82,
                ),
                itemCount: provider.categories.length,
                itemBuilder: (context, index) {
                  final category = provider.categories[index];
                  return _CategoryCard(
                    category: category,
                    onTap: () => _goToHosts(
                      categoryId: category.id,
                      categoryName: category.name,
                    ),
                  );
                },
              );
            },
          ),
          // Positioned(
          //   top: 0,
          //   left: 0,
          //   right: 0,
          //   child: Container(
          //     color: Colors.red,
          //     padding: const EdgeInsets.all(8),
          //     child: const Text(
          //       'CATEGORY SCREEN IS OPEN',
          //       style: TextStyle(
          //           color: Colors.white, fontWeight: FontWeight.bold),
          //       textAlign: TextAlign.center,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category Card
// ─────────────────────────────────────────────────────────────────────────────

class _CategoryCard extends StatelessWidget {
  final VotingCategoryModel category;
  final VoidCallback onTap;

  const _CategoryCard({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final String? imageUrl = category.image;
    final String firstLetter = category.name.isNotEmpty
        ? category.name[0].toUpperCase()
        : '?';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Image / Placeholder ──────────────────────────
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            _ImagePlaceholder(letter: firstLetter),
                        errorWidget: (context, url, error) =>
                            _ImagePlaceholder(letter: firstLetter),
                      )
                    : _ImagePlaceholder(letter: firstLetter),
              ),
            ),

            // ── Name + Nominees count ────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: Dimens.textDesc,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${category.totalNominees} nominees',
                    style: TextStyle(color: gray, fontSize: Dimens.textSmall),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final String letter;

  const _ImagePlaceholder({required this.letter});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF2A2A2A),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: const TextStyle(
          color: colorPrimary,
          fontSize: 36,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
