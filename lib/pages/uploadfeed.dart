import 'dart:convert';
import '../model/feedmodel.dart';
import '/model/picked_content_model.dart';
import '/pages/bottombar.dart';
import '/pages/location.dart';
import '/provider/uploadfeedprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'gallery_image_video.dart';
import '../reels/music_bottomsheet_open.dart';
import '../reels/music_bottomsheet_open_provider.dart';
import 'widgets/collaborator_search_sheet.dart';

class UploadFeed extends StatefulWidget {
  final String? feedContentJson;
  final List<PickedMediaModel>? mediaFile;
  final bool isEdit;
  final Result? feedData;
  final String uploadType;

  const UploadFeed({
    super.key,
    required this.feedContentJson,
    required this.mediaFile,
    this.isEdit = false,
    this.feedData,
    this.uploadType = 'feed',
  });

  @override
  State<UploadFeed> createState() => _UploadFeedState();
}

class _UploadFeedState extends State<UploadFeed> {
  late UploadFeedProvider uploadFeedProvider;
  TextEditingController discriptionController = TextEditingController();

  String fullAddress = "";
  String address = "";
  String area = "";
  String city = "";
  String country = "";
  String pinCode = "";
  String state = "";
  String latitude = "";
  String longitude = "";

  List<PickedMediaModel>? _selectedMedia;

