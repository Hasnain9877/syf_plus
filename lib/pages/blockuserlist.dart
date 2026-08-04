import '/provider/blockuserlistprovider.dart';
import '/utils/color.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

class BlockUserList extends StatefulWidget {
  const BlockUserList({super.key});

  @override
  State<BlockUserList> createState() => _BlockUserListState();
}

class _BlockUserListState extends State<BlockUserList> {
  final ScrollController _scrollController = ScrollController();
  BlockUserListProvider blockUserListProvider = BlockUserListProvider();
  @override
  void initState() {
    super.initState();
    blockUserListProvider = Provider.of<BlockUserListProvider>(
      context,
      listen: false,
    );
    _scrollController.addListener(_scrollListener);
    _fetchFeed(0);
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (blockUserListProvider.currentPage ?? 0) <
            (blockUserListProvider.totalPage ?? 0)) {
      blockUserListProvider.setLoadMore(true);
      _fetchFeed(blockUserListProvider.currentPage ?? 0);
    }
  }

  Future<void> _fetchFeed(int? nextPage) async {
    await blockUserListProvider.getFeed((nextPage ?? 0) + 1);
  }

  @override
  void dispose() {
    blockUserListProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(context, "blockuser", true),
      body: Consumer<BlockUserListProvider>(
        builder: (context, blockUserListProvider, child) {
          return Column(
            children: [
              Expanded(child: _buildData()),
              Utils.showBannerAd(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildData() {
    if (blockUserListProvider.loading && !blockUserListProvider.loadMore) {
      return _buildShimmer();
    } else {
      if (blockUserListProvider.blockList != null &&
          (blockUserListProvider.blockList?.length ?? 0) > 0) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          controller: _scrollController,
          child: Column(
            children: [
              ListView.separated(
                itemBuilder: (context, index) {
                  final blockUserList = blockUserListProvider.blockList?[index];
                  return ListTile(
                    onTap: () async {
                      if (Utils.checkLoginUser(context)) {
                        await blockUserListProvider.getAddUnBlockUser(
                          index,
                          blockUserList?.id.toString() ?? "",
                        );
                      }
                    },
                    contentPadding: EdgeInsets.zero,
                    minVerticalPadding: 0,
                    leading: ClipRRect(
                      borderRadius: BorderRadiusGeometry.circular(200),
                      child: MyNetworkImage(
                        imagePath: blockUserList?.image ?? "",
                        fit: BoxFit.cover,
                        height: 50,
                        width: 50,
                      ),
                    ),
                    title: MyText(
                      color: Colors.white,
                      text: blockUserList?.fullName == ""
                          ? blockUserList?.userName ?? ""
                          : blockUserList?.fullName ?? "",
                      multilanguage: false,
                      maxline: 1,
                      fontsizeNormal: Dimens.textTitle,
                      fontwaight: FontWeight.w600,
                    ),
                    subtitle: MyText(
                      color: Colors.white,
                      text: blockUserList?.email ?? "",
                      multilanguage: false,
                      maxline: 1,
                      fontsizeNormal: Dimens.textMedium,
                      fontwaight: FontWeight.w400,
                    ),
                    trailing: FaIcon(
                      FontAwesomeIcons.userLock,
                      size: 20,
                      color: white,
                    ),
                  );
                },
                separatorBuilder: (context, index) {
                  return SizedBox(height: 10);
                },
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: blockUserListProvider.blockList?.length ?? 0,
              ),

              if (blockUserListProvider.loadMore)
                Utils.pageLoader(context)
              else
                const SizedBox.shrink(),
              const SizedBox(height: 30),
            ],
          ),
        );
      } else {
        return const NoData();
      }
    }
  }

  Widget _buildShimmer() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      itemBuilder: (context, index) {
        return ListTile(
          contentPadding: EdgeInsets.zero,
          minVerticalPadding: 0,
          leading: CustomWidget.circular(height: 50, width: 50),
          title: CustomWidget.roundcorner(height: 10, width: 200),
          subtitle: CustomWidget.roundcorner(height: 10, width: 200),
          trailing: CustomWidget.roundcorner(height: 10, width: 60),
        );
      },
      separatorBuilder: (context, index) {
        return SizedBox(height: 10);
      },
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 20,
    );
  }
}
