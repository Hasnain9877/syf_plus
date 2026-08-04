import 'dart:async';
import 'dart:io';

import 'package:custom_clippers/custom_clippers.dart';
import 'package:lottie/lottie.dart';
import '/model/chatmodel/chatmessagemodel.dart';
import '/pages/fullscreenimage.dart';
import '/provider/chatprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/firebaseconstant.dart';
import '/utils/sharedpre.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import '/widget/mytext.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class Message extends StatefulWidget {
  final String? toUserName, toChatId, profileImg, bioData, number;
  const Message({
    super.key,
    required this.toUserName,
    required this.toChatId,
    required this.profileImg,
    required this.bioData,
    this.number,
  });

  @override
  State<Message> createState() => _MessageState();
}

class _MessageState extends State<Message> {
  SharedPre sharePref = SharedPre();
  /* store message and create blank list */

  String? groupChatId = "";

  File? imageFile;
  // bool isLoading = false;
  String imageUrl = "";

  late ChatProvider chatProvider;
  final _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode focusNode = FocusNode();

  Timer? _typingTimer;

  @override
  void initState() {
    printLog("My To user id ====> ${widget.toChatId}");
    super.initState();
    chatProvider = Provider.of<ChatProvider>(context, listen: false);
    getUserData();
    _messageController.addListener(_onTextChanged);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // reversed list: maxScrollExtent = top (oldest messages)
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !chatProvider.isLoadingMore &&
        chatProvider.hasMoreMessages) {
      chatProvider.loadMoreMessages();
    }
  }

  /// Called every time the text field changes. Debounces typing status updates.
  void _onTextChanged() {
    final myId = Constant.firebaseId ?? "";
    final gid = groupChatId ?? "";
    if (myId.isEmpty || gid.isEmpty) return;

    // Set typing = true immediately
    chatProvider.setTypingStatus(gid, myId, true);

    // Reset the debounce timer – clears typing after 1.5 s of inactivity
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(milliseconds: 1000), () {
      chatProvider.setTypingStatus(gid, myId, false);
    });
  }

  Future<void> getUserData() async {
    if ((Constant.firebaseId ?? "").compareTo(widget.toChatId ?? "") > 0) {
      groupChatId = '${Constant.firebaseId}-${widget.toChatId}';
    } else {
      groupChatId = '${widget.toChatId}-${Constant.firebaseId}';
    }

    printLog("GroupChatId ===> $groupChatId");

    // Start message listener immediately so messages appear as fast as possible
    chatProvider.listenToChatMessages(
      Constant.firebaseId ?? "",
      widget.toChatId ?? "",
    );

    // Run housekeeping in background — do NOT await these before loading messages
    chatProvider.addFieldsInFirestore(
      FirestoreConstants.pathMessageCollection,
      groupChatId ?? "",
      Constant.firebaseId ?? "",
      widget.toChatId ?? "",
    );
    chatProvider.updateDataFirestore(
      FirestoreConstants.pathUserCollection,
      Constant.firebaseId ?? "",
      {"chattingWith": widget.toChatId, "isOnline": true},
    );
  }

  @override
  void dispose() {
    // Clear typing and online status before leaving
    _typingTimer?.cancel();
    final myId = Constant.firebaseId ?? "";
    final gid = groupChatId ?? "";
    if (myId.isNotEmpty && gid.isNotEmpty) {
      chatProvider.setTypingStatus(gid, myId, false);
    }
    chatProvider.setUserOnlineStatus(myId, false);

    _messageController.removeListener(_onTextChanged);
    _messageController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    focusNode.dispose();
    chatProvider.clearMessage();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        backgroundColor: appbgcolor,
        appBar: AppBar(
          centerTitle: false,
          elevation: 0,
          surfaceTintColor: transparent,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: transparent,
            systemNavigationBarColor: transparent,
          ),
          backgroundColor: appbgcolor,
          leading: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
            child: const Padding(
              padding: EdgeInsets.all(10),
              child: Icon(Icons.arrow_back_ios, color: white),
            ),
          ),
          titleSpacing: 0,
          title: Row(
            crossAxisAlignment: .center,
            mainAxisAlignment: .start,
            spacing: 10,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(200),
                child: MyNetworkImage(
                  imagePath: widget.profileImg ?? "",
                  fit: BoxFit.cover,
                  height: 44,
                  width: 44,
                ),
              ),
              Expanded(
                child: StreamBuilder<bool>(
                  stream: chatProvider.getTypingStream(
                    groupChatId ?? "",
                    widget.toChatId ?? "",
                  ),
                  initialData: false,
                  builder: (_, snapshot) {
                    final isTyping = snapshot.data ?? false;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        MyText(
                          color: white,
                          text: widget.toUserName ?? "",
                          fontsizeNormal: Dimens.textTitle,
                          fontwaight: FontWeight.w600,
                          maxline: 1,
                          multilanguage: false,
                          overflow: TextOverflow.ellipsis,
                          textalign: TextAlign.start,
                          fontstyle: FontStyle.normal,
                        ),
                        if (isTyping)
                          MyText(
                            color: green,
                            text: "typing...",
                            fontsizeNormal: Dimens.textSmall,
                            fontwaight: FontWeight.w400,
                            maxline: 1,
                            multilanguage: false,
                            overflow: TextOverflow.ellipsis,
                            textalign: TextAlign.start,
                            fontstyle: FontStyle.italic,
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          actions: [
            InkWell(
              onTap: () {
                Utils.makePhoneCall(widget.number ?? "");
              },
              borderRadius: BorderRadius.circular(8),
              child: const Icon(Icons.call, color: white, size: 18),
            ),
            const SizedBox(width: 15),
            InkWell(
              onTap: () {
                showClearDialog();
              },
              borderRadius: BorderRadius.circular(8),
              child: const Icon(Icons.delete, size: 20, color: white),
            ),
            const SizedBox(width: 10),
          ],
        ),
        body: Consumer<ChatProvider>(
          builder: (context, chatProvider, child) {
            return Column(
              crossAxisAlignment: .start,
              spacing: 10,
              children: [
                Expanded(child: _buildMessageShow()),
                _buildTypingIndicatorRow(),
                SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 0, 0, 0),
                    margin: EdgeInsets.only(bottom: 20, left: 25, right: 25),
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      color: transparent,
                      border: Border.all(
                        width: 1,
                        color: white,
                        style: BorderStyle.solid,
                      ),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      crossAxisAlignment: .center,
                      mainAxisAlignment: .start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _messageController,
                            keyboardType: TextInputType.text,
                            textInputAction: TextInputAction.go,
                            autofocus: false,
                            showCursor: true,
                            cursorColor: white,
                            style: GoogleFonts.inter(
                              fontSize: Dimens.textMedium,
                              fontStyle: FontStyle.normal,
                              color: white,
                              letterSpacing: 0,
                              fontWeight: FontWeight.w500,
                            ),
                            onFieldSubmitted: (value) {
                              if (value.isNotEmpty) {
                                messageSendButton(
                                  _messageController.text.toString(),
                                  TypeMessage.text,
                                );
                              } else {
                                Utils.displaySuccessMotionToast(
                                  context,
                                  "error",
                                  "please_write_a_message",
                                  true,
                                );
                              }
                            },
                            decoration: InputDecoration(
                              hintText: "Type your message....",
                              border: InputBorder.none,
                              errorBorder: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              hintStyle: GoogleFonts.inter(
                                fontSize: Dimens.textMedium,
                                fontStyle: FontStyle.normal,
                                color: white,
                                letterSpacing: 0,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        InkWell(
                          splashColor: transparent,
                          focusColor: transparent,
                          hoverColor: transparent,
                          highlightColor: transparent,
                          onTap: () {
                            showAttchmentSheet();
                          },
                          child: Icon(
                            Icons.attach_file,
                            size: 20,
                            color: white,
                          ),
                        ),
                        SizedBox(width: 6),
                        InkWell(
                          onTap: () {
                            if (_messageController.text.isNotEmpty) {
                              messageSendButton(
                                _messageController.text.toString(),
                                TypeMessage.text,
                              );
                            } else {
                              Utils.displaySuccessMotionToast(
                                context,
                                "error",
                                "please_write_a_message",
                                true,
                              );
                            }
                          },
                          child: Container(
                            height: 48,
                            width: 48,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
                            decoration: BoxDecoration(
                              color: white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.send,
                              size: 20,
                              color: black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Utils.showBannerAd(context),
              ],
            );
          },
        ),
      ),
    );
  }

  bool isLastMessageLeft(int index) {
    if ((index > 0 &&
            chatProvider.listMessage[index - 1].get("idFrom") ==
                Constant.firebaseId) ||
        index == 0) {
      return true;
    } else {
      return false;
    }
  }

  bool isLastMessageRight(int index) {
    if ((index > 0 &&
            chatProvider.listMessage[index - 1].get("idFrom") !=
                Constant.firebaseId) ||
        index == 0) {
      return true;
    } else {
      return false;
    }
  }

  Future getImage() async {
    ImagePicker picker = ImagePicker();
    XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);
      String tempId = DateTime.now().millisecondsSinceEpoch.toString();
      // 🔹 Start shimmer
      chatProvider.setVideoUploading(tempId, true);
      String? url = await uploadFile(imageFile, "images", "image");

      if (url != null) {
        messageSendButton(url, TypeMessage.image);
      } else {
        if (!mounted) return;
        Utils.displaySuccessMotionToast(
          context,
          "error",
          "upload_failed",
          true,
        );
        chatProvider.setVideoUploading(tempId, false);
      }
    }
  }

  /* Video picked */
  Future getVideo() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickVideo(
      source: ImageSource.gallery,
    );
    if (pickedFile == null) return;

    final File videoFile = File(pickedFile.path);
    final int fileSizeInBytes = await pickedFile.length();
    final double fileSizeInMB = fileSizeInBytes / (1024 * 1024);

    final tempDir = await getTemporaryDirectory();
    final String? thumbnail = await VideoThumbnail.thumbnailFile(
      video: pickedFile.path,
      thumbnailPath: tempDir.path,
      imageFormat: ImageFormat.JPEG,
      quality: 75,
    );
    if (!mounted) return;

    if (fileSizeInMB > 30) {
      Utils.displaySuccessMotionToast(
        context,
        "info",
        "video_size_must_be",
        true,
      );
      return;
    }

    // 🔹 Temporary ID
    final String tempId = DateTime.now().millisecondsSinceEpoch.toString();

    // 🔹 Start shimmer
    chatProvider.setVideoUploading(tempId, true);

    // 🔹 Upload video
    final String? url = await uploadFile(videoFile, "videos", "video");

    if (url != null) {
      // 🔹 Send message with tempId
      messageSendButton(url, TypeMessage.video, videoThum: thumbnail);
      chatProvider.setVideoUploading(tempId, false);
    } else {
      if (!mounted) return;

      Utils.displaySuccessMotionToast(context, "error", "upload_failed", true);
      chatProvider.setVideoUploading(tempId, false);
    }
  }

  Future<String?> uploadFile(File content, pathName, type) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      printLog("My user =====$user");
      if (user == null) throw Exception("user_not_logged_in");

      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      Reference ref = FirebaseStorage.instance
          .ref()
          .child(pathName)
          .child(fileName); // user folder
      UploadTask uploadTask;
      if (type == 'image') {
        uploadTask = ref.putFile(content);
      } else {
        uploadTask = ref.putFile(
          content,
          SettableMetadata(contentType: 'video/mp4'),
        );
      }

      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } on FirebaseException catch (e) {
      printLog("Firebase Storage Error: ${e.code} - ${e.message}");
      return null;
    }
  }

  /* Show Message Start */
  Widget _buildTypingIndicatorRow() {
    return StreamBuilder<bool>(
      stream: chatProvider.getTypingStream(
        groupChatId ?? "",
        widget.toChatId ?? "",
      ),
      initialData: false,
      builder: (_, snapshot) {
        final isTyping = snapshot.data ?? false;
        if (!isTyping) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: .center,
            mainAxisAlignment: .start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: MyNetworkImage(
                  imagePath: widget.profileImg ?? "",
                  height: 28,
                  width: 28,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Lottie.network(
                  'https://lottie.host/a4b29771-5644-4789-a768-8c15d1890f03/3yBoKyZk7C.json',
                  height: 20,
                  width: 40,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessageShow() {
    // Show loading shimmer on first load
    /*  if (chatProvider.isInitialLoad) {
      // 👇 Show shimmer or CircularProgressIndicator
      return shimmer();
    } else */
    if ((chatProvider.listMessage).isEmpty) {
      return Center(
        child: MyText(
          text: "no_message_here_yet",
          color: white,
          fontstyle: FontStyle.normal,
          multilanguage: true,
          textalign: TextAlign.center,
          fontsizeNormal: Dimens.textTitle,
          fontwaight: FontWeight.w500,
        ),
      );
    } else {
      // Reverse: newest at bottom -> List is expected in descending order (newest first)
      // +1 for the "load more" indicator at the top (last item in reversed list)
      final extraItem =
          chatProvider.isLoadingMore || chatProvider.hasMoreMessages ? 1 : 0;
      return ListView.builder(
        reverse: true,
        controller: _scrollController,
        padding: const EdgeInsets.all(8),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: chatProvider.listMessage.length + extraItem,
        itemBuilder: (context, index) {
          // In a reversed list the last item renders at the top
          if (index == chatProvider.listMessage.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: chatProvider.isLoadingMore
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: gray,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            );
          }
          return _buildItem(index, chatProvider.listMessage[index]);
        },
      );
    }
  }

  /* ── Date separator helpers ── */

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dateSeparatorLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final msgDay = DateTime(date.year, date.month, date.day);
    if (msgDay == today) return "Today";
    if (msgDay == yesterday) return "Yesterday";
    return "${date.day}/${date.month}/${date.year}";
  }

  Widget _buildDateSeparator(DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: Colors.white24, thickness: 0.5)),
          const SizedBox(width: 10),
          Text(
            _dateSeparatorLabel(date),
            style: TextStyle(
              color: Colors.white54,
              fontSize: Dimens.textSmall,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Divider(color: Colors.white24, thickness: 0.5)),
        ],
      ),
    );
  }

  /* Send message left and right side start */
  Widget _buildItem(int index, DocumentSnapshot? document) {
    if (document != null) {
      if (!document["read"] && document["idTo"] == Constant.firebaseId) {
        chatProvider.updateMessageRead(document, groupChatId ?? "");
      }
      ChatMessageModel messageModel = ChatMessageModel.fromDocument(document);

      // ── Date separator logic ──
      // listMessage is descending (0 = newest). In reverse: ListView index 0 is
      // at the bottom. We show a separator ABOVE the oldest message of each day,
      // which is the item at the highest index in that day's group.
      final messages = chatProvider.listMessage;
      bool showSeparator = false;
      DateTime? separatorDate;
      {
        final curTs =
            int.tryParse(document.get("timestamp")?.toString() ?? "0") ?? 0;
        final curDate = DateTime.fromMillisecondsSinceEpoch(curTs);

        if (index == messages.length - 1) {
          // Oldest message in list → always show date
          showSeparator = true;
          separatorDate = curDate;
        } else {
          final nextTs =
              int.tryParse(
                messages[index + 1].get("timestamp")?.toString() ?? "0",
              ) ??
              0;
          final nextDate = DateTime.fromMillisecondsSinceEpoch(nextTs);
          if (!_isSameDay(curDate, nextDate)) {
            showSeparator = true;
            separatorDate = curDate;
          }
        }
      }

      // return messageScreen(messageModel);
      if (messageModel.idFrom == Constant.firebaseId) {
        final hasStoryReply = messageModel.storyReply != null;
        final storyThumb = hasStoryReply
            ? messageModel.storyReply!['thumb']
            : null;
        final storyOwnerId = hasStoryReply
            ? messageModel.storyReply!['ownerId']
            : null;
        final isCurrentUserStoryOwner = (storyOwnerId == Constant.firebaseId);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showSeparator) _buildDateSeparator(separatorDate!),
            GestureDetector(
              onLongPress: () {
                showDeleteDialog(messageModel);
              },
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: .end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 40.0),
                      child: messageModel.type == TypeMessage.text
                          ? ChatTextBubble(
                              messageModel: messageModel,
                              messageType: MessageType.send,
                              backgroundColor: colorPrimary,
                              textColor: white,
                              tickColor: white,
                              hasStoryReply: hasStoryReply,
                              storyThumb: storyThumb,
                              isCurrentUserStoryOwner: isCurrentUserStoryOwner,
                            )
                          : messageModel.type == TypeMessage.image
                          ? _buildImageShow(
                              messageModel: messageModel,
                              crossAxisAlignment: .end,
                            )
                          : messageModel.type == TypeMessage.video
                          ? _buildVideoShow(messageModel: messageModel)
                          : Container(
                              margin: EdgeInsets.only(
                                bottom: isLastMessageRight(index) ? 20 : 10,
                                right: 10,
                              ),
                              child: Image.asset(
                                'images/${messageModel.content}.gif',
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      } else {
        final hasStoryReply = messageModel.storyReply != null;
        final storyThumb = hasStoryReply
            ? messageModel.storyReply!['thumb']
            : null;
        final storyOwnerId = hasStoryReply
            ? messageModel.storyReply!['ownerId']
            : null;
        final isCurrentUserStoryOwner = (storyOwnerId == Constant.firebaseId);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showSeparator) _buildDateSeparator(separatorDate!),
            Padding(
              padding: const EdgeInsets.only(bottom: 10, right: 40),
              child: Row(
                children: [
                  isLastMessageLeft(index)
                      ? Material(
                          borderRadius: BorderRadius.circular(18),
                          clipBehavior: Clip.hardEdge,
                          child: MyNetworkImage(
                            imagePath: widget.profileImg ?? "",
                            width: 35,
                            height: 35,
                            fit: BoxFit.fill,
                          ),
                        )
                      : Container(width: 35),
                  const SizedBox(width: 8),
                  Flexible(
                    fit: FlexFit.loose,
                    child: messageModel.type == TypeMessage.text
                        ? ChatTextBubble(
                            messageModel: messageModel,
                            messageType: MessageType.receive,
                            backgroundColor: white,
                            textColor: colorPrimaryDark,
                            tickColor: colorPrimaryDark,
                            hasStoryReply: hasStoryReply,
                            storyThumb: storyThumb,
                            isCurrentUserStoryOwner: isCurrentUserStoryOwner,
                          )
                        : messageModel.type == TypeMessage.image
                        ? _buildImageShow(
                            messageModel: messageModel,
                            crossAxisAlignment: .start,
                          )
                        : messageModel.type == TypeMessage.video
                        ? _buildVideoShow(messageModel: messageModel)
                        : Container(
                            margin: EdgeInsets.only(
                              bottom: isLastMessageRight(index) ? 20 : 10,
                              right: 10,
                            ),
                            child: Image.asset(
                              'images/${messageModel.content}.gif',
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        );
      }
    } else {
      return const SizedBox.shrink();
    }
  }

  /* Typing indicator Animation  */
  Widget typingIndicator() {
    return StreamBuilder<bool>(
      stream: chatProvider.getTypingStream(
        groupChatId ?? "",
        widget.toChatId ?? "",
      ),
      initialData: false,
      builder: (_, snapshot) {
        final isTyping = snapshot.data ?? false;
        if (isTyping) {
          return Lottie.network(
            'https://lottie.host/a4b29771-5644-4789-a768-8c15d1890f03/3yBoKyZk7C.json',
            height: 30,
            width: 30,
            animate: true,
            repeat: true,
            fit: BoxFit.contain,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  /* Attchment add bottom sheet open */

  void showAttchmentSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: colorPrimaryDark,
      showDragHandle: true,
      sheetAnimationStyle: AnimationStyle(curve: Curves.bounceInOut),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.2,
          width: MediaQuery.sizeOf(context).width,
          child: Row(
            mainAxisAlignment: .spaceAround,
            spacing: 20,
            children: [
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                highlightColor: transparent,
                onTap: () {
                  getImage();
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
                child: Column(
                  children: [
                    FaIcon(FontAwesomeIcons.camera, size: 20, color: white),
                    const SizedBox(height: 12),
                    MyText(
                      color: white,
                      multilanguage: true,
                      text: "camera",
                      textalign: TextAlign.left,
                      fontsizeNormal: Dimens.textBig,
                      maxline: 1,
                      fontwaight: FontWeight.w600,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                  ],
                ),
              ),
              InkWell(
                splashColor: transparent,
                focusColor: transparent,
                hoverColor: transparent,
                highlightColor: transparent,
                onTap: () {
                  getVideo();
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
                child: Column(
                  children: [
                    FaIcon(FontAwesomeIcons.video, size: 20, color: white),
                    const SizedBox(height: 12),
                    MyText(
                      color: white,
                      multilanguage: true,
                      text: "video",
                      textalign: TextAlign.left,
                      fontsizeNormal: Dimens.textBig,
                      maxline: 1,
                      fontwaight: FontWeight.w600,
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
    );
  }

  /* Delete message dialog */
  void showDeleteDialog(ChatMessageModel messageModel) {
    showDialog(
      context: context,
      builder: (_) => Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          return AlertDialog(
            backgroundColor: colorPrimaryDark,
            title: MyText(
              color: white,
              text: "delete_message",
              multilanguage: true,
              maxline: 1,
              fontsizeNormal: Dimens.textBig,
              fontwaight: FontWeight.w600,
            ),
            content: MyText(
              color: white,
              text: "are_you_sure_delete_message",
              multilanguage: true,
              maxline: 2,
              fontsizeNormal: Dimens.textMedium,
              fontwaight: FontWeight.w600,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
                child: MyText(
                  color: white,
                  text: "cancel",
                  multilanguage: true,
                  maxline: 1,
                  fontsizeNormal: Dimens.textTitle,
                  fontwaight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                  chatProvider.deleteMessageWithFile(messageModel, groupChatId);
                  chatProvider.updateLastMessageStatus(groupChatId ?? "");
                },
                child: MyText(
                  color: white,
                  text: "delete",
                  multilanguage: true,
                  maxline: 1,
                  fontsizeNormal: Dimens.textTitle,
                  fontwaight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /* Clear message dialog */
  void showClearDialog() {
    showDialog(
      context: context,
      builder: (_) => Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          return AlertDialog(
            backgroundColor: colorPrimaryDark,
            title: MyText(
              color: white,
              text: "clear_chat",
              multilanguage: true,
              maxline: 1,
              fontsizeNormal: Dimens.textBig,
              fontwaight: FontWeight.w600,
            ),
            content: MyText(
              color: white,
              text: "are_you_sure_clear_chat",
              multilanguage: true,
              maxline: 2,
              fontsizeNormal: Dimens.textMedium,
              fontwaight: FontWeight.w600,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
                child: MyText(
                  color: white,
                  text: "cancel",
                  multilanguage: true,
                  maxline: 1,
                  fontsizeNormal: Dimens.textTitle,
                  fontwaight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                  chatProvider.clearGroupChat(context, groupChatId ?? "");
                  chatProvider.updateLastMessageStatus(groupChatId ?? "");
                },
                child: MyText(
                  color: white,
                  text: "clearchat",
                  multilanguage: true,
                  maxline: 1,
                  fontsizeNormal: Dimens.textTitle,
                  fontwaight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /* Message Send Button */
  void messageSendButton(String content, int type, {String? videoThum}) {
    if (content.trim().isNotEmpty) {
      _messageController.clear();
      // Clear typing status immediately on send
      _typingTimer?.cancel();
      chatProvider.setTypingStatus(
        groupChatId ?? "",
        Constant.firebaseId ?? "",
        false,
      );
      /* Message sent code */
      chatProvider.sendMessage(
        content,
        type,
        groupChatId ?? "",
        Constant.firebaseId ?? "",
        widget.toChatId ?? "",
        videoThum: videoThum ?? "",
      );
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
        );
      }
    } else {
      Utils.displaySuccessMotionToast(context, "error", "nothingmessage", true);
    }
  }

  /* Image show */

  Widget _buildImageShow({
    required ChatMessageModel messageModel,
    required CrossAxisAlignment crossAxisAlignment,
  }) {
    return InkWell(
      splashColor: transparent,
      focusColor: transparent,
      highlightColor: transparent,
      hoverColor: transparent,
      onTap: () {
        Utils.navigatePage(
          context,
          FullScreenImage(type: "image", imageUrl: messageModel.content ?? ""),
          '2',
        );
      },
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        children: [
          MyNetworkImage(
            imagePath: messageModel.content ?? "",
            width: 200,
            radius: 20,
            height: 200,
            fit: BoxFit.fill,
          ),
          SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.done_all,
                size: 20,
                color: (messageModel.read) == false ? gray : white,
              ),
              const SizedBox(width: 4),
              MyText(
                color: (messageModel.read) == false ? gray : white,
                text: Utils.dateConvert(
                  messageModel.timestamp ?? "",
                  "hh:mm a",
                ),
                multilanguage: false,
                fontsizeNormal: Dimens.textSmall,
                fontwaight: FontWeight.w600,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /* Video show */
  Widget _buildVideoShow({required ChatMessageModel messageModel}) {
    final String thumb = messageModel.videoThum ?? "";
    final bool isNetwork =
        thumb.startsWith('http://') || thumb.startsWith('https://');

    return SizedBox(
      width: 200,
      child: Stack(
        children: [
          InkWell(
            splashColor: transparent,
            focusColor: transparent,
            highlightColor: transparent,
            hoverColor: transparent,
            onTap: () {
              Utils.navigatePage(
                context,
                FullScreenImage(
                  type: "video",
                  imageUrl: messageModel.content ?? "",
                ),
                '2',
              );
            },
            child: Column(
              crossAxisAlignment: .end,
              mainAxisAlignment: .start,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: isNetwork
                          ? MyNetworkImage(
                              imagePath: thumb,
                              width: 200,
                              height: 200,
                              fit: BoxFit.cover,
                            )
                          : File(messageModel.videoThum).existsSync()
                          ? Image.file(
                              File(messageModel.videoThum),
                              width: 200,
                              height: 200,
                              fit: BoxFit.fill,
                            )
                          : Container(width: 200, height: 200, color: gray),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        size: 56,
                        color: white,
                      ),
                    ),
                    (chatProvider.isVideoUploading(
                          messageModel.messageId ?? "",
                        ))
                        ? sendImageShimmer()
                        : const SizedBox.shrink(),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .end,
                  children: [
                    Icon(
                      Icons.done_all,
                      size: 20,
                      color: (messageModel.read) == false ? gray : white,
                    ),
                    const SizedBox(width: 4),
                    MyText(
                      color: (messageModel.read) == false ? gray : white,
                      text: Utils.dateConvert(
                        messageModel.timestamp ?? "",
                        "hh:mm a",
                      ),
                      fontsizeNormal: Dimens.textSmall,
                      multilanguage: false,
                      fontwaight: FontWeight.w600,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /* Shimmer  */
  Widget sendImageShimmer() {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(5)),
      child: const CustomWidget.roundcorner(height: 200, width: 200),
    );
  }

  Widget shimmer() {
    return ListView.builder(
      itemCount: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return Column(
          crossAxisAlignment: .start,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                top: 10,
                left: 5,
                right: 80,
                bottom: 3,
              ),
              child: Row(
                children: [
                  CustomWidget.circular(height: 30, width: 30),
                  ClipPath(
                    clipper: LowerNipMessageClipper(MessageType.receive),
                    child: Container(
                      padding: const EdgeInsets.only(
                        left: 20.0,
                        top: 12,
                        right: 25,
                        bottom: 20,
                      ),
                      decoration: const BoxDecoration(color: white),
                      child: CustomWidget.roundcorner(height: 10, width: 80),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 5, left: 80, right: 5),
                child: ClipPath(
                  clipper: LowerNipMessageClipper(MessageType.send),
                  child: Container(
                    padding: const EdgeInsets.only(
                      left: 20.0,
                      top: 12,
                      right: 25,
                      bottom: 20,
                    ),
                    decoration: const BoxDecoration(color: white),
                    child: CustomWidget.roundcorner(height: 10, width: 80),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class ChatTextBubble extends StatefulWidget {
  final ChatMessageModel messageModel;
  final MessageType messageType;
  final Color backgroundColor;
  final Color textColor;
  final Color tickColor;
  final bool hasStoryReply;
  final String? storyThumb;
  final bool isCurrentUserStoryOwner;

  const ChatTextBubble({
    super.key,
    required this.messageModel,
    required this.messageType,
    required this.backgroundColor,
    required this.textColor,
    required this.tickColor,
    this.hasStoryReply = false,
    this.storyThumb,
    this.isCurrentUserStoryOwner = false,
  });

  @override
  State<ChatTextBubble> createState() => _ChatTextBubbleState();
}

class _ChatTextBubbleState extends State<ChatTextBubble> {
  bool isExpanded = false;
  static const int maxLines = 4;

  @override
  Widget build(BuildContext context) {
    final text = widget.messageModel.content ?? "";
    final maxWidth = MediaQuery.of(context).size.width * 0.75;

    /// ✅ SAFE overflow calculation (NO LayoutBuilder)
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: Dimens.textMedium, height: 1.3),
      ),
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);

    final bool isOverflowing = textPainter.didExceedMaxLines;

    return IntrinsicWidth(
      child: ClipPath(
        clipper: LowerNipMessageClipper(widget.messageType),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          constraints: BoxConstraints(maxWidth: maxWidth),
          decoration: BoxDecoration(color: widget.backgroundColor),
          child: Column(
            crossAxisAlignment: .end,
            mainAxisAlignment: .start,
            children: [
              if (widget.hasStoryReply) ...[
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: MyNetworkImage(
                        imagePath: widget.storyThumb ?? '',
                        height: 40,
                        width: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.isCurrentUserStoryOwner
                            ? 'Reply to your story'
                            : 'Replied to a story',
                        style: TextStyle(color: widget.textColor, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],

              /// MESSAGE TEXT (UI UNCHANGED)
              GestureDetector(
                onTap: isOverflowing
                    ? () => setState(() => isExpanded = !isExpanded)
                    : null,
                child: RichText(
                  maxLines: isExpanded ? null : maxLines,
                  overflow: TextOverflow.clip,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: text,
                        style: TextStyle(
                          fontSize: Dimens.textBig,
                          color: widget.textColor,
                          height: 1.3,
                        ),
                      ),
                      if (isOverflowing && !isExpanded)
                        TextSpan(
                          text: '… Read more',
                          style: TextStyle(
                            color: widget.textColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      if (isExpanded)
                        TextSpan(
                          text: '  Read less',
                          style: TextStyle(
                            color: widget.textColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              /// TIME + TICKS (UNCHANGED)
              Row(
                crossAxisAlignment: .end,
                mainAxisAlignment: .end,
                children: [
                  Icon(Icons.done_all, size: 16, color: widget.tickColor),
                  const SizedBox(width: 4),
                  MyText(
                    color: widget.tickColor,
                    text: Utils.dateConvert(
                      widget.messageModel.timestamp ?? "",
                      "hh:mm a",
                    ),
                    fontsizeNormal: Dimens.textExtraSmall,
                    multilanguage: false,
                    fontwaight: FontWeight.w600,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
