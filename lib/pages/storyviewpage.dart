import 'dart:async';
import 'package:share_plus/share_plus.dart';
import '../feed/feedprovider.dart';
import '../webservice/apiservice.dart';
import '/pages/edit_highlight.dart';
import '/provider/chatprovider.dart';
import '/provider/profileprovider.dart';
import '/provider/storyprovider.dart';
import '/utils/constant.dart';
import '/model/storymodel.dart' as story;
import '/utils/customwidget.dart';
import '/model/user_highlight_content_model.dart' as contentdata;
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:story_view/controller/story_controller.dart';
import 'package:story_view/widgets/story_view.dart';

class StoryViewPage extends StatefulWidget {
  final List<story.Result>? storyList;
  final List<contentdata.Result>? contentList;
  final int? storyIndex;
  final String? typeStory, userId;

  const StoryViewPage({
    super.key,
    required this.typeStory,
    required this.storyIndex,
    this.userId,
    this.contentList,
    this.storyList,
  });

  @override
  State<StoryViewPage> createState() => _StoryViewPageState();
}

class _StoryViewPageState extends State<StoryViewPage>
    with SingleTickerProviderStateMixin {
  StoryProvider storyProvider = StoryProvider();
  final StoryController reporterStoryController = StoryController();
  final ValueNotifier<int> storyIndexNotifier = ValueNotifier(0);
  late final FeedProvider feedProvider;
  int stIndex = -1;

  // Comment UI state
  final TextEditingController _commentController = TextEditingController();
  final ScrollController _commentScrollController = ScrollController();
  bool _isCommentPanelOpen = false;
  final List<Map<String, dynamic>> _comments = [];
  late final ProfileProvider pr;

  // For sending message
  late ChatProvider _chatProvider;

  @override
  void initState() {
    super.initState();
    storyProvider = Provider.of<StoryProvider>(context, listen: false);
    feedProvider = Provider.of<FeedProvider>(context, listen: false);
    _chatProvider = Provider.of<ChatProvider>(context, listen: false);
    pr = Provider.of<ProfileProvider>(context, listen: false);
    stIndex = widget.storyIndex ?? 0;
    WidgetsBinding.instance.addPostFrameCallback((_) => getStory());
  }

  void getStory() {
    if (widget.typeStory == "feed") {
      storyProvider.initializeReporterStories(
        widget.storyList?[stIndex].story ?? [],
        reporterStoryController,
      );
    } else {
      storyProvider.initializeHighLightStories(
        widget.contentList?[stIndex].contentData ?? [],
        reporterStoryController,
      );
    }
  }

  @override
  void dispose() {
    reporterStoryController.dispose();
    storyProvider.clearProvider();
    _commentController.dispose();
    _commentScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Consumer<StoryProvider>(
            builder: (context, storyProvider, child) {
              if (storyProvider.reporterStoryItems.isEmpty) {
                return CustomWidget.rectangular(
                  height: MediaQuery.sizeOf(context).height,
                  width: MediaQuery.sizeOf(context).width,
                );
              } else {
                if (widget.typeStory == "feed") {
                  return buildUserStory();
                } else {
                  return buildHighLight();
                }
              }
            },
          ),
          if (_isCommentPanelOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _isCommentPanelOpen = false),
                child: Container(
                  color: Colors.black54,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: GestureDetector(
                      onTap: () {},
                      child: _buildCommentPanel(),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: widget.typeStory == "feed"
          ? const SizedBox.shrink()
          : (Constant.userID != widget.userId)
          ? null
          : BottomAppBar(
              color: Colors.transparent,
              elevation: 0,
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: SafeArea(
                top: false,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: showHighlightSheet,
                      child: const Icon(
                        Icons.more_vert,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  // ==================== SHARE & DELETE ====================
  Future<void> _shareCurrentStory(
    int storyIndex,
    StoryController controller,
  ) async {
    final storyItem = widget.storyList?[stIndex].story?[storyIndex];
    final userId = widget.storyList?[stIndex].id.toString();
    final storyId = storyItem?.id.toString();
    if (userId == null || storyId == null) return;

    controller.pause();
    final shareableLink =
        'https://syfplus-92958.web.app/story?userId=$userId&storyId=$storyId';
    await SharePlus.instance.share(
      ShareParams(text: 'Check out this story on Syf Plus:\n$shareableLink'),
    );
    if (mounted) controller.play();
  }

  Future<void> _deleteCurrentStory(int storyIndex) async {
    final storyItem = widget.storyList?[stIndex].story?[storyIndex];
    if (storyItem == null) return;
    reporterStoryController.pause();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text(
          'Delete Story',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this story?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) {
      reporterStoryController.play();
      return;
    }

    final result = await ApiService().deleteStory(storyItem.id.toString());
    if (!mounted) return;
    if (result.status == 200) {
      final userStories = widget.storyList?[stIndex];
      userStories?.story?.removeAt(storyIndex);
      if (userStories?.story?.isEmpty ?? true) {
        widget.storyList?.removeAt(stIndex);
        if (widget.storyList?.isEmpty ?? true) {
          Navigator.of(context).pop();
          return;
        } else {
          if (stIndex >= (widget.storyList?.length ?? 0)) {
            stIndex = (widget.storyList?.length ?? 0) - 1;
          }
          getStory();
        }
      } else {
        getStory();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Story deleted'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Failed to delete story'),
          backgroundColor: Colors.red,
        ),
      );
      reporterStoryController.play();
    }
  }

  // ==================== COMMENT PANEL ====================
  Widget _buildCommentPanel() {
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.65,
      decoration: const BoxDecoration(
        color: Color(0xFF1C1C1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[700],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.comment, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text(
                  'Comments',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 20),
          Expanded(
            child: _comments.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 50,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No comments yet',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _commentScrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _comments.length,
                    itemBuilder: (ctx, idx) {
                      final comment = _comments[idx];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundImage: comment['avatar'] != null
                                  ? NetworkImage(comment['avatar'])
                                  : null,
                              child: comment['avatar'] == null
                                  ? const Icon(Icons.person, size: 18)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    comment['username'] ?? 'User',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    comment['text'] ?? '',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _timeAgo(comment['timestamp']),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime? time) {
    if (time == null) return 'just now';
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  // ==================== TOP BAR ====================
  Widget _buildTopBarRow({
    required String image,
    required String username,
    required bool isVerified,
    required String timeAgo,
    required bool isOwnStory,
    required int storyIndex,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent],
        ),
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: MyNetworkImage(
                imagePath: image,
                height: 36,
                width: 36,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (isVerified)
                      const Icon(Icons.verified, size: 14, color: Colors.white),
                  ],
                ),
                Text(
                  timeAgo,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
          Row(
            children: [
              if (isOwnStory)
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.delete, color: Colors.red, size: 22),
                    onPressed: () => _deleteCurrentStory(storyIndex),
                  ),
                ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 20, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== BOTTOM BAR ====================
  Widget _buildBottomBar({
    required bool isOwnStory,
    required int viewCount,
    required bool isLiked,
    required VoidCallback onLike,
    required int storyIndex,
    required String ownerFirebaseId, // to send comment as message
    required String ownerName,
  }) {
    if (isOwnStory) {
      // Owner sees view count + like + share
      return Positioned(
        bottom: 20,
        left: 16,
        right: 16,
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    Utils.kmbGenerator(viewCount),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.remove_red_eye,
                    color: Colors.white70,
                    size: 18,
                  ),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: onLike,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(isLiked),
                        color: isLiked ? Colors.red : Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  GestureDetector(
                    onTap: () =>
                        _shareCurrentStory(storyIndex, reporterStoryController),
                    child: const Icon(
                      Icons.share,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    } else {
      // Non‑owner: text field + send button (comment)
      return Positioned(
        bottom: 20,
        left: 16,
        right: 16,
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextFormField(
                    controller: _commentController,
                    onTap: () {
                      reporterStoryController.pause();
                    },
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Add a comment...',
                      hintStyle: TextStyle(color: Colors.white70),
                      border: InputBorder.none,
                    ),
                    onFieldSubmitted: (_) =>
                        _sendCommentAsMessage(ownerFirebaseId, ownerName),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: () => _sendCommentAsMessage(ownerFirebaseId, ownerName),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    shape: BoxShape.circle,
                  ),
                  child: isLoading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 1.5,
                          ),
                        )
                      : const Icon(Icons.send, color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 12),
              Row(
                children: [
                  GestureDetector(
                    onTap: onLike,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(isLiked),
                        color: isLiked ? Colors.red : Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  GestureDetector(
                    onTap: () =>
                        _shareCurrentStory(storyIndex, reporterStoryController),
                    child: const Icon(
                      Icons.share,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
  }

  bool isLoading = false;

  Future<void> _sendCommentAsMessage(
    String toFirebaseId,
    String toUserName,
  ) async {
    try {
      final comment = _commentController.text.trim();
      if (comment.isEmpty) return;
      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }
      _commentController.clear();

      reporterStoryController.pause();

      final currentStoryIndex = storyIndexNotifier.value;
      final storyItem = widget.storyList?[stIndex].story?[currentStoryIndex];
      final storyThumb = storyItem?.content ?? '';

      final storyReplyData = {
        'storyId': storyItem?.id.toString() ?? '',
        'thumb': storyThumb,
        'ownerName': widget.storyList?[stIndex].userName ?? '',
      };

      final convId = _chatProvider.getConversationId(
        Constant.firebaseId ?? "",
        toFirebaseId,
      );
      await _chatProvider.sendMessage(
        comment,
        TypeMessage.text,
        convId,
        Constant.firebaseId ?? "",
        toFirebaseId,
        storyReply: storyReplyData,
      );

      _comments.add({
        'username': pr.profileModel.result?[0].userName ?? 'You',
        'text': comment,
        'timestamp': DateTime.now(),
        'avatar': Constant.userImage,
      });

      reporterStoryController.play();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Comment sent'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      debugPrint("Adding comment error: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ==================== USER STORY ====================
  Widget buildUserStory() {
    final storyDataList = widget.storyList?[stIndex];
    if (storyDataList == null) return const SizedBox.shrink();

    // Get story owner's firebase_id (needed for sending message)
    // If not available, use a fallback (numeric id) – adjust as per your data model
    final ownerFirebaseId =
        storyDataList.firebaseId ?? storyDataList.id.toString();

    return ValueListenableBuilder<int>(
      valueListenable: storyIndexNotifier,
      builder: (context, storyDateIndex, _) {
        final currentStory = storyDataList.story?[storyDateIndex];
        final viewCount = currentStory?.totalView ?? 0;
        final isLiked = currentStory?.isLike == 1;

        return Stack(
          children: [
            KeyedSubtree(
              key: ValueKey(storyDateIndex),
              child: StoryView(
                storyItems: storyProvider.reporterStoryItems,
                controller: reporterStoryController,
                indicatorColor: Colors.grey,
                onComplete: () => Navigator.of(context).pop(),
                onVerticalSwipeComplete: (_) => Navigator.of(context).pop(),
                onStoryShow: (_, index) async {
                  storyIndexNotifier.value = index;
                  if (Constant.userID != null) {
                    final current = storyDataList.story?[index];
                    if (current != null && current.isView != 1) {
                      await storyProvider.getAddView(
                        "2",
                        current.id.toString(),
                      );
                    }
                  }
                },
                repeat: false,
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildTopBarRow(
                image: storyDataList.image ?? '',
                username: storyDataList.userName ?? '',
                isVerified: storyDataList.isVerified == 1,
                timeAgo: Utils.timeAgoCustom(
                  DateTime.parse(
                    currentStory?.createdAt ?? DateTime.now().toIso8601String(),
                  ),
                ),
                isOwnStory: Constant.userID == storyDataList.id.toString(),
                storyIndex: storyDateIndex,
              ),
            ),
            _buildBottomBar(
              isOwnStory: Constant.userID == storyDataList.id.toString(),
              viewCount: viewCount,
              isLiked: isLiked,
              storyIndex: storyDateIndex,
              onLike: () async {
                if (Utils.checkLoginUser(context)) {
                  storyProvider.getLikeDislike(
                    storyDataList.story ?? [],
                    storyDateIndex,
                  );
                }
              },
              ownerFirebaseId: ownerFirebaseId,
              ownerName: storyDataList.userName ?? '',
            ),
          ],
        );
      },
    );
  }

  // ==================== HIGHLIGHT STORY ====================
  Widget buildHighLight() {
    final storyDataList = widget.contentList?[stIndex];
    if (storyDataList == null) return const SizedBox.shrink();

    return ValueListenableBuilder<int>(
      valueListenable: storyIndexNotifier,
      builder: (context, storyDateIndex, _) {
        final createdAt = safeParseDate(
          (storyDataList.contentData?.isNotEmpty ?? false)
              ? (storyDataList.contentData?[0].createdAt ?? '')
              : null,
        );

        return Stack(
          children: [
            StoryView(
              storyItems: storyProvider.reporterStoryItems,
              controller: reporterStoryController,
              indicatorColor: Colors.grey,
              onComplete: () => Navigator.of(context).pop(),
              onVerticalSwipeComplete: (_) => Navigator.of(context).pop(),
              onStoryShow: (_, index) => storyIndexNotifier.value = index,
              repeat: false,
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: MyNetworkImage(
                          imagePath:
                              (storyDataList.contentData?.isNotEmpty ?? false)
                              ? (storyDataList.contentData?[0].image ?? '')
                              : '',
                          height: 36,
                          width: 36,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            storyDataList.title ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (createdAt != null)
                            Text(
                              Utils.timeAgoCustom(createdAt),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  DateTime? safeParseDate(String? date) {
    if (date == null || date.trim().isEmpty) return null;
    try {
      return DateTime.parse(date);
    } catch (_) {
      return null;
    }
  }

  // ==================== HIGHLIGHT SHEET ====================
  void showHighlightSheet() {
    reporterStoryController.pause();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1C1C1E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[700],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              ValueListenableBuilder<int>(
                valueListenable: storyIndexNotifier,
                builder: (context, storyDateIndex, _) {
                  return ListTile(
                    leading: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    title: const Text(
                      'Remove from Highlight',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () async {
                      Navigator.pop(ctx);
                      reporterStoryController.pause();
                      showRemoveHighlightDialog(storyDateIndex);
                    },
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.white),
                title: const Text(
                  'Edit Highlight',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  if (Utils.checkLoginUser(context)) {
                    Utils.navigatePage(
                      context,
                      EditHighlight(
                        highlightId:
                            widget.contentList?[stIndex].id.toString() ?? '',
                        title:
                            widget.contentList?[stIndex].title.toString() ?? '',
                        contentDataList:
                            widget.contentList?[stIndex].contentData ?? [],
                      ),
                      "2",
                    );
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void showRemoveHighlightDialog(int storyDateIndex) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 16),
              const Text(
                "Remove from Highlight",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "This story will be removed from your highlight. It will still be visible in your story archive (if saved).",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.grey[800],
                      ),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => removeCurrentStory(storyDateIndex),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text(
                        "Remove",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> removeCurrentStory(int storyIndex) async {
    final contentList = widget.contentList?[stIndex].contentData ?? [];
    if (storyIndex < 0 || storyIndex >= contentList.length) return;
    reporterStoryController.pause();

    final highlightId = widget.contentList?[stIndex].id.toString() ?? "";
    final contentId = contentList[storyIndex].id.toString();

    await storyProvider.getRemoveHighlight(
      highlightId,
      contentId,
      contentList,
      storyIndex,
      reporterStoryController,
    );

    if (!mounted) return;
    if (storyProvider.successModel.status == 200) {
      if (contentList.isEmpty) {
        Navigator.pop(context); // dialog
        Navigator.pop(context); // story page
        pr.getUserHighlightContent(Constant.userID ?? "");
        return;
      }
      Navigator.pop(context);
      int nextIndex = storyIndex >= contentList.length
          ? contentList.length - 1
          : storyIndex;
      storyIndexNotifier.value = nextIndex;
      reporterStoryController.play();
      pr.getUserHighlightContent(Constant.userID ?? "");
    } else {
      Utils.displaySuccessMotionToast(
        context,
        "error",
        storyProvider.successModel.message ?? "error",
        false,
      );
    }
  }
}
