import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syfplus/model/voting_host_model.dart';
import 'package:syfplus/model/context_model.dart';
import 'package:syfplus/view/vote/provider/vote_provider.dart';

import '/pages/login.dart';
import '/pages/wallet.dart';

import '/utils/constant.dart';
import '/utils/color.dart';
import '/webservice/socketmanager.dart';

class HostListScreen extends StatefulWidget {
  final ContestModel contest;

  const HostListScreen({super.key, required this.contest});

  @override
  State<HostListScreen> createState() => _HostListScreenState();
}

class _HostListScreenState extends State<HostListScreen> {
  static const Color _cardColor = Color(0xFF1A1A1A);
  late SocketManager _socketManager;

  @override
  void initState() {
    super.initState();
    _socketManager = SocketManager();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final votingProvider = context.read<VoteProvider>();
      votingProvider.fetchContestHosts(widget.contest.id);

      // Start listening to real-time vote updates
      _socketManager.listenToVoteUpdates((hostId, voteCount) {
        if (mounted) {
          context.read<VoteProvider>().updateHostVoteCount(hostId, voteCount);
        }
      });
    });
  }

  @override
  void dispose() {
    _socketManager.stopListeningToVoteUpdates();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.contest.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              "${widget.contest.votePrice} coins per vote",
              style: const TextStyle(
                color: Colors.amber,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: Consumer<VoteProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingHosts) {
            return _buildHostShimmer();
          }

          if (provider.error != null) {
            return _buildError(provider.error!);
          }

          return RefreshIndicator(
            color: colorPrimary,
            backgroundColor: _cardColor,
            onRefresh: () => provider.fetchContestHosts(widget.contest.id),
            child: provider.hosts.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemBuilder: (context, index) {
                      final host = VotingHostModel.fromJson(
                        Map<String, dynamic>.from(provider.hosts[index]),
                      );
                      return _HostCard(
                        host: host,
                        votePrice: widget.contest.votePrice,
                        isVoting: provider.isVoting,
                        onVoteTap: () => _onVoteTap(host),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 12);
                    },
                    itemCount: provider.hosts.length,
                  ),
          );
        },
      ),
    );
  }

  Widget _buildHostShimmer() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: const Color(0xFF2A2A2A),
          highlightColor: const Color(0xFF3A3A3A),
          child: Container(
            height: 96,
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemCount: 6,
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: colorPrimary, size: 46),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 14),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                context.read<VoteProvider>().fetchContestHosts(
                  widget.contest.id,
                );
              },
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 180),
        Icon(Icons.people_outline, color: Colors.white38, size: 58),
        SizedBox(height: 14),
        Text(
          "No hosts available",
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 15),
        ),
      ],
    );
  }

  Future<void> _onVoteTap(VotingHostModel host) async {
    if (!await _isAuthenticated()) {
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => Login()));
      _showSnackBar("Please log in to cast your vote.", Colors.redAccent);
      return;
    }

    final confirmed = await _showConfirmDialog(host);
    if (confirmed != true || !mounted) return;

    final provider = context.read<VoteProvider>();
    final (bool success, String message) = await provider.castVote(
      contestId: widget.contest.id,
      hostId: host.id,
    );
    if (!mounted) return;

    if (success) {
      _showSnackBar("✅ Voted for ${host.name}!", Colors.green);
      provider.fetchContestHosts(widget.contest.id);
      return;
    }

    if (_isInsufficientCoins({}, message)) {
      _showInsufficientCoinsDialog(message);
    } else {
      _showSnackBar(message, Colors.redAccent);
    }
  }

  Future<bool> _isAuthenticated() async {
    if ((Constant.userID ?? '').isNotEmpty) return true;
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString('userid') ?? '').isNotEmpty;
  }

  Future<bool?> _showConfirmDialog(VotingHostModel host) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text(
            "Confirm Vote",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Text(
            "Vote for ${host.name}? This costs ${widget.contest.votePrice} coins.",
            style: const TextStyle(color: Color(0xFF9E9E9E), height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                "Cancel",
                style: TextStyle(color: Color(0xFF9E9E9E)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text("Vote!"),
            ),
          ],
        );
      },
    );
  }

  void _showInsufficientCoinsDialog(String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text(
            "Insufficient Coins",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Text(
            message,
            style: const TextStyle(color: Color(0xFF9E9E9E), height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                "Cancel",
                style: TextStyle(color: Color(0xFF9E9E9E)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Wallet()),
                );
              },
              child: const Text("Buy Coins"),
            ),
          ],
        );
      },
    );
  }

  bool _isInsufficientCoins(Map<String, dynamic> response, String message) {
    return response.containsKey("required_coins") ||
        response.containsKey("your_coins") ||
        message.toLowerCase().contains("insufficient");
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _HostCard extends StatelessWidget {
  final VotingHostModel host;
  final int votePrice;
  final bool isVoting;
  final VoidCallback onVoteTap;

  const _HostCard({
    required this.host,
    required this.votePrice,
    required this.isVoting,
    required this.onVoteTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12, width: 1),
      ),
      child: Row(
        children: [
          _HostAvatar(host: host),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  host.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  host.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF9E9E9E),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.how_to_vote_outlined,
                      color: colorPrimary,
                      size: 16,
                    ),
                    const SizedBox(width: 5),
                    _AnimatedVoteCount(voteCount: host.voteCount),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _VoteButton(
            votePrice: votePrice,
            isVoting: isVoting,
            onTap: onVoteTap,
          ),
        ],
      ),
    );
  }
}

class _AnimatedVoteCount extends StatefulWidget {
  final int voteCount;

  const _AnimatedVoteCount({required this.voteCount});

  @override
  State<_AnimatedVoteCount> createState() => _AnimatedVoteCountState();
}

class _AnimatedVoteCountState extends State<_AnimatedVoteCount>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  int _displayCount = 0;

  @override
  void initState() {
    super.initState();
    _displayCount = widget.voteCount;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(covariant _AnimatedVoteCount oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.voteCount != oldWidget.voteCount) {
      setState(() {
        _displayCount = widget.voteCount;
      });
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Text(
        "$_displayCount votes",
        style: const TextStyle(
          color: Color(0xFF9E9E9E),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _HostAvatar extends StatelessWidget {
  final VotingHostModel host;

  const _HostAvatar({required this.host});

  @override
  Widget build(BuildContext context) {
    final image = host.image;
    if (image == null) {
      return _fallback();
    }

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: image,
        height: 64,
        width: 64,
        fit: BoxFit.cover,
        placeholder: (context, url) => _fallback(),
        errorWidget: (context, url, error) => _fallback(),
      ),
    );
  }

  Widget _fallback() {
    final initial = host.name.trim().isEmpty
        ? "?"
        : host.name.trim().characters.first.toUpperCase();
    return Container(
      height: 64,
      width: 64,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: colorPrimary,
        shape: BoxShape.circle,
      ),
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  final int votePrice;
  final bool isVoting;
  final VoidCallback onTap;

  const _VoteButton({
    required this.votePrice,
    required this.isVoting,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: isVoting ? null : onTap,
      child: Container(
        width: 76,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: isVoting
                ? [Colors.white24, Colors.white12]
                : [colorPrimary, const Color(0xFF7638FA)],
          ),
        ),
        child: isVoting
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                "Vote\n$votePrice 🪙",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