  @override
  void initState() {
    super.initState();
    uploadFeedProvider = Provider.of<UploadFeedProvider>(
      context,
      listen: false,
    );

    if (widget.isEdit && widget.feedData != null) {
      _selectedMedia = widget.feedData!.feedContent
          ?.map(
            (c) => PickedMediaModel(
              assetId: c.id.toString(),
              contentType: c.contentType.toString(),
              image: c.image ?? '',
              videoName: c.video ?? '',
              imageContentUrl: c.image ?? '',
              videoContentUrl: c.video ?? '',
            ),
          )
          .toList();
    } else {
      _selectedMedia = widget.mediaFile ?? [];
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isEdit && widget.feedData != null) {
        final feed = widget.feedData!;
        discriptionController.text = feed.description ?? '';
        uploadFeedProvider.setLike(feed.isLike ?? 1);
        uploadFeedProvider.setComment(feed.isComment ?? 1);
        fullAddress = feed.address ?? '';
        address = feed.address ?? '';
        area = feed.area ?? '';
        city = feed.city ?? '';
        state = feed.state ?? '';
        country = feed.country ?? '';
        pinCode = feed.pincode ?? '';
        latitude = feed.latitude ?? '';
        longitude = feed.longitude ?? '';
        final collabList = feed.collaborators ?? [];
        for (var collab in collabList) {
          uploadFeedProvider.addCollaborator({
            'id': collab['id'],
            'user_name': collab['user_name'] ?? '',
            'full_name': collab['full_name'] ?? '',
            'image': collab['image'] ?? '',
          });
        }
      }
    });
  }

  @override
  void dispose() {
    discriptionController.dispose();
    uploadFeedProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    printLog("Build: _selectedMedia length = ${_selectedMedia?.length}");
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: appbgcolor,
        appBar: Utils.myAppBarWithBack(context, "uploadpost", true),
        bottomNavigationBar: BottomAppBar(
          color: transparent,
          child: uploadButton(),
        ),
        body: Consumer<UploadFeedProvider>(
          builder: (context, provider, child) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMediaSection(),
                  const SizedBox(height: 20),
                  Utils.buildGradLine(),
                  const SizedBox(height: 14),
                  _buildTitleField(),
                  const SizedBox(height: 14),
                  _buildMusicSelector(),
                  const SizedBox(height: 14),
                  Utils.buildGradLine(),
                  const SizedBox(height: 14),
                  _buildLocation(),
                  const SizedBox(height: 14),
                  Utils.buildGradLine(),
                  _buildLike(),
                  Utils.buildGradLine(),
                  _buildComment(),
                  Utils.buildGradLine(),
                  if (Constant.isEligible == "1" &&
                      Constant.isSubscription == "1") ...[
                    Utils.buildGradLine(),
                  ],
                  _buildCollaboratorsSection(),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMusicSelector() {
    return Consumer<MusicBottomsheetOpenProvider>(
      builder: (context, music, _) {
        final selected = music.hasSelectedMusic && (music.selectMusicId ?? '').isNotEmpty;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: InkWell(
            onTap: () async {
              await showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => const MusicBottomsheetOpen(),
              );
              if (!mounted) return;
              uploadFeedProvider.setMusic(music.selectMusicId, music.selectMusicTitle, startMs: (music.audioStartSec * 1000).round(), endMs: ((music.audioStartSec + music.clipLength) * 1000).round());
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white24),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.music_note, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      selected ? (music.selectMusicTitle ?? 'Selected sound') : 'Add music',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (selected)
                    IconButton(
                      onPressed: () {
                        music.clearSelectedMusic();
                        uploadFeedProvider.setMusic(null, null);
                      },
                      icon: const Icon(Icons.close, color: Colors.white70),
                    )
                  else
                    const Icon(Icons.search, color: Colors.white70),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCollaboratorsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: MyText(
                  text: "Collaborators (Max 10)",
                  multilanguage: false,
                  color: Colors.white,
                  fontsizeNormal: Dimens.textBig,
                  fontwaight: FontWeight.w700,
                ),
              ),
              if (uploadFeedProvider.collaborators.length < 10)
                TextButton.icon(
                  onPressed: _openCollaboratorSearch,
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: MyText(
                    text: "Add",
                    multilanguage: false,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: uploadFeedProvider.collaborators.map((collab) {
              return Chip(
                avatar: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: MyNetworkImage(
                    imagePath: collab['image'] ?? '',
                    width: 24,
                    height: 24,
                    fit: BoxFit.cover,
                  ),
                ),
                label: MyText(
                  text: collab['full_name'] ?? collab['user_name'] ?? '',
                  color: Colors.white,
                ),
                onDeleted: () =>
                    uploadFeedProvider.removeCollaborator(collab['id']),
                deleteIcon: const Icon(
                  Icons.close,
                  size: 16,
                  color: Colors.white,
                ),
                backgroundColor: Colors.grey[800],
              );
            }).toList(),
          ),
          const Divider(height: 24),
        ],
      ),
    );
  }

  Future<void> _openCollaboratorSearch() async {
    final selected = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CollaboratorSearchSheet(
        onSelect: (user) => Navigator.pop(context, user),
      ),
    );
    if (selected != null && mounted) {
      uploadFeedProvider.addCollaborator(selected);
    }
  }

  // ==================== MEDIA SECTION ====================
  Widget _buildMediaSection() {
    final mediaList = _selectedMedia ?? [];
    if (mediaList.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              ...mediaList.map(
                (media) => Stack(
                  children: [
                    MyNetworkImage(
                      imagePath: media.imageContentUrl ?? "",
                      height: 200,
                      width: 200,
                      radius: 10,
                      fit: BoxFit.fill,
                    ),
                    if (media.contentType == "2")
                      const Positioned(
                        bottom: 6,
                        left: 6,
                        child: Icon(
                          Icons.videocam,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: ElevatedButton.icon(
            onPressed: _changeMedia,
            icon: const Icon(Icons.edit, color: Colors.white),
            label: const Text("Change Media"),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorPrimary,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _changeMedia() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            GalleryImageVideo(uploadType: "feed", isForEdit: true),
      ),
    );
    if (result != null && result is List<PickedMediaModel>) {
      setState(() {
        _selectedMedia = List.from(result);
      });
    } else {
      printLog("Result is not a List<PickedMediaModel> or is null");
    }
  }

  // ==================== FORM FIELDS ====================
  Widget _buildTitleField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          MyText(
            color: white,
            multilanguage: true,
            text: "description",
            fontsizeNormal: Dimens.textBig,
            fontwaight: FontWeight.w700,
          ),
          TextFormField(
            controller: discriptionController,
            minLines: 3,
            maxLines: 6,
            style: GoogleFonts.inter(fontSize: 14, color: white),
            decoration: InputDecoration(
              hintText: Locales.string(context, "enteryourpostdiscription"),
              hintStyle: GoogleFonts.inter(fontSize: 14, color: white),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: white, width: 1.5),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: white, width: 1.5),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocation() {
    return InkWell(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => Location()),
        );
        if (result != null && mounted) {
          setState(() {
            fullAddress = result['full_address'];
            address = result['address'];
            area = result['area'];
            city = result['city'];
            state = result['state'];
            country = result['country'];
            pinCode = result['pin_code'];
            latitude = result['latitude'];
            longitude = result['longitude'];
          });
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          spacing: 10,
          children: [
            const Icon(Icons.location_on, size: 20, color: white),
            Expanded(
              child: MyText(
                color: white,
                multilanguage: fullAddress.isEmpty,
                text: fullAddress.isEmpty ? "add_location" : fullAddress,
                fontsizeNormal: Dimens.textTitle,
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 20, color: white),
          ],
        ),
      ),
    );
  }

  Widget _buildLike() => _buildSwitchRow(
    FontAwesomeIcons.thumbsUp,
    "allow_like",
    uploadFeedProvider.isLike == 1,
    (v) => uploadFeedProvider.toggleLike(),
  );
  Widget _buildComment() => _buildSwitchRow(
    FontAwesomeIcons.comment,
    "allow_comments",
    uploadFeedProvider.isComment == 1,
    (v) => uploadFeedProvider.toggleComment(),
  );
  Widget _buildSwitchRow(
    FaIconData icon,
    String label,
    bool value,
    Function(bool) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          FaIcon(icon, size: 20, color: white),
          const SizedBox(width: 10),
          Expanded(
            child: MyText(
              color: white,
              multilanguage: true,
              text: label,
              fontsizeNormal: Dimens.textTitle,
              fontwaight: FontWeight.w700,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: colorPrimary,
            inactiveThumbColor: black,
            activeThumbColor: white,
            inactiveTrackColor: gray,
          ),
        ],
      ),
    );
  }

  // ==================== UPLOAD BUTTON & API ====================
  Widget uploadButton() {
    return Consumer<UploadFeedProvider>(
      builder: (context, provider, child) {
        return InkWell(
          onTap: () async {
            if (discriptionController.text.isEmpty) {
              Utils.displaySuccessMotionToast(
                context,
                "info",
                "Please enter description",
                false,
              );
            } else if (_selectedMedia == null || _selectedMedia!.isEmpty) {
              Utils.displaySuccessMotionToast(
                context,
                "info",
                "Please pick image or video",
                false,
              );
            } else {
              await _upload();
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: provider.uploadLoading
                ? 100
                : MediaQuery.of(context).size.width,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: colorPrimary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: provider.uploadLoading
                ? const CircularProgressIndicator(color: white, strokeWidth: 2)
                : MyText(
                    color: white,
                    multilanguage: true,
                    text: "upload",
                    fontsizeNormal: Dimens.textTitle,
                    fontwaight: FontWeight.w700,
                  ),
          ),
        );
      },
    );
  }

  Future<void> _upload() async {
    final media = _selectedMedia ?? widget.mediaFile ?? const <PickedMediaModel>[];
    if (widget.uploadType == 'feed' && media.any((item) => item.contentType != '1')) {
      Utils.displaySuccessMotionToast(context, 'info', 'Feeds accepts images only', false);
      return;
    }
    if (widget.uploadType == 'video' && media.any((item) => item.contentType != '2')) {
      Utils.displaySuccessMotionToast(context, 'info', 'Videos accepts video files only', false);
      return;
    }
    uploadFeedProvider.setFeedUploadLoading(true);
    try {
      if (widget.isEdit && widget.feedData != null) {
        final updatedJson = jsonEncode(
          _selectedMedia!
              .map(
                (m) => {
                  'content_type': int.parse(m.contentType ?? '1'),
                  'image': m.image ?? '',
                  'video': m.videoName ?? '',
                },
              )
              .toList(),
        );
        await uploadFeedProvider.updatePost(
          widget.feedData!.id.toString(),
          discriptionController.text,
          uploadFeedProvider.isLike,
          uploadFeedProvider.isComment,
          updatedJson,
          address,
          area,
          city,
          state,
          country,
          pinCode,
          latitude,
          longitude,
          uploadFeedProvider.isSubscription ? "1" : "0",
          uploadFeedProvider.collaboratorsJson,
        );
      } else {
        await uploadFeedProvider.uploadPost(
          discriptionController.text,
          uploadFeedProvider.isLike,
          uploadFeedProvider.isComment,
          widget.feedContentJson ?? '',
          address,
          area,
          city,
          state,
          country,
          pinCode,
          latitude,
          longitude,
          uploadFeedProvider.isSubscription ? "1" : "0",
          uploadFeedProvider.collaboratorsJson,
        );
      }

      if (!mounted) return;
      if (uploadFeedProvider.successModel.status == 200) {
        Utils.displaySuccessMotionToast(
          context,
          "success",
          uploadFeedProvider.successModel.message ?? "",
          false,
        );
        Utils.navigatePage(
          context,
          Bottombar(userId: Constant.userID, isAd: "0"),
          "",
        );
      } else {
        Utils.displaySuccessMotionToast(
          context,
          "error",
          uploadFeedProvider.successModel.message ?? "",
          false,
        );
      }
    } catch (e) {
      if (mounted) {
        Utils.displaySuccessMotionToast(
          context,
          "error",
          uploadFeedProvider.successModel.message ?? "",
          false,
        );
      }
    } finally {
      uploadFeedProvider.setFeedUploadLoading(false);
    }
  }
}
/* ─────────────────────────── Local model ─────────────────────────── */

class MentionUser {
  final String image;
  final String fullName;
  final String userName;
  const MentionUser({
    required this.image,
    required this.fullName,
    required this.userName,
  });
}

/* ─────────────────────── Mention bottom sheet ─────────────────────── */

class MentionBottomSheet extends StatefulWidget {
  final List<MentionUser> users;
  final void Function(String userName) onUserSelected;

  const MentionBottomSheet({
    super.key,
    required this.users,
    required this.onUserSelected,
  });

  @override
  State<MentionBottomSheet> createState() => _MentionBottomSheetState();
}

class _MentionBottomSheetState extends State<MentionBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<MentionUser> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = List.from(widget.users);
    _searchController.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _searchController.text.toLowerCase();
    setState(() {
      _filtered = widget.users
          .where(
            (u) =>
                u.fullName.toLowerCase().contains(q) ||
                u.userName.toLowerCase().contains(q),
          )
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearch);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: gray,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: MyText(
                color: white,
                multilanguage: true,
                text: "mention",
                fontsizeNormal: Dimens.textBig,
                fontwaight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextFormField(
                controller: _searchController,
                cursorColor: white,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: white,
                  fontWeight: FontWeight.w400,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  isCollapsed: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  hintText: "Search...",
                  hintStyle: GoogleFonts.inter(
                    fontSize: 14,
                    color: gray,
                    fontWeight: FontWeight.w400,
                  ),
                  prefixIcon: const Icon(Icons.search, color: gray, size: 18),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide: BorderSide(color: gray, width: 1),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide: BorderSide(color: white, width: 1),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _filtered.isEmpty
                  ? const SizedBox.shrink()
                  : ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final user = _filtered[index];
                        return InkWell(
                          splashColor: transparent,
                          focusColor: transparent,
                          highlightColor: transparent,
                          hoverColor: transparent,
                          onTap: () {
                            widget.onUserSelected(user.userName);
                            Navigator.pop(context);
                          },
                          child: Row(
                            spacing: 12,
                            crossAxisAlignment: .center,
                            children: [
                              MyNetworkImage(
                                imagePath: user.image,
                                height: 42,
                                width: 42,
                                radius: 200,
                                fit: BoxFit.cover,
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: .start,
                                  mainAxisAlignment: .center,
                                  spacing: 2,
                                  children: [
                                    if (user.fullName.isNotEmpty)
                                      MyText(
                                        color: white,
                                        multilanguage: false,
                                        text: user.fullName,
                                        fontsizeNormal: Dimens.textMedium,
                                        maxline: 1,
                                        fontwaight: FontWeight.w600,
                                        overflow: TextOverflow.ellipsis,
                                        fontstyle: FontStyle.normal,
                                      ),
                                    MyText(
                                      color: gray,
                                      multilanguage: false,
                                      text: '@${user.userName}',
                                      fontsizeNormal: Dimens.textSmall,
                                      maxline: 1,
                                      fontwaight: FontWeight.w400,
                                      overflow: TextOverflow.ellipsis,
                                      fontstyle: FontStyle.normal,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
