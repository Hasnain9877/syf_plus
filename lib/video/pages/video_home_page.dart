import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../feed/feed_details.dart';
import '../../feed/feedprovider.dart';
import '../../features/video_challenge/video_challenge_vote_banner.dart';
import '../../features/feed/widgets/post_card.dart';
import '../../pages/bottombar.dart';
import '../../pages/bottombarpages/profile.dart';
import '../../pages/gallery_image_video.dart';
import '../../provider/report_reason_provider.dart';
import '../../utils/color.dart';
import '../../utils/constant.dart';
import '../../utils/utils.dart';
import '../../widget/nodata.dart';
import '../video_feed_provider.dart';

class VideoHomePage extends StatefulWidget {
  const VideoHomePage({super.key});
  @override State<VideoHomePage> createState() => _VideoHomePageState();
}

class _VideoHomePageState extends State<VideoHomePage> {
  final _scroll = ScrollController();
  @override void initState() { super.initState(); WidgetsBinding.instance.addPostFrameCallback((_) => context.read<VideoFeedProvider>().load()); _scroll.addListener(() { if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 400) context.read<VideoFeedProvider>().load(); }); }
  @override void dispose() { _scroll.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) {
    final feedProvider = context.read<FeedProvider>();
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: AppBar(
        backgroundColor: appbgcolor,
        title: const Text('Videos', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        actions: [IconButton(icon: const Icon(Icons.video_call_rounded, color: Colors.white), onPressed: () { if (Utils.checkLoginUser(context)) Utils.navigatePage(context, const GalleryImageVideo(uploadType: 'video'), '2'); })],
      ),
      body: ChangeNotifierProvider.value(
        value: feedProvider,
        child: Consumer<VideoFeedProvider>(builder: (context, provider, _) {
          if (provider.loading && provider.videos.isEmpty) return Center(child: Utils.pageLoader(context));
          if (provider.videos.isEmpty) return RefreshIndicator(onRefresh: () => provider.load(refresh: true), child: ListView(children: const [SizedBox(height: 220), NoData()]));
          return RefreshIndicator(
            onRefresh: () => provider.load(refresh: true),
            child: ListView.separated(
              controller: _scroll,
              padding: const EdgeInsets.only(top: 10, bottom: 24),
              itemCount: provider.videos.length + 1 + (provider.loadingMore ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) return const VideoChallengeVoteBanner();
                final videoIndex = index - 1;
                if (videoIndex >= provider.videos.length) {
                  return SizedBox(height: 60, child: Utils.pageLoader(context));
                }
                final post = provider.videos[videoIndex];
                return OpenContainer(
                  transitionType: ContainerTransitionType.fadeThrough, closedColor: Colors.transparent, openColor: Colors.transparent,
                  openBuilder: (_,__) => FeedDetails(feedId: post.id.toString()),
                  closedBuilder: (_,__) => PostCard(
                    post: post, index: videoIndex, feedProvider: feedProvider, forceVideoAspectRatio: true,
                    onProfileTap: () {
                      if (Constant.userID == post.userId.toString()) { Utils.navigatePage(context, Bottombar(bottomIndex: 4, userId: Constant.userID, isAd: '0'), '2'); }
                      else { Utils.navigatePage(context, Profile(toUserId: post.userId.toString(), isAd: post.isAd ?? 0), '2'); }
                    },
                    onReportTap: () { final rp = Provider.of<ReportReasonProvider>(context, listen: false); rp.clearProvider(); Utils.addReportDialog(context: context, contentType: 'feed', reelId: post.id.toString(), reportUserId: post.userId.toString()); },
                  ),
                );
              },
            ),
          );
        }),
      ),
    );
  }
}
