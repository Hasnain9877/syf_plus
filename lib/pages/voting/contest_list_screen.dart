import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:syfplus/model/context_model.dart';
import 'package:syfplus/view/vote/provider/vote_provider.dart';
import 'package:syfplus/view/vote/screen/vote_categories_screen.dart';

import '/pages/login.dart';

import '/utils/constant.dart';
import '/utils/color.dart';

class ContestListScreen extends StatefulWidget {
  const ContestListScreen({super.key});

  @override
  State<ContestListScreen> createState() => _ContestListScreenState();
}

class _ContestListScreenState extends State<ContestListScreen> {
  final TextEditingController _searchController = TextEditingController();
  static const Color _cardColor = Color(0xFF1A1A1A);

  Future<bool> _isAuthenticated() async {
    if ((Constant.userID ?? '').isNotEmpty) return true;
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString('userid') ?? '').isNotEmpty;
  }

  Future<void> _openHosts(ContestModel contest) async {
    final isAuth = await _isAuthenticated();
    if (!mounted) return;
    if (!isAuth) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => Login()));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to continue voting.')),
      );
      return;
    }
    final contestMap = {
      'id': contest.id,
      'title': contest.title,
      'description': contest.description,
      'vote_price': contest.votePrice,
      'start_date': contest.startDate,
      'end_date': contest.endDate,
      'image': contest.image,
      'status': contest.status,
      'total_hosts': contest.totalHosts,
    };
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<VoteProvider>(),
          child: VoteCategoriesScreen(contest: contestMap),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<VoteProvider>();
      provider.fetchVotingBanners();
      provider.fetchContests();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showSubmitDialog() async {
    final title = TextEditingController();
    final description = TextEditingController();
    final price = TextEditingController(text: '1');
    DateTime start = DateTime.now().add(const Duration(days: 1));
    DateTime end = DateTime.now().add(const Duration(days: 8));
    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          backgroundColor: _cardColor,
          title: const Text('Submit Competition', style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: title, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Competition title')),
              TextField(controller: description, style: const TextStyle(color: Colors.white), maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
              TextField(controller: price, style: const TextStyle(color: Colors.white), keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Vote price (coins)')),
              ListTile(contentPadding: EdgeInsets.zero, title: const Text('Start date', style: TextStyle(color: Colors.white)), subtitle: Text(start.toString().split(' ').first, style: const TextStyle(color: Colors.white70)), onTap: () async { final d = await showDatePicker(context: context, initialDate: start, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 1825))); if (d != null) setLocal(() => start = d); }),
              ListTile(contentPadding: EdgeInsets.zero, title: const Text('End date', style: TextStyle(color: Colors.white)), subtitle: Text(end.toString().split(' ').first, style: const TextStyle(color: Colors.white70)), onTap: () async { final d = await showDatePicker(context: context, initialDate: end, firstDate: start.add(const Duration(days: 1)), lastDate: DateTime.now().add(const Duration(days: 3650))); if (d != null) setLocal(() => end = d); }),
              const Text('The competition will remain pending until approved by admin.', style: TextStyle(color: Colors.white60, fontSize: 12)),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            ElevatedButton(onPressed: () async {
              if (title.text.trim().isEmpty) { ScaffoldMessenger.of(this.context).showSnackBar(const SnackBar(content: Text('Enter competition title.'))); return; }
              final result = await this.context.read<VoteProvider>().submitCompetition(title: title.text, description: description.text, votePrice: int.tryParse(price.text) ?? 1, startDate: start, endDate: end);
              if (mounted) { Navigator.pop(dialogContext); ScaffoldMessenger.of(this.context).showSnackBar(SnackBar(content: Text(result.$2))); }
            }, child: const Text('Submit')),
          ],
        ),
      ),
    );
    title.dispose(); description.dispose(); price.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("Contest list Screen");
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Vote Now",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [IconButton(tooltip: 'Submit competition', icon: const Icon(Icons.add_circle_outline), onPressed: _showSubmitDialog)],
      ),
      body: Consumer<VoteProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingContests) {
            return _buildContestShimmer();
          }

          if (provider.errorContests.isNotEmpty) {
            return _buildError(provider.errorContests);
          }

          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Search competitions', suffixIcon: IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); provider.fetchContests(); }), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                onSubmitted: (value) => provider.fetchContests(search: value),
                onChanged: (value) { if (value.trim().isEmpty) provider.fetchContests(); },
              ),
            ),
            if (provider.votingBanners.isNotEmpty)
              _VotingBannerCarousel(banners: provider.votingBanners),
            Expanded(child: RefreshIndicator(
            color: colorPrimary,
            backgroundColor: _cardColor,
            onRefresh: provider.fetchContests,
            child: provider.contests.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemBuilder: (context, index) {
                      final contest = ContestModel.fromJson(
                        Map<String, dynamic>.from(provider.contests[index]),
                      );
                      return _ContestCard(
                        contest: contest,
                        onOpenHosts: _openHosts,
                      );
                    },
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 16);
                    },
                    itemCount: provider.contests.length,
                  ),
          )),
          ]);
        },
      ),
    );
  }

  Widget _buildContestShimmer() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: const Color(0xFF2A2A2A),
          highlightColor: const Color(0xFF3A3A3A),
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemCount: 5,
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
                final provider = context.read<VoteProvider>();
                provider.clearErrors();
                provider.fetchContests();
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
        Icon(Icons.how_to_vote_outlined, color: Colors.white38, size: 58),
        SizedBox(height: 14),
        Text(
          "No active contests",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 15),
        ),
      ],
    );
  }
}

