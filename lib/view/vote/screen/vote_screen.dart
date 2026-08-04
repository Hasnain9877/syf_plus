import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/pages/login.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/utils/constant.dart';
import '../provider/vote_provider.dart';
import 'leaderboard_screen.dart';
import 'vote_categories_screen.dart';

class VoteScreen extends StatefulWidget {
  const VoteScreen({super.key});

  @override
  State<VoteScreen> createState() => _VoteScreenState();
}

class _VoteScreenState extends State<VoteScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VoteProvider>().fetchContests();
    });
  }

  Future<bool> _isAuthenticated() async {
    debugPrint('_isAuthenticated: Constant.userID=${Constant.userID}');
    if ((Constant.userID ?? '').isNotEmpty) return true;
    final prefs = await SharedPreferences.getInstance();
    final userid = prefs.getString('userid') ?? '';
    debugPrint('_isAuthenticated: userid from prefs=$userid');
    return userid.isNotEmpty;
  }

  Future<void> _goToHosts(dynamic contest) async {
    debugPrint("_goToHosts called for: ${contest['title']}");
    final isAuth = await _isAuthenticated();
    debugPrint('isAuth result: $isAuth');
    if (!mounted) return;
    if (!isAuth) {
      debugPrint('NOT AUTHENTICATED - going to Login');
      Navigator.push(context, MaterialPageRoute(builder: (_) => Login()));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to continue voting.')),
      );
      return;
    }
    debugPrint('AUTHENTICATED - going to VoteCategoriesScreen');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<VoteProvider>(),
          child: VoteCategoriesScreen(contest: contest),
        ),
      ),
    );
  }

  void _goToLeaderboard(dynamic contest) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<VoteProvider>(),
          child: LeaderboardScreen(
            contestId: (contest['id'] as num).toInt(),
            contestTitle: contest['title']?.toString() ?? '',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: AppBar(
        backgroundColor: colorPrimaryDark,
        surfaceTintColor: transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: white),
        title: Text(
          'Voting Competitions',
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
          if (provider.isLoadingContests) {
            return const Center(
              child: CircularProgressIndicator(color: colorPrimary),
            );
          }

          // ── Error ────────────────────────────────────────────
          if (provider.errorContests.isNotEmpty && provider.contests.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off_rounded, color: gray, size: 56),
                    const SizedBox(height: 16),
                    Text(
                      provider.errorContests,
                      style: TextStyle(
                        color: gray,
                        fontSize: Dimens.textMedium,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => provider.fetchContests(),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorPrimary,
                        foregroundColor: colorPrimaryDark,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // ── Empty ────────────────────────────────────────────
          if (provider.contests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.how_to_vote_outlined, color: gray, size: 64),
                  const SizedBox(height: 16),
                  Text(
                    'No active competitions',
                    style: TextStyle(
                      color: gray,
                      fontSize: Dimens.textDesc,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Check back soon!',
                    style: TextStyle(color: gray, fontSize: Dimens.textSmall),
                  ),
                ],
              ),
            );
          }

          // ── Contest List ─────────────────────────────────────
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            itemCount: provider.contests.length,
            itemBuilder: (context, index) {
              final contest = provider.contests[index];
              return _ContestCard(
                contest: contest,
                provider: provider,
                onViewHosts: () => _goToHosts(contest),
                onLeaderboard: () => _goToLeaderboard(contest),
              );
            },
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Contest Card Widget
// ─────────────────────────────────────────────────────────────────────────────

class _ContestCard extends StatelessWidget {
  final dynamic contest;
  final VoteProvider provider;
  final VoidCallback onViewHosts;
  final VoidCallback onLeaderboard;

  const _ContestCard({
    required this.contest,
    required this.provider,
    required this.onViewHosts,
    required this.onLeaderboard,
  });

  @override
  Widget build(BuildContext context) {
    final String title = contest['title']?.toString() ?? '';
    final String description = contest['description']?.toString() ?? '';
    final String votePrice = provider.formatVotePrice(
      contest['vote_price']?.toString(),
    );
    final String startDate = provider.formatDate(
      contest['start_date']?.toString(),
    );
    final String endDate = provider.formatDate(contest['end_date']?.toString());
    final String remaining = provider.daysRemaining(
      contest['end_date']?.toString(),
    );
    final String? imageUrl = (contest['image'] ?? contest['image_url'])
        ?.toString();

    return GestureDetector(
      onTap: onViewHosts,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: lightBlack,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Banner image (if any) ────────────────────────
            if (imageUrl != null && imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  width: double.infinity,
                  height: 140,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 140,
                    color: secondGray,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: colorPrimary,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 140,
                    color: secondGray,
                    child: const Icon(
                      Icons.how_to_vote_outlined,
                      color: gray,
                      size: 48,
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Title row ──────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            color: white,
                            fontSize: Dimens.textTitle,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StatusBadge(remaining: remaining),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // ── Description ───────────────────────────
                  if (description.isNotEmpty)
                    Text(
                      description,
                      style: TextStyle(
                        color: gray,
                        fontSize: Dimens.textSmall + 1,
                        height: 1.45,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 12),

                  // ── Date range ────────────────────────────
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        color: colorPrimary,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '$startDate  →  $endDate',
                          style: TextStyle(
                            color: gray,
                            fontSize: Dimens.textSmall,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // ── Vote price + Leaderboard btn ──────────
                  Row(
                    children: [
                      const Icon(
                        Icons.monetization_on_outlined,
                        color: colorPrimary,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Vote Price: $votePrice coins',
                        style: TextStyle(
                          color: gray,
                          fontSize: Dimens.textSmall,
                        ),
                      ),
                      const Spacer(),
                      // Leaderboard shortcut
                      GestureDetector(
                        onTap: onLeaderboard,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorAccent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: colorAccent.withValues(alpha: 0.5),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.leaderboard_outlined,
                                color: colorAccent,
                                size: 13,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Leaderboard',
                                style: TextStyle(
                                  color: colorAccent,
                                  fontSize: Dimens.textExtraSmall,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── View Hosts button ─────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: onViewHosts,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorPrimary,
                        foregroundColor: colorPrimaryDark,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'View Nominees  →',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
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

// ─────────────────────────────────────────────────────────────────────────────
// Status Badge ("30 days left" / "Ends today" / "Ended")
// ─────────────────────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final String remaining;
  const _StatusBadge({required this.remaining});

  @override
  Widget build(BuildContext context) {
    if (remaining.isEmpty) return const SizedBox.shrink();

    final bool ended = remaining == 'Ended';
    final bool endsToday = remaining == 'Ends today';
    final Color bg = ended
        ? Colors.red.withValues(alpha: 0.15)
        : endsToday
        ? Colors.orange.withValues(alpha: 0.15)
        : Colors.green.withValues(alpha: 0.12);
    final Color fg = ended
        ? Colors.redAccent
        : endsToday
        ? Colors.orange
        : Colors.green;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.5), width: 0.8),
      ),
      child: Text(
        remaining,
        style: TextStyle(
          color: fg,
          fontSize: Dimens.textExtraSmall,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
