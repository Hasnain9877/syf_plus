import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:async';
import '/pages/login.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/utils/constant.dart';
import '../provider/vote_provider.dart';
import 'leaderboard_screen.dart';

class ContestHostsScreen extends StatefulWidget {
  final dynamic contest;
  final int? categoryId;
  final String? categoryName;

  const ContestHostsScreen({
    super.key,
    required this.contest,
    this.categoryId,
    this.categoryName,
  });

  @override
  State<ContestHostsScreen> createState() => _ContestHostsScreenState();
}

class _ContestHostsScreenState extends State<ContestHostsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final int contestId = (widget.contest['id'] as num).toInt();
      context.read<VoteProvider>().fetchHosts(
        contestId,
        categoryId: widget.categoryId,
      );
    });
  }

  void _goToLeaderboard() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<VoteProvider>(),
          child: LeaderboardScreen(
            contestId: (widget.contest['id'] as num).toInt(),
            contestTitle: widget.contest['title']?.toString() ?? '',
          ),
        ),
      ),
    );
  }

  void _showVoteBottomSheet(dynamic host) {
    showModalBottomSheet(
      context: context,
      backgroundColor: colorPrimaryDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<VoteProvider>(),
        child: _VoteBottomSheet(
          contest: widget.contest,
          host: host,
          onSuccess: () {
            final int contestId = (widget.contest['id'] as num).toInt();
            context.read<VoteProvider>().fetchHosts(
              contestId,
              categoryId: widget.categoryId,
            );
          },
        ),
      ),
    );
  }

  String _shareText(dynamic host) {
    final name = host['name']?.toString() ?? 'this nominee';
    final competition = widget.contest['title']?.toString() ?? 'this competition';
    final category = host['category_name']?.toString();
    final url = host['share_url']?.toString() ??
        'https://sautiyafaraja.com/public/vote/nominee/${host['id']}';
    final categoryText = (category != null && category.isNotEmpty)
        ? ' in $category'
        : '';
    return 'Vote for $name$categoryText in $competition on SYF Plus.\n\n$url';
  }

  Future<void> _shareExternally(dynamic host) async {
    await SharePlus.instance.share(ShareParams(text: _shareText(host)));
  }

  Future<void> _shareToFollowers(dynamic host) async {
    final result = await context.read<VoteProvider>().shareNomineeToFollowers(
      (host['id'] as num).toInt(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.$2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String contestTitle =
        widget.contest['title']?.toString() ?? 'Competition Nominees';
    final String title = (widget.categoryName ?? '').trim().isNotEmpty
        ? '${widget.categoryName} Nominees'
        : contestTitle;

    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: AppBar(
        backgroundColor: colorPrimaryDark,
        surfaceTintColor: transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: white),
        centerTitle: true,
        title: Text(
          title,
          style: TextStyle(
            color: white,
            fontSize: Dimens.textTitle,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.leaderboard_outlined,
              color: colorPrimary,
              size: 22,
            ),
            onPressed: _goToLeaderboard,
            tooltip: 'Leaderboard',
          ),
        ],
      ),
      body: Consumer<VoteProvider>(
        builder: (context, provider, _) {
          // ── Loading ──────────────────────────────────────────
          if (provider.isLoadingHosts) {
            return const Center(
              child: CircularProgressIndicator(color: colorPrimary),
            );
          }

          // ── Error ────────────────────────────────────────────
          if (provider.errorHosts.isNotEmpty && provider.hosts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off_rounded, color: gray, size: 56),
                    const SizedBox(height: 16),
                    Text(
                      provider.errorHosts,
                      style: TextStyle(
                        color: gray,
                        fontSize: Dimens.textMedium,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => provider.fetchHosts(
                        (widget.contest['id'] as num).toInt(),
                        categoryId: widget.categoryId,
                      ),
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
          if (provider.hosts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_off_outlined, color: gray, size: 56),
                  const SizedBox(height: 16),
                  Text(
                    widget.categoryName != null
                        ? 'No nominees found in ${widget.categoryName}.'
                        : 'No nominees found for this competition.',
                    style: TextStyle(color: gray, fontSize: Dimens.textMedium),
                  ),
                ],
              ),
            );
          }

          // ── Hosts List ───────────────────────────────────────
          final int totalVotes = provider.getTotalVotes(provider.hosts);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              // ── Contest info card ──────────────────────────
              _ContestInfoCard(contest: widget.contest, provider: provider),
              const SizedBox(height: 16),
              Text(
                widget.categoryName != null
                    ? '${widget.categoryName} Nominees'
                    : 'Candidates',
                style: TextStyle(
                  color: white,
                  fontSize: Dimens.textBig,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...provider.hosts.map((host) {
                return _HostCard(
                  host: host,
                  totalVotes: totalVotes,
                  onVoteTap: () => _showVoteBottomSheet(host),
                  onShareTap: () => _shareExternally(host),
                  onShareFollowersTap: () => _shareToFollowers(host),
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
// Contest Info Card
// ─────────────────────────────────────────────────────────────────────────────

class _ContestInfoCard extends StatelessWidget {
  final dynamic contest;
  final VoteProvider provider;

  const _ContestInfoCard({required this.contest, required this.provider});

  @override
  Widget build(BuildContext context) {
    final String votePrice = provider.formatVotePrice(
      contest['vote_price']?.toString(),
    );
    final String endDate = provider.formatDate(contest['end_date']?.toString());
    final String remaining = provider.daysRemaining(
      contest['end_date']?.toString(),
    );

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorPrimary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: colorPrimary,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Vote Cost: $votePrice coins per vote',
                      style: TextStyle(
                        color: white,
                        fontSize: Dimens.textSmall,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: gray,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Ends: $endDate',
                      style: TextStyle(color: gray, fontSize: Dimens.textSmall),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (remaining.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: colorPrimary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colorPrimary.withValues(alpha: 0.5),
                  width: 0.8,
                ),
              ),
              child: Text(
                remaining,
                style: TextStyle(
                  color: colorPrimary,
                  fontSize: Dimens.textExtraSmall,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Host Card
// ─────────────────────────────────────────────────────────────────────────────

class _HostCard extends StatelessWidget {
  final dynamic host;
  final int totalVotes;
  final VoidCallback onVoteTap;
  final VoidCallback onShareTap;
  final VoidCallback onShareFollowersTap;

  const _HostCard({
    required this.host,
    required this.totalVotes,
    required this.onVoteTap,
    required this.onShareTap,
    required this.onShareFollowersTap,
  });

  @override
  Widget build(BuildContext context) {
    final String name = host['name']?.toString() ?? '';
    final String description = host['description']?.toString() ?? '';
    final int votes = (host['total_votes'] as num?)?.toInt() ?? 0;
    final String? imageUrl = host['image_url']?.toString();
    final double progress = (totalVotes > 0)
        ? (votes / totalVotes).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: lightBlack,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Avatar ──────────────────────────────────────────
          _HostAvatar(name: name, imageUrl: imageUrl, size: 54),
          const SizedBox(width: 12),

          // ── Info ─────────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name
                Text(
                  name,
                  style: TextStyle(
                    color: white,
                    fontSize: Dimens.textDesc,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Description
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: TextStyle(color: gray, fontSize: Dimens.textSmall),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                const SizedBox(height: 8),

                // Votes count
                Row(
                  children: [
                    const Icon(
                      Icons.how_to_vote_outlined,
                      color: colorPrimary,
                      size: 13,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$votes votes',
                      style: TextStyle(
                        color: colorPrimary,
                        fontSize: Dimens.textSmall,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      totalVotes > 0
                          ? '${(progress * 100).toStringAsFixed(1)}%'
                          : '0%',
                      style: TextStyle(
                        color: gray,
                        fontSize: Dimens.textExtraSmall,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: secondGray,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      colorPrimary,
                    ),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          Column(
            children: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.share_outlined, color: white, size: 22),
                color: lightBlack,
                onSelected: (value) {
                  if (value == 'followers') {
                    onShareFollowersTap();
                  } else {
                    onShareTap();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'apps',
                    child: Row(children: [
                      Icon(Icons.apps, color: colorPrimary),
                      SizedBox(width: 10),
                      Text('Share to apps', style: TextStyle(color: white)),
                    ]),
                  ),
                  PopupMenuItem(
                    value: 'followers',
                    child: Row(children: [
                      Icon(Icons.people_alt_outlined, color: colorPrimary),
                      SizedBox(width: 10),
                      Text('Share to followers', style: TextStyle(color: white)),
                    ]),
                  ),
                ],
              ),
              OutlinedButton(
                onPressed: onVoteTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorPrimary,
                  side: const BorderSide(color: colorPrimary, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                child: Text(
                  'Vote',
                  style: TextStyle(
                    fontSize: Dimens.textSmall,
                    fontWeight: FontWeight.bold,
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

// ─────────────────────────────────────────────────────────────────────────────
// Host Avatar (cached image or first-letter placeholder)
// ─────────────────────────────────────────────────────────────────────────────

class _HostAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;

  const _HostAvatar({
    required this.name,
    required this.imageUrl,
    this.size = 48,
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
              _Placeholder(letter: firstLetter, size: size),
          errorWidget: (context, url, error) =>
              _Placeholder(letter: firstLetter, size: size),
        ),
      );
    }

    return _Placeholder(letter: firstLetter, size: size);
  }
}

class _Placeholder extends StatelessWidget {
  final String letter;
  final double size;

  const _Placeholder({required this.letter, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colorAccent.withValues(alpha: 0.25),
        shape: BoxShape.circle,
        border: Border.all(color: colorAccent.withValues(alpha: 0.5), width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          color: white,
          fontSize: size * 0.4,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Vote Confirmation Bottom Sheet
// ─────────────────────────────────────────────────────────────────────────────

class _VoteBottomSheet extends StatefulWidget {
  final dynamic contest;
  final dynamic host;
  final VoidCallback onSuccess;

  const _VoteBottomSheet({
    required this.contest,
    required this.host,
    required this.onSuccess,
  });

  @override
  State<_VoteBottomSheet> createState() => _VoteBottomSheetState();
}

class _VoteBottomSheetState extends State<_VoteBottomSheet> {
  bool _isLoading = false;

  Future<bool> _isAuthenticated() async {
    if ((Constant.userID ?? '').isNotEmpty) return true;
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString('userid') ?? '').isNotEmpty;
  }

  Future<void> _confirmVote() async {
    final isAuth = await _isAuthenticated();
    if (!mounted) return;
    if (!isAuth) {
      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.push(context, MaterialPageRoute(builder: (_) => Login()));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to cast your vote.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final provider = context.read<VoteProvider>();
    final int contestId = (widget.contest['id'] as num).toInt();
    final int hostId = (widget.host['id'] as num).toInt();

    final (bool success, String message) = await provider.castVote(
      contestId: contestId,
      hostId: hostId,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pop(); // close bottom sheet
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      widget.onSuccess();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<VoteProvider>();
    final String hostName = widget.host['name']?.toString() ?? '';
    final String? imageUrl = widget.host['image_url']?.toString();
    final String votePrice = provider.formatVotePrice(
      widget.contest['vote_price']?.toString(),
    );

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: secondGray,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title
          Text(
            'Confirm Your Vote',
            style: TextStyle(
              color: white,
              fontSize: Dimens.textBig,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          // Avatar
          _HostAvatar(name: hostName, imageUrl: imageUrl, size: 72),
          const SizedBox(height: 12),

          // Host name
          Text(
            hostName,
            style: TextStyle(
              color: white,
              fontSize: Dimens.textDesc,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          // Vote cost info box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorPrimary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: colorPrimary.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: colorPrimary,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Vote Cost: $votePrice coins',
                      style: TextStyle(
                        color: white,
                        fontSize: Dimens.textDesc,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'This will deduct $votePrice coins from your wallet.',
                  style: TextStyle(color: gray, fontSize: Dimens.textSmall),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Buttons
          Row(
            children: [
              // Cancel
              Expanded(
                child: OutlinedButton(
                  onPressed: _isLoading
                      ? null
                      : () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: gray,
                    side: const BorderSide(color: secondGray, width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: Dimens.textMedium,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Confirm Vote
              Expanded(
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _confirmVote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorPrimary,
                    foregroundColor: colorPrimaryDark,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: colorPrimaryDark,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Confirm Vote',
                          style: TextStyle(
                            fontSize: Dimens.textMedium,
                            fontWeight: FontWeight.bold,
                          ),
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
