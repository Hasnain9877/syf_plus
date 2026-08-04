import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../utils/constant.dart';
import 'achievement_model.dart';
import 'achievement_service.dart';

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});
  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  late Future<List<Achievement>> _future;
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _future = AchievementService().load(Constant.userID ?? '');

  Future<void> _share(Achievement achievement) async {
    if (achievement.coverUrl == null) return;
    try {
      final dir = await getTemporaryDirectory();
      final extension = achievement.coverUrl!.toLowerCase().contains('.svg') ? 'svg' : 'jpg';
      final file = File('${dir.path}/syf-achievement-${achievement.id}.$extension');
      await Dio().download(achievement.coverUrl!, file.path);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], text: achievement.message));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not share this achievement right now.')));
    }
  }

  String _category(Achievement achievement) {
    final metric = achievement.metric.toLowerCase();
    if (metric.contains('follow')) return 'Followers';
    if (metric.contains('stream') || metric.contains('listen')) return 'Streams';
    return 'Music';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7F5FA),
    appBar: AppBar(
      title: const Text('Achievements', style: TextStyle(fontWeight: FontWeight.w900)),
      backgroundColor: const Color(0xFFF7F5FA),
      surfaceTintColor: Colors.transparent,
      actions: [IconButton(onPressed: () => setState(_reload), icon: const Icon(Icons.refresh_rounded))],
    ),
    body: FutureBuilder<List<Achievement>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF7448D8)));
        }
        if (snapshot.hasError) {
          return _AchievementError(onRetry: () => setState(_reload));
        }
        final all = snapshot.data ?? const <Achievement>[];
        final filtered = _filter == 'All' ? all : all.where((a) => _category(a) == _filter).toList();
        return RefreshIndicator(
          color: const Color(0xFF7448D8),
          onRefresh: () async { setState(_reload); await _future; },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
            children: [
              _AchievementHero(count: all.length),
              const SizedBox(height: 20),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: ['All', 'Followers', 'Streams', 'Music'].map((filter) => Padding(
                    padding: const EdgeInsets.only(right: 9),
                    child: ChoiceChip(
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                      label: Text(filter),
                      selectedColor: const Color(0xFF7448D8),
                      labelStyle: TextStyle(color: _filter == filter ? Colors.white : Colors.black87, fontWeight: FontWeight.w700),
                      side: BorderSide.none,
                      backgroundColor: Colors.white,
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(_filter == 'All' ? 'Your collection' : '$_filter achievements', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                Text('${filtered.length} earned', style: const TextStyle(color: Colors.black45, fontSize: 12, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                const _EmptyAchievements()
              else
                ...filtered.map((achievement) => _AchievementCard(
                  achievement: achievement,
                  category: _category(achievement),
                  onShare: () => _share(achievement),
                )),
            ],
          ),
        );
      },
    ),
  );
}

class _AchievementHero extends StatelessWidget {
  const _AchievementHero({required this.count});
  final int count;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF191127), Color(0xFF7448D8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(28),
      boxShadow: const [BoxShadow(color: Color(0x337448D8), blurRadius: 24, offset: Offset(0, 11))],
    ),
    child: Row(children: [
      Container(width: 64, height: 64, decoration: BoxDecoration(color: Colors.white.withOpacity(.14), borderRadius: BorderRadius.circular(21)), child: const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD667), size: 36)),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Achievement center', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
        const SizedBox(height: 4),
        Text('$count milestone${count == 1 ? '' : 's'} earned', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        const Text('Celebrate your growth and share every win.', style: TextStyle(color: Colors.white70, fontSize: 13)),
      ])),
    ]),
  );
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.achievement, required this.category, required this.onShare});
  final Achievement achievement;
  final String category;
  final VoidCallback onShare;

  String get _date {
    final d = achievement.earnedAt;
    if (d == null) return 'Recently earned';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return 'Earned ${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  void _preview(BuildContext context) {
    if (achievement.coverUrl == null) return;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(child: Stack(children: [
          Center(child: InteractiveViewer(child: Image.network(achievement.coverUrl!, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.workspace_premium, size: 100, color: Colors.white54)))),
          Positioned(top: 8, left: 8, child: IconButton.filledTonal(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded))),
          Positioned(left: 18, right: 18, bottom: 18, child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7448D8), minimumSize: const Size.fromHeight(54)), onPressed: onShare, icon: const Icon(Icons.share_rounded), label: const Text('Share achievement'))),
        ])),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 18),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), border: Border.all(color: const Color(0xFFEAE5EF)), boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 16, offset: Offset(0, 8))]),
    clipBehavior: Clip.antiAlias,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      GestureDetector(
        onTap: () => _preview(context),
        child: AspectRatio(
          aspectRatio: 4 / 4.65,
          child: achievement.coverUrl == null
              ? Container(color: const Color(0xFF17111F), child: const Icon(Icons.workspace_premium_rounded, size: 86, color: Color(0xFFFFD667)))
              : Stack(fit: StackFit.expand, children: [
                  Image.network(achievement.coverUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFF17111F), child: const Icon(Icons.workspace_premium_rounded, size: 86, color: Color(0xFFFFD667)))),
                  Positioned(top: 12, right: 12, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: Colors.black.withOpacity(.55), borderRadius: BorderRadius.circular(20)), child: const Row(children: [Icon(Icons.fullscreen_rounded, color: Colors.white, size: 16), SizedBox(width: 4), Text('Preview', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))]))),
                ]),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFEFE7FF), borderRadius: BorderRadius.circular(20)), child: Text(category, style: const TextStyle(color: Color(0xFF7448D8), fontSize: 11, fontWeight: FontWeight.w800))),
            const Spacer(),
            Text(_date, style: const TextStyle(color: Colors.black38, fontSize: 11, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 12),
          Text(achievement.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, height: 1.2)),
          const SizedBox(height: 7),
          Text(achievement.message, style: const TextStyle(color: Colors.black54, height: 1.45)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7448D8), minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), onPressed: onShare, icon: const Icon(Icons.share_rounded, size: 19), label: const Text('Share', style: TextStyle(fontWeight: FontWeight.w800)))),
            const SizedBox(width: 10),
            OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size(50, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), side: const BorderSide(color: Color(0xFFD9CDEA))), onPressed: () => _preview(context), child: const Icon(Icons.fullscreen_rounded, color: Color(0xFF7448D8))),
          ]),
        ]),
      ),
    ]),
  );
}

class _EmptyAchievements extends StatelessWidget {
  const _EmptyAchievements();
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 42),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFFEAE5EF))),
    child: const Column(children: [Icon(Icons.emoji_events_outlined, color: Color(0xFFB6A7C8), size: 54), SizedBox(height: 14), Text('No achievements here yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), SizedBox(height: 6), Text('Keep creating, growing and streaming. Your milestone covers will appear here.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45, height: 1.4))]),
  );
}

class _AchievementError extends StatelessWidget {
  const _AchievementError({required this.onRetry});
  final VoidCallback onRetry;
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.cloud_off_rounded, size: 56, color: Colors.black26), const SizedBox(height: 14), const Text('Could not load achievements', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)), const SizedBox(height: 7), const Text('Check your connection and try again.', style: TextStyle(color: Colors.black45)), const SizedBox(height: 18), FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: const Text('Try again'))])));
}
