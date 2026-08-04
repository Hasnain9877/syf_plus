import 'package:flutter/material.dart';

import '../../utils/constant.dart';
import '../../utils/utils.dart';
import '../../webservice/apiservice.dart';

class RepostButton extends StatefulWidget {
  const RepostButton({
    super.key,
    required this.contentId,
    required this.contentType,
    required this.ownerUserId,
    this.initiallyReposted = false,
    this.initialCount = 0,
    this.color = Colors.white,
    this.size = 28,
    this.showLabel = false,
  });

  /// API values: 1 = reel, 3 = feed/post.
  final String contentId;
  final String contentType;
  final String ownerUserId;
  final bool initiallyReposted;
  final int initialCount;
  final Color color;
  final double size;
  final bool showLabel;

  @override
  State<RepostButton> createState() => _RepostButtonState();
}

class _RepostButtonState extends State<RepostButton> {
  late bool _reposted;
  late int _count;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _reposted = widget.initiallyReposted;
    _count = widget.initialCount;
  }

  Future<void> _toggle() async {
    if (_saving || !Utils.checkLoginUser(context)) return;
    if (widget.ownerUserId == (Constant.userID ?? '').toString()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You cannot repost your own content.')),
      );
      return;
    }

    final oldValue = _reposted;
    final oldCount = _count;
    setState(() {
      _saving = true;
      _reposted = !_reposted;
      _count = (_count + (_reposted ? 1 : -1)).clamp(0, 1 << 31).toInt();
    });

    try {
      final result = await ApiService().addRemoveRepost(
        contentId: widget.contentId,
        contentType: widget.contentType,
      );
      if (result.status != 200) {
        throw Exception(result.message ?? 'Unable to update repost');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_reposted ? 'Reposted to your profile' : 'Repost removed'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _reposted = oldValue;
          _count = oldCount;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update repost. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = _reposted ? Colors.greenAccent : widget.color;
    return InkWell(
      onTap: _toggle,
      borderRadius: BorderRadius.circular(30),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _saving
                ? SizedBox(
                    width: widget.size,
                    height: widget.size,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(Icons.repeat_rounded, color: activeColor, size: widget.size),
            if (widget.showLabel || _count > 0)
              Text(
                widget.showLabel && _reposted ? 'Reposted' : Utils.kmbGenerator(_count),
                style: TextStyle(color: activeColor, fontSize: 11, fontWeight: FontWeight.w600),
              ),
          ],
        ),
      ),
    );
  }
}

class RepostBadge extends StatelessWidget {
  const RepostBadge({super.key, required this.visible, this.repostedByName});

  final bool visible;
  final String? repostedByName;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.greenAccent.withOpacity(.65)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.repeat_rounded, size: 12, color: Colors.greenAccent),
          const SizedBox(width: 3),
          Text(
            repostedByName == null || repostedByName!.isEmpty
                ? 'Repost'
                : 'Reposted by $repostedByName',
            style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
