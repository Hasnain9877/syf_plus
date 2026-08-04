import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../model/picked_content_model.dart';
import '../pages/gallery_image_video.dart';
import '../pages/widgets/collaborator_search_sheet.dart';
import '../webservice/apiservice.dart';
import '/pages/bottombar.dart';
import '/pages/location.dart';
import '/provider/uploadshortprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import '/widget/mynetworkimg.dart';

class UploadShort extends StatefulWidget {
  final File? videoFile;
  final File? videoImageFile;
  final String? musicId;
  final bool isEdit;
  final Map<String, dynamic>? reelData;

  const UploadShort({
    super.key,
    this.videoFile,
    this.videoImageFile,
    this.musicId,
    this.isEdit = false,
    this.reelData,
  });

  @override
  State<UploadShort> createState() => _UploadShortState();
}

class _UploadShortState extends State<UploadShort> {
  late UploadShortProvider provider;
  final TextEditingController titleController = TextEditingController();
  String fullAddress = "",
      address = "",
      area = "",
      city = "",
      country = "",
      pinCode = "",
      state = "",
      latitude = "",
      longitude = "";
  File? _newCoverFile;
  bool _videoChanged = false;
  String? _newVideoFilename;



@override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider = Provider.of<UploadShortProvider>(context, listen: false);
      if (widget.isEdit && widget.reelData != null) {
        _preFillEditData();
      } else if (!widget.isEdit) {
        // New reel: set the passed media
        if (widget.videoFile != null && widget.videoImageFile != null) {
          provider.saveMedia(true, widget.videoFile!, widget.videoImageFile!);
        }
      }
    });
  }

  void _preFillEditData() {
    final data = widget.reelData!;
    titleController.text = data['title'] ?? '';
    provider.toggleLike(data['is_like'] ?? 1);
    provider.toggleComment(data['is_comment'] ?? 1);
    provider.toggleDownload(data['is_download'] ?? 0);
    fullAddress = data['address'] ?? '';
    address = data['address'] ?? '';
    area = data['area'] ?? '';
    city = data['city'] ?? '';
    state = data['state'] ?? '';
    country = data['country'] ?? '';
    pinCode = data['pincode'] ?? '';
    latitude = data['latitude'] ?? '';
    longitude = data['longitude'] ?? '';
    if (data['is_schedule'] == 1 && data['schedule_at'] != null) {
      provider.setSchedule(true);
      DateTime dt = DateTime.parse(data['schedule_at']);
      provider.pickDate(dt);
      provider.pickTime(TimeOfDay.fromDateTime(dt));
    }
    if (data['collaborators'] != null && data['collaborators'] is List) {
      for (var collab in data['collaborators']) {
        provider.addCollaborator(collab);
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    if (!widget.isEdit) provider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: appbgcolor,
        appBar: AppBar(
          backgroundColor: appbgcolor,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: InkWell(
            onTap: () => _showExitDialog(),
            child: Icon(Icons.arrow_back, size: 24, color: Colors.white),
          ),
          title: MyText(
            text: widget.isEdit ? "Edit Reel" : "Upload Reel",
            multilanguage: false,
            color: Colors.white,
            fontsizeNormal: Dimens.textBig,
            fontwaight: FontWeight.w600,
          ),
        ),
        bottomNavigationBar: _uploadButton(),
        body: Consumer<UploadShortProvider>(
          builder: (context, _, child) => SingleChildScrollView(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCoverSection(),
                const SizedBox(height: 20),
                _buildTitleField(),
                const SizedBox(height: 16),
                _buildVideoSection(),
                const SizedBox(height: 16),
                _buildLocation(),
                const SizedBox(height: 16),
                _buildToggles(),
                _buildSchedule(),
                _buildCollaboratorsSection(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoverSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MyText(
          text: "Cover Preview",
          multilanguage: false,
          color: Colors.white,
          fontsizeNormal: Dimens.textBig,
          fontwaight: FontWeight.w600,
        ),
        const SizedBox(height: 8),
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _getCoverWidget(),
          ),
        ),
      ],
    );
  }

  Widget _getCoverWidget() {
    if (_newCoverFile != null) {
      return Image.file(_newCoverFile!, fit: BoxFit.cover);
    }
    if (widget.isEdit &&
        widget.reelData != null &&
        widget.reelData!['portrait_img'] != null) {
      return MyNetworkImage(
        imagePath: widget.reelData!['portrait_img'],
        fit: BoxFit.cover,
      );
    }
    if (!widget.isEdit && provider.pickedCoverFile != null) {
      return Image.file(provider.pickedCoverFile!, fit: BoxFit.cover);
    }
    return Container(
      alignment: Alignment.center,
      child: MyText(
        text: "no_cover",
        multilanguage: true,
        color: Colors.white70,
      ),
    );
  }

  Widget _buildTitleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MyText(
          text: "description",
          multilanguage: true,
          color: Colors.white,
          fontsizeNormal: Dimens.textBig,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: titleController,
          minLines: 3,
          maxLines: 6,
          style: GoogleFonts.inter(color: Colors.white),
          decoration: InputDecoration(
            hintText: Locales.string(context, "enteryourpostdiscription"),
            hintStyle: GoogleFonts.inter(color: Colors.white70),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.white),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.white),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MyText(
          text: "video",
          multilanguage: true,
          color: Colors.white,
          fontsizeNormal: Dimens.textBig,
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: _replaceVideo,
          icon: const Icon(Icons.videocam, color: Colors.white),
          label: MyText(
            text: _videoChanged ? "Video Changed" : "Change Video",
            multilanguage: false,
            color: Colors.white,
          ),
          style: ElevatedButton.styleFrom(backgroundColor: colorPrimary),
        ),
        if (_videoChanged && _newVideoFilename != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: MyText(
              text: "New Video Ready",
              multilanguage: false,
              color: Colors.green,
              fontsizeNormal: Dimens.textSmall,
            ),
          ),
      ],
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
      child: Row(
        children: [
          const Icon(Icons.location_on, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(
            child: MyText(
              color: white,
              multilanguage: (fullAddress.isEmpty) ? true : false,
              text: fullAddress.isEmpty ? "add_location" : fullAddress,
              textalign: TextAlign.left,
              fontsizeNormal: Dimens.textTitle,
              maxline: 4,
              fontwaight: FontWeight.w400,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
        ],
      ),
    );
  }

  Widget _buildToggles() {
    return Column(
      children: [
        _toggleRow(
          FontAwesomeIcons.thumbsUp,
          "allow_like",
          provider.isLike == 1,
          (v) => provider.toggleLike(v ? 1 : 0),
        ),
        _toggleRow(
          FontAwesomeIcons.comment,
          "allow_comments",
          provider.isComment == 1,
          (v) => provider.toggleComment(v ? 1 : 0),
        ),
        _toggleRow(
          FontAwesomeIcons.download,
          "allow_download",
          provider.isDownload == 1,
          (v) => provider.toggleDownload(v ? 1 : 0),
        ),
      ],
    );
  }

  Widget _toggleRow(
    FaIconData icon,
    String label,
    bool value,
    Function(bool) onChanged,
  ) {
    return Row(
      children: [
        FaIcon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 15),
        Expanded(
          child: MyText(
            color: white,
            text: label,
            multilanguage: true,
            textalign: TextAlign.left,
            fontsizeNormal: Dimens.textTitle,
            maxline: 1,
            fontwaight: FontWeight.bold,
            overflow: TextOverflow.ellipsis,
            fontstyle: FontStyle.normal,
          ),
        ),
        Switch(value: value, onChanged: onChanged, activeThumbColor: colorPrimary),
      ],
    );
  }

  Widget _buildSchedule() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: MyText(
                text: "is_schedule",
                color: white,
                multilanguage: true,
                fontsizeNormal: Dimens.textBig,
                fontwaight: FontWeight.w700,
              ),
            ),
            Switch(
              value: provider.isSchedule,
              onChanged: (v) => provider.setSchedule(v),
              activeThumbColor: colorPrimary,
            ),
          ],
        ),
        if (provider.isSchedule) ...[
          const SizedBox(height: 12),
          _scheduleTile(
            "schedule_date",
            provider.selectedDate != null
                ? DateFormat("yyyy-MM-dd").format(provider.selectedDate!)
                : "Select date",
            () async {
              DateTime? date = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime(2100),
              );
              if (date != null) provider.pickDate(date);
            },
          ),
          const SizedBox(height: 12),
          _scheduleTile(
            "schedule_time",
            provider.selectedTime != null
                ? _formatTime(provider.selectedTime!)
                : "Select time",
            () async {
              TimeOfDay? time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.now(),
              );
              if (time != null) provider.pickTime(time);
            },
          ),
        ],
      ],
    );
  }

  Widget _scheduleTile(String label, String value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MyText(
                  text: label,
                  multilanguage: true,
                  color: Colors.white70,
                  fontsizeNormal: Dimens.textSmall,
                ),
                const SizedBox(height: 4),
                MyText(
                  text: value,
                  color: Colors.white,
                  fontsizeNormal: Dimens.textMedium,
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
        ],
      ),
    );
  }

  Widget _uploadButton() {
    return Consumer<UploadShortProvider>(
      builder: (context, provider, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 25),
          child: InkWell(
            onTap: provider.uploadLoading ? null : _upload,
            child: Container(
              height: 55,
              width: MediaQuery.of(context).size.width,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorPrimary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: provider.uploadLoading
                    ? Row(
                        spacing: 10,
                        mainAxisAlignment: .center,
                        crossAxisAlignment: .center,
                        children: [
                          CircularProgressIndicator(
                            color: white,
                            value: provider.uploadProgress / 100,
                            strokeWidth: 3.0,
                            backgroundColor: lightgray,
                          ),
                          MyText(
                            text:
                                "${provider.uploadProgress.toStringAsFixed(0)}%",
                            textalign: TextAlign.center,
                            color: white,
                            fontsizeNormal: Dimens.textBig,
                            maxline: 1,
                            multilanguage: false,
                            fontwaight: FontWeight.bold,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ],
                      )
                    : MyText(
                        multilanguage: true,
                        color: white,
                        text: "upload",
                        fontsizeNormal: Dimens.textBig,
                        fontwaight: FontWeight.w700,
                        maxline: 1,
                        overflow: TextOverflow.ellipsis,
                        textalign: TextAlign.center,
                        fontstyle: FontStyle.normal,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _replaceVideo() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GalleryImageVideo(uploadType: "reel", isForEdit: true),
      ),
    );
    if (result != null &&
        result is List<PickedMediaModel> &&
        result.isNotEmpty) {
      final asset = result.first;
      final videoFile = File(asset.videoContentUrl!);
      final thumbFile = File(asset.imageContentUrl!);

      // Store pending files for later upload
      _pendingVideoFile = videoFile;
      _pendingCoverFile = thumbFile;
      _videoChanged = true;

      setState(() {
        _newCoverFile = thumbFile;
      });
    }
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
      provider.addCollaborator(selected);
    }
  }

  Widget _buildCollaboratorsSection() {
    return Column(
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
            if (provider.collaborators.length < 10)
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
          children: provider.collaborators.map((collab) {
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
              onDeleted: () => provider.removeCollaborator(collab['id']),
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
    );
  }

  // Add these variables at the top
  File? _pendingVideoFile;
  File? _pendingCoverFile;

  Future<void> _upload() async {
    if (titleController.text.trim().isEmpty) {
      Utils.showSnackbar(context, "enter_post_description", true);
      return;
    }
    if (!widget.isEdit &&
        (provider.videoFile == null || provider.pickedCoverFile == null)) {
      Utils.showSnackbar(context, "select_video_and_cover", true);
      return;
    }
    provider.setShortUploadLoading(true);
    try {
      if (widget.isEdit) {
        String? uploadedVideoFileName;
        if (_videoChanged && _pendingVideoFile != null) {
          provider.setShortUploadLoading(true);
          uploadedVideoFileName = await provider.uploadVideoOnly(
            _pendingVideoFile!,
          );
          if (uploadedVideoFileName == null) {
            if (mounted) {
              Utils.displaySuccessMotionToast(
                context,
                "error",
                "Video upload failed",
                false,
              );
            }

            return;
          }
        }

        final result = await ApiService().updateReel(
          reelId: widget.reelData!['id'].toString(),
          title: titleController.text,
          portraitImg: _videoChanged ? _pendingCoverFile : null,
          videoFileName: _videoChanged
              ? uploadedVideoFileName
              : widget.reelData!['content'],
          musicId: null,
          isLike: provider.isLike,
          isComment: provider.isComment,
          isDownload: provider.isDownload,
          isSubscription: provider.isSubscription ? 1 : 0,
          isSchedule: provider.isSchedule ? 1 : 0,
          scheduleAt: provider.isSchedule
              ? "${DateFormat("yyyy-MM-dd").format(provider.selectedDate!)} ${_formatTime(provider.selectedTime!)}"
              : null,
          address: address,
          area: area,
          city: city,
          state: state,
          country: country,
          pincode: pinCode,
          latitude: latitude,
          longitude: longitude,
          collaborators: provider.collaboratorsJson,
        );
        if (result.status == 200) {
          if (mounted) {
            Utils.displaySuccessMotionToast(
              context,
              "success",
              "Reel updated",
              false,
            );
          }

          Utils.navigatePage(
            context,
            Bottombar(bottomIndex: 4, userId: Constant.userID, isAd: "0"),
            "2",
          );
        } else {
          if (mounted) {
            Utils.displaySuccessMotionToast(
              context,
              "error",
              result.message ?? "Update failed",
              false,
            );
          }
        }
      } else {
        // Upload new reel
        await provider.processShortInChunks(
          videoFileOrBytes: provider.videoFile!,
          title: titleController.text,
          portraitImage: provider.pickedCoverFile,
          musicId: widget.musicId ?? "",
          isSchedule: provider.scheduleValue,
          scheduleAt:
              "${DateFormat("yyyy-MM-dd").format(provider.selectedDate ?? DateTime.now())} ${_formatTime(provider.selectedTime ?? TimeOfDay.now())}",
          address: address,
          area: area,
          city: city,
          state: state,
          country: country,
          pincode: pinCode,
          latitude: latitude,
          longitude: longitude,
          collaborators: provider.collaboratorsJson,
        );
        if (provider.uploadVideoModel.status == 200) {
          Utils.displaySuccessMotionToast(
            context,
            "success",
            "Reel uploaded",
            false,
          );
          // Clear state and navigate home
          provider.clearProvider();
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => Bottombar(userId: Constant.userID ?? ""),
            ),
            (route) => false,
          );
        } else {
          Utils.displaySuccessMotionToast(
            context,
            "error",
            provider.uploadVideoModel.message ?? "Upload failed",
            false,
          );
        }
      }
    } catch (e) {
      Utils.displaySuccessMotionToast(context, "error", e.toString(), false);
    } finally {
      provider.setShortUploadLoading(false);
    }
  }

  String _formatTime(TimeOfDay time) =>
      "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";

  Future<void> _showExitDialog() async {
    final exit = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E), // Dark card background
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: MyText(
          text: "confirmexit",
          multilanguage: true,
          color: Colors.white,
          fontsizeNormal: Dimens.textTitle,
          fontwaight: FontWeight.w700,
        ),
        content: MyText(
          text: "confirmexitdisc",
          multilanguage: true,
          color: Colors.white70,
          fontsizeNormal: Dimens.textMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: MyText(
              text: "cancel",
              multilanguage: true,
              color: Colors.grey,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: MyText(
              text: "discart",
              multilanguage: true,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
    if (exit == true && mounted) Navigator.pop(context);
  }
}