class _VotingBannerCarousel extends StatefulWidget {
  const _VotingBannerCarousel({required this.banners});
  final List<dynamic> banners;

  @override
  State<_VotingBannerCarousel> createState() => _VotingBannerCarouselState();
}

class _VotingBannerCarouselState extends State<_VotingBannerCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.94);
  int _current = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openLink(dynamic raw) async {
    final link = raw?.toString().trim() ?? '';
    if (link.isEmpty) return;
    final uri = Uri.tryParse(link);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open banner link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        children: [
          SizedBox(
            height: 132,
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.banners.length,
              onPageChanged: (value) => setState(() => _current = value),
              itemBuilder: (context, index) {
                final banner = Map<String, dynamic>.from(widget.banners[index]);
                final image = banner['image']?.toString() ?? '';
                final title = banner['title']?.toString() ?? '';
                final link = banner['link'];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _openLink(link),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: image,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(color: const Color(0xFF242424)),
                            errorWidget: (_, __, ___) => Container(
                              color: const Color(0xFF242424),
                              child: const Icon(Icons.image_not_supported_outlined, color: Colors.white38),
                            ),
                          ),
                          if (title.isNotEmpty)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(14, 22, 14, 10),
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Colors.transparent, Colors.black87],
                                  ),
                                ),
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.banners.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.banners.length, (index) {
                  final selected = index == _current;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: selected ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: selected ? colorPrimary : Colors.white30,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}

class _ContestCard extends StatelessWidget {
  const _ContestCard({required this.contest, required this.onOpenHosts});

  final ContestModel contest;
  final Future<void> Function(ContestModel contest) onOpenHosts;

  static const Color _cardColor = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => onOpenHosts(contest),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colorPrimary, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImage(),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contest.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    contest.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF9E9E9E),
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _InfoChip(
                        text: "${contest.totalHosts} Hosts",
                        color: Colors.white70,
                        icon: Icons.groups_outlined,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _InfoChip(
                            text: "${contest.votePrice} coins/vote",
                            color: Colors.amber,
                            icon: Icons.monetization_on_outlined,
                          ),
                        ),
                      ),
                      _VoteNowButton(onTap: () => onOpenHosts(contest)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    final image = contest.image;
    if (image == null) {
      return _imagePlaceholder();
    }

    return CachedNetworkImage(
      imageUrl: image,
      height: 160,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (context, url) => _imagePlaceholder(),
      errorWidget: (context, url, error) => _imagePlaceholder(),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 160,
      width: double.infinity,
      color: const Color(0xFF121212),
      alignment: Alignment.center,
      child: const Icon(
        Icons.how_to_vote_outlined,
        color: colorPrimary,
        size: 46,
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.text,
    required this.color,
    required this.icon,
  });

  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 145),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VoteNowButton extends StatelessWidget {
  const _VoteNowButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: colorPrimary,
        ),
        child: const Text(
          "Vote Now",
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
