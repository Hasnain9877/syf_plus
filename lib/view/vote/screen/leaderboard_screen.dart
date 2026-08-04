import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '/utils/color.dart';
import '/utils/dimens.dart';
import '../provider/vote_provider.dart';

class LeaderboardScreen extends StatefulWidget {
  final int contestId;
  final String contestTitle;

  const LeaderboardScreen({
    super.key,
    required this.contestId,
    required this.contestTitle,
  });

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VoteProvider>().fetchLeaderboard(widget.contestId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: AppBar(
        backgroundColor: colorPrimaryDark,
        surfaceTintColor: transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: white),
        centerTitle: true,
        title: Text(
          'Leaderboard',
          style: TextStyle(
            color: white,
            fontSize: Dimens.textTitle,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Consumer<VoteProvider>(
        builder: (context, provider, _) {
          // ── Loading ──────────────────────────────────────────
          if (provider.isLoadingLeaderboard) {
            return const Center(
              child: CircularProgressIndicator(color: colorPrimary),
            );
          }

          // ── Error ────────────────────────────────────────────
          if (provider.errorLeaderboard.isNotEmpty &&
              provider.leaderboard.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off_rounded, color: gray, size: 56),
                    const SizedBox(height: 16),
                    Text(
                      provider.errorLeaderboard,
                      style: TextStyle(
                        color: gray,
                        fontSize: Dimens.textMedium,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () =>
                          provider.fetchLeaderboard(widget.contestId),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorPrimary,
                        foregroundColor: colorPrimaryDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // ── Empty ────────────────────────────────────────────
          if (provider.leaderboard.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.emoji_events_outlined,
                    color: gray,
                    size: 64,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No results yet.',
                    style: TextStyle(
                      color: gray,
                      fontSize: Dimens.textDesc,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Be the first to vote!',
                    style: TextStyle(color: gray, fontSize: Dimens.textSmall),
                  ),
                ],
              ),
            );
          }

          // ── Leaderboard ──────────────────────────────────────
          final int totalVotes = provider.getTotalVotes(provider.leaderboard);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              // Header card
              _LeaderboardHeader(
                title: widget.contestTitle,
                totalVotes: totalVotes,
              ),
              const SizedBox(height: 16),

              // Top 3 Podium (if enough contestants)
              if (provider.leaderboard.length >= 3)
                _PodiumRow(leaderboard: provider.leaderboard),
              const SizedBox(height: 16),

              // Full ranked list
              Text(
                'Full Rankings',
                style: TextStyle(
                  color: white,
                  fontSize: Dimens.textBig,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ...List.generate(provider.leaderboard.length, (index) {
                final host = provider.leaderboard[index];
                return _LeaderboardItem(
                  rank: index + 1,
                  host: host,
                  totalVotes: totalVotes,
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header Card
// ─────────────────────────────────────────────────────────────────────────────

class _LeaderboardHeader extends StatelessWidget {
  final String title;
  final int totalVotes;

  const _LeaderboardHeader({required this.title, required this.totalVotes});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorPrimary.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events, color: colorPrimary, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: white,
                    fontSize: Dimens.textTitle,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Total votes: $totalVotes',
                  style: TextStyle(color: gray, fontSize: Dimens.textSmall),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Top 3 Podium Row
// ─────────────────────────────────────────────────────────────────────────────

class _PodiumRow extends StatelessWidget {
  final List<dynamic> leaderboard;

  const _PodiumRow({required this.leaderboard});

  @override
  Widget build(BuildContext context) {
    // rank2, rank1, rank3 order for visual podium
    final dynamic rank1 = leaderboard[0];
    final dynamic rank2 = leaderboard[1];
    final dynamic rank3 = leaderboard.length > 2 ? leaderboard[2] : null;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: lightBlack,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Rank 2 (Silver)
          Expanded(
            child: _PodiumItem(
              host: rank2,
              rank: 2,
              height: 90,
              medalColor: const Color(0xFFC0C0C0),
            ),
          ),
          // Rank 1 (Gold — tallest)
          Expanded(
            child: _PodiumItem(
              host: rank1,
              rank: 1,
              height: 120,
              medalColor: const Color(0xFFFFD700),
            ),
          ),
          // Rank 3 (Bronze)
          if (rank3 != null)
            Expanded(
              child: _PodiumItem(
                host: rank3,
                rank: 3,
                height: 72,
                medalColor: const Color(0xFFCD7F32),
              ),
            )
          else
            const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  final dynamic host;
  final int rank;
  final double height;
  final Color medalColor;

  const _PodiumItem({
    required this.host,
    required this.rank,
    required this.height,
    required this.medalColor,
  });

  String get _rankEmoji {
    switch (rank) {
      case 1:
        return '🏆';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '$rank';
    }
  }

  @override
  Widget build(BuildContext context) {
    final String name = host['name']?.toString() ?? '';
    final int votes = (host['total_votes'] as num?)?.toInt() ?? 0;
    final String? imageUrl = host['image_url']?.toString();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Medal / emoji
        Text(_rankEmoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 6),

        // Avatar
        _SmallAvatar(name: name, imageUrl: imageUrl, size: 46),
        const SizedBox(height: 6),

        // Name
        Text(
          name,
          style: TextStyle(
            color: white,
            fontSize: Dimens.textExtraSmall,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        // Votes
        Text(
          '$votes votes',
          style: TextStyle(color: medalColor, fontSize: Dimens.textExtraSmall),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),

        // Podium block
        Container(
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: medalColor.withValues(alpha: 0.18),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            border: Border.all(
              color: medalColor.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            '#$rank',
            style: TextStyle(
              color: medalColor,
              fontSize: Dimens.textBig,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Full Ranked List Item
// ─────────────────────────────────────────────────────────────────────────────

class _LeaderboardItem extends StatelessWidget {
  final int rank;
  final dynamic host;
  final int totalVotes;

  const _LeaderboardItem({
    required this.rank,
    required this.host,
    required this.totalVotes,
  });

  Widget _rankWidget() {
    switch (rank) {
      case 1:
        return const Text('🏆', style: TextStyle(fontSize: 22));
      case 2:
        return const Text('🥈', style: TextStyle(fontSize: 22));
      case 3:
        return const Text('🥉', style: TextStyle(fontSize: 22));
      default:
        return Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: secondGray, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            '$rank',
            style: TextStyle(
              color: white,
              fontSize: Dimens.textSmall,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
    }
  }

  Color get _rankAccent {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFC0C0C0);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return gray;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String name = host['name']?.toString() ?? '';
    final String description = host['description']?.toString() ?? '';
    final int votes = (host['total_votes'] as num?)?.toInt() ?? 0;
    final String? imageUrl = host['image_url']?.toString();
    final double progress = (totalVotes > 0)
        ? (votes / totalVotes).clamp(0.0, 1.0)
        : 0.0;
    final bool isTop3 = rank <= 3;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: lightBlack,
        borderRadius: BorderRadius.circular(12),
        border: isTop3
            ? Border.all(color: _rankAccent.withValues(alpha: 0.4), width: 1)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Rank
          SizedBox(width: 36, child: Center(child: _rankWidget())),
          const SizedBox(width: 10),

          // Avatar
          _SmallAvatar(name: name, imageUrl: imageUrl, size: 44),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + vote count
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: TextStyle(
                          color: white,
                          fontSize: Dimens.textMedium,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$votes votes',
                      style: TextStyle(
                        color: _rankAccent,
                        fontSize: Dimens.textSmall,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                // Description
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      color: gray,
                      fontSize: Dimens.textExtraSmall,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                const SizedBox(height: 6),

                // Progress bar
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: secondGray,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _rankAccent,
                          ),
                          minHeight: 5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${(progress * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: gray,
                        fontSize: Dimens.textExtraSmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Small Avatar helper (used in leaderboard)
// ─────────────────────────────────────────────────────────────────────────────

class _SmallAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;

  const _SmallAvatar({
    required this.name,
    required this.imageUrl,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final String firstLetter = name.isNotEmpty ? name[0].toUpperCase() : '?';

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size),
        child: CachedNetworkImage(
          imageUrl: imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (context, url) =>
              _Fallback(letter: firstLetter, size: size),
          errorWidget: (context, url, error) =>
              _Fallback(letter: firstLetter, size: size),
        ),
      );
    }

    return _Fallback(letter: firstLetter, size: size);
  }
}

class _Fallback extends StatelessWidget {
  final String letter;
  final double size;

  const _Fallback({required this.letter, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colorAccent.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        border: Border.all(color: colorAccent.withValues(alpha: 0.4), width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          color: white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
