import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/pages/voting/contest_list_screen.dart';
import '/pages/login.dart';
import '/utils/constant.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';

/// A prominent gradient banner that navigates to the VoteScreen.
/// Place this widget in the Feed screen below the Story section.
class VoteBannerButton extends StatelessWidget {
  const VoteBannerButton({super.key});

  Future<bool> _isAuthenticated() async {
    if ((Constant.userID ?? '').isNotEmpty) return true;
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString('userid') ?? '').isNotEmpty;
  }

  Future<void> _navigateToVote(BuildContext context) async {
    if (!await _isAuthenticated()) {
      if (!context.mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => Login()));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to continue voting.')),
      );
      return;
    }
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ContestListScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _navigateToVote(context),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        height: 72,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: colorPrimary,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7638FA).withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left icon circle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.how_to_vote_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),

            // Text column
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vote Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: Dimens.textTitle,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Vote for your favorite nominee!',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: Dimens.textSmall,
                    ),
                  ),
                ],
              ),
            ),

            // Right arrow
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
