import '/model/chatmodel/chatrequestmodel.dart';
import '/model/chatmodel/chatusermodel.dart';
import '/model/chatmodel/conversionmodel.dart';
import '/model/chatmodel/lastmessagemodel.dart';
import '/pages/message.dart';
import '/provider/chatprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/firebaseconstant.dart';
import '/utils/sharedpre.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatState();
}

class _ChatState extends State<ChatPage> {
  late ChatProvider chatProvider;
  SharedPre sharePref = SharedPre();

  final SearchController _searchController = SearchController();
  String _searchQuery = "";
  late Stream<List<ConversionModel>> _convStream;

  @override
  void initState() {
    super.initState();
    chatProvider = Provider.of<ChatProvider>(context, listen: false);
    _convStream = chatProvider.getConversationStream(Constant.firebaseId ?? "");
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    chatProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Only allow the page to pop when on the Message tab (index 1).
      // When on Request tab (index 2), intercept back and switch to Message tab instead.
      canPop: context.select<ChatProvider, bool>((p) => p.indexValue == 1),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) chatProvider.setIndex(1);
      },
      child: Scaffold(
        backgroundColor: appbgcolor,
        appBar: AppBar(
          toolbarHeight: 60,
          automaticallyImplyLeading: false,
          backgroundColor: transparent,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: transparent,
            systemNavigationBarColor: transparent,
          ),
          surfaceTintColor: transparent,
          centerTitle: true,
          leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(Icons.arrow_back, color: Colors.white),
          ),
          title: Row(
            crossAxisAlignment: .center,
            mainAxisAlignment: .center,
            spacing: 4,
            children: [
              Flexible(
                fit: FlexFit.loose,
                child: MyText(
                  color: white,
                  multilanguage: false,
                  text: Constant.channelName ?? "",
                  textalign: TextAlign.center,
                  fontsizeNormal: Dimens.textBig,
                  maxline: 1,
                  fontwaight: FontWeight.bold,
                  overflow: TextOverflow.ellipsis,
                  fontstyle: FontStyle.normal,
                ),
              ),
              if (Constant.isVerified == "1")
                const Icon(Icons.verified, size: 20, color: blue),
            ],
          ),
        ),
        body: Consumer<ChatProvider>(
          builder: (context, chatProvider, chile) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: 20,
                  mainAxisAlignment: .start,
                  children: [
                    searchFiled(),
                    Row(
                      crossAxisAlignment: .center,
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        InkWell(
                          splashColor: transparent,
                          focusColor: transparent,
                          highlightColor: transparent,
                          hoverColor: transparent,
                          onTap: () {
                            chatProvider.setIndex(1);
                          },
                          child: MyText(
                            color: white,
                            multilanguage: true,
                            text: "message",
                            textalign: TextAlign.left,
                            fontsizeNormal: Dimens.textTitle,
                            maxline: 1,
                            fontwaight: FontWeight.bold,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                        InkWell(
                          splashColor: transparent,
                          focusColor: transparent,
                          highlightColor: transparent,
                          hoverColor: transparent,
                          onTap: () {
                            chatProvider.setIndex(2);
                          },
                          child: MyText(
                            color: chatProvider.indexValue == 2
                                ? colorPrimary
                                : colorAccent,
                            multilanguage: true,
                            text: "request",
                            textalign: TextAlign.end,
                            fontsizeNormal: Dimens.textTitle,
                            maxline: 1,
                            fontwaight: FontWeight.bold,
                            overflow: TextOverflow.ellipsis,
                            fontstyle: FontStyle.normal,
                          ),
                        ),
                      ],
                    ),

                    /* Chat Data */
                    Expanded(
                      child: chatProvider.indexValue == 1
                          ? messageDashboard()
                          : buildChat(),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /* Search Filed Data */
  Widget searchFiled() {
    return SearchBar(
      controller: _searchController,
      hintText: "Search for",
      leading: const Icon(Icons.search, size: 20, color: white),
      constraints: const BoxConstraints(maxHeight: 40, minHeight: 40),
      elevation: const WidgetStatePropertyAll(0),
      keyboardType: TextInputType.name,
      textInputAction: TextInputAction.search,
      backgroundColor: WidgetStatePropertyAll(blackFeed),
      shadowColor: const WidgetStatePropertyAll(transparent),
      overlayColor: const WidgetStatePropertyAll(transparent),
      padding: const WidgetStatePropertyAll(EdgeInsets.only(left: 10)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      textStyle: WidgetStatePropertyAll(
        GoogleFonts.inter(
          fontSize: Dimens.textMedium,
          fontStyle: FontStyle.normal,
          color: white,
          letterSpacing: 1,
          fontWeight: FontWeight.w600,
        ),
      ),
      hintStyle: WidgetStatePropertyAll(
        Utils.googleFontStyle(
          4,
          Dimens.textMedium,
          FontStyle.normal,
          white,
          FontWeight.w400,
        ),
      ),
    );
  }

  /* Request  Data Started */

  Widget buildChat() {
    return StreamBuilder<List<ChatRequestModel>>(
      stream: chatProvider.getChatRequestStream(Constant.firebaseId ?? ""),
      builder: (parentCtx, snapshot) {
        // capture parentCtx here
        if (snapshot.connectionState == ConnectionState.waiting) {
          return messageShimmer();
        }

        if (!snapshot.hasData || (snapshot.data ?? []).isEmpty) {
          return NoData();
        }

        final requests = snapshot.data!;

        return ListView.separated(
          separatorBuilder: (_, _) => SizedBox(height: 10),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: requests.length,
          itemBuilder: (_, index) {
            final request = requests[index];
            final senderId = request.senderId ?? "";

            return Row(
              crossAxisAlignment: .start,
              mainAxisAlignment: .start,
              spacing: 16,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(200),
                  child: MyNetworkImage(
                    imagePath: request.userimage ?? "",
                    fit: BoxFit.cover,
                    height: 40,
                    width: 40,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      MyText(
                        text: (request.username ?? "").isEmpty
                            ? (request.name ?? "")
                            : request.username ?? "",
                        color: white,
                        multilanguage: false,
                        maxline: 1,
                        fontsizeNormal: Dimens.textTitle,
                        fontwaight: FontWeight.w600,
                      ),
                      MyText(
                        text: request.useremail ?? "",
                        color: white,
                        multilanguage: false,
                        maxline: 1,
                        fontsizeNormal: Dimens.textMedium,
                        fontwaight: FontWeight.w400,
                      ),
                    ],
                  ),
                ),

                // Accept / Reject icons
                Row(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .start,
                  spacing: 16,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () async {
                        // update status
                        await chatProvider
                            .updateChatRequestStatus(
                              fromUserId: Constant.firebaseId ?? "", // receiver
                              toUserId: senderId, // sender
                              status: FirestoreConstants.statusAccepted,
                            )
                            .then((_) {
                              // navigate using *parentCtx* (stable) rather than item context
                              final profileName =
                                  request.name == null && request.name == ""
                                  ? (request.username ?? "")
                                  : request.name ?? "";
                              if (!parentCtx.mounted) return;

                              Navigator.push(
                                parentCtx,
                                MaterialPageRoute(
                                  builder: (_) => Message(
                                    toUserName: profileName,
                                    toChatId: senderId,
                                    profileImg: request.userimage,
                                    bioData: "",
                                  ),
                                ),
                              );
                            });
                      },
                      child: const Icon(Icons.check, color: Colors.green),
                    ),
                    InkWell(
                      onTap: () async {
                        await chatProvider.updateChatRequestStatus(
                          fromUserId: Constant.firebaseId ?? "",
                          toUserId: senderId,
                          status: FirestoreConstants.statusRejected,
                        );
                        // optional: show toast or refresh; stream will update
                      },
                      child: const Icon(Icons.close, color: Colors.red),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  /* Message ui */

  Widget messageDashboard() {
    return StreamBuilder<List<ConversionModel>>(
      stream: _convStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return messageShimmer();
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return NoData();
        }

        // Apply in-memory search filter without re-hitting Firestore
        final convList = _searchQuery.isEmpty
            ? snapshot.data!
            : snapshot.data!.where((conv) {
                final user = conv.chatUserModel;
                final name =
                    ((user?.name ?? "").isEmpty
                        ? user?.userName
                        : user?.name) ??
                    "";
                final username = user?.userName ?? "";
                return name.toLowerCase().contains(_searchQuery) ||
                    username.toLowerCase().contains(_searchQuery);
              }).toList();

        if (convList.isEmpty) return NoData();

        return ListView.separated(
          separatorBuilder: (context, index) => SizedBox(height: 10),
          shrinkWrap: true,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: convList.length,
          itemBuilder: (context, index) {
            final model = convList[index];
            final user = model.chatUserModel;
            final lastMsg = model.lastMessage;

            return userCard(user!, lastMsg!);
          },
        );
      },
    );
  }

  Widget userCard(ChatUserModel user, LastMessage lastMsg) {
    final name = (user.name ?? "").isEmpty ? user.userName : user.name;
    final lastText = lastMsg.content;
    final date = lastMsg.timestamp;
    final groupChatId = '${user.userid}-${Constant.firebaseId}';
    printLog("My Time is $date");

    return InkWell(
      splashColor: transparent,
      focusColor: transparent,
      hoverColor: transparent,
      highlightColor: transparent,
      onTap: () {
        Utils.navigatePage(
          context,
          Message(
            toUserName: name,
            toChatId: user.userid,
            profileImg: user.photoUrl,
            bioData: user.biodata,
          ),
          "2",
        );
      },
      child: Row(
        crossAxisAlignment: .center,
        mainAxisAlignment: .start,
        children: [
          // Avatar with online green dot
          StreamBuilder<bool>(
            stream: chatProvider.getUserOnlineStream(user.userid ?? ""),
            initialData: false,
            builder: (_, snapshot) {
              final isOnline = snapshot.data ?? false;
              return Stack(
                children: [
                  MyNetworkImage(
                    imagePath: user.photoUrl ?? "",
                    height: 50,
                    width: 50,
                    radius: 200,
                    fit: BoxFit.cover,
                  ),
                  if (isOnline)
                    Positioned(
                      right: 1,
                      bottom: 1,
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          color: green,
                          shape: BoxShape.circle,
                          border: Border.all(color: appbgcolor, width: 2),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(width: 15),
          Expanded(
            child: StreamBuilder(
              stream: chatProvider.getTypingStream(
                groupChatId,
                user.userid ?? "",
              ),
              builder: (context, asyncSnapshot) {
                final isTyping = asyncSnapshot.data ?? false;
                return Column(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .center,
                  children: [
                    MyText(
                      multilanguage: false,
                      color: white,
                      text: name ?? "",
                      fontsizeNormal: Dimens.textTitle,
                      fontwaight: FontWeight.w700,
                    ),
                    if (lastMsg.type == 4) const SizedBox(height: 6),
                    isTyping
                        ? MyText(
                            color: green,
                            text: "typing...",
                            fontsizeNormal: Dimens.textSmall,
                            fontwaight: FontWeight.w400,
                            maxline: 1,
                            multilanguage: false,
                            overflow: TextOverflow.ellipsis,
                            textalign: TextAlign.start,
                            fontstyle: FontStyle.italic,
                          )
                        : lastMsg.type == 0
                        ? MyText(
                            multilanguage: false,
                            color: gray,
                            text: lastText,
                            fontsizeNormal: Dimens.textSmall,
                            maxline: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : lastMsg.type == 4
                        ? const SizedBox.shrink()
                        : Row(
                            spacing: 6,
                            children: [
                              Icon(
                                lastMsg.type == 1
                                    ? Icons.image_outlined
                                    : Icons.video_camera_back_outlined,
                                size: 20,
                                color: gray,
                              ),
                              Expanded(
                                child: MyText(
                                  multilanguage: true,
                                  color: gray,
                                  text: lastMsg.type == 1 ? "photo" : "video",
                                  fontsizeNormal: Dimens.textSmall,
                                  maxline: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                  ],
                );
              },
            ),
          ),
          MyText(
            multilanguage: false,
            color: gray,
            text: Utils.timeAgoCustom(date),
            fontsizeNormal: Dimens.textSmall,
            maxline: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget messageShimmer() {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: 20,
      physics: const AlwaysScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return Stack(
          alignment: Alignment.center,
          children: [
            CustomWidget.roundrectborder(
              height: 65,
              width: MediaQuery.of(context).size.width,
            ),
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Row(
                children: [
                  CustomWidget.circular(height: 50, width: 50),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      children: [
                        CustomWidget.roundcorner(height: 5, width: 200),
                        CustomWidget.roundcorner(height: 5, width: 200),
                      ],
                    ),
                  ),
                  Spacer(flex: 1),
                  CustomWidget.roundcorner(height: 20, width: 50),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
