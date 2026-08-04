import '/model/getnotificationmodel.dart' as payment;
import '/provider/notificationprovider.dart';
import '/utils/constant.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/widget/mynetworkimg.dart';
import '/widget/nodata.dart';
import '../services/notification_router.dart';
import 'package:expandable_text/expandable_text.dart';
import 'package:flutter/material.dart';
import '/utils/color.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';
import 'package:provider/provider.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => NotificationPageState();
}

class NotificationPageState extends State<NotificationPage> {
  late NotificationProvider notificationProvider;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    notificationProvider = Provider.of<NotificationProvider>(
      context,
      listen: false,
    );
    _scrollController.addListener(_scrollListener);
    _fetchData(0);
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange &&
        (notificationProvider.currentPage ?? 0) <
            (notificationProvider.totalPage ?? 0)) {
      notificationProvider.setLoadMore(true);
      _fetchData(notificationProvider.currentPage ?? 0);
    }
  }

  Future<void> _fetchData(int? nextPage) async {
    await notificationProvider.getNotification((nextPage ?? 0) + 1);
  }

  @override
  void dispose() {
    notificationProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(context, "notification", true),
      body: Column(
        children: [
          Expanded(child: buildNotification()),
          Utils.showBannerAd(context),
        ],
      ),
    );
  }

  Widget buildNotification() {
    return Consumer<NotificationProvider>(
      builder: (context, notificationprovider, child) {
        if (notificationprovider.loading && !notificationprovider.loadmore) {
          return notificationShimmer();
        } else {
          if (notificationProvider.notificationList != null &&
              (notificationProvider.notificationList?.length ?? 0) > 0) {
            return SingleChildScrollView(
              scrollDirection: Axis.vertical,
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(15, 15, 15, 190),
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisAlignment: .center,
                crossAxisAlignment: .start,
                children: [
                  notificationList(),
                  if (notificationProvider.loadmore)
                    SizedBox(height: 50, child: Utils.pageLoader(context))
                  else
                    const SizedBox.shrink(),
                ],
              ),
            );
          } else {
            return const NoData(title: "", subTitle: "");
          }
        }
      },
    );
  }

  Widget notificationList() {
    final transactions = notificationProvider.notificationList ?? [];
    final groupedTransactions = _groupSearchTransactionsByTimeRange(
      transactions,
    );
    return ListView.separated(
      separatorBuilder: (context, index) {
        return index == ((groupedTransactions.keys.length) - 1)
            ? const SizedBox.shrink()
            : SizedBox(width: MediaQuery.sizeOf(context).width, height: 10);
      },
      physics: const NeverScrollableScrollPhysics(),
      scrollDirection: Axis.vertical,
      shrinkWrap: true,
      itemCount: groupedTransactions.keys.length,
      itemBuilder: (BuildContext ctx, index) {
        final monthYear = groupedTransactions.keys.toList()[index];
        final transactionsInMonth = groupedTransactions[monthYear] ?? [];

        return Column(
          crossAxisAlignment: .start,
          children: [
            // Month Header
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: MyText(
                text: monthYear,
                multilanguage: false,
                fontsizeNormal: Dimens.textBig,

                fontwaight: FontWeight.w600,
                color: white,
              ),
            ),
            // Loop through notifications in this month
            ...transactionsInMonth.map((notification) {
              int notifIndex = transactions.indexOf(notification);
              return Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
                child: InkWell(
                  onTap: () async {
                    await notificationProvider.markAsRead(notifIndex, notification.id?.toString() ?? "");
                    await NotificationRouter.open(notification.toJson());
                  },
                  child: Row(
                    crossAxisAlignment: .center,
                    mainAxisAlignment: .center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(width: 1, color: colorPrimary),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: InkWell(
                            onTap: () => NotificationRouter.openProfile(notification.fromUserId?.toString() ?? notification.userId?.toString()),
                            child: MyNetworkImage(
                            width: 55,
                            height: 55,
                            imagePath: notification.userImage ?? "",
                            fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: .start,
                          crossAxisAlignment: .start,
                          children: [
                            Column(
                              mainAxisAlignment: .start,
                              crossAxisAlignment: .start,
                              children: [
                                MyText(
                                  color: white,
                                  text: notification.title ?? "",
                                  fontsizeNormal: Dimens.textDesc,
                                  multilanguage: false,
                                  maxline: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textalign: TextAlign.left,
                                  fontstyle: FontStyle.normal,
                                  fontwaight: FontWeight.w500,
                                ),
                                const SizedBox(height: 5),
                                Container(
                                  width: MediaQuery.of(context).size.width,
                                  constraints: const BoxConstraints(
                                    minHeight: 0,
                                  ),
                                  alignment: Alignment.centerLeft,
                                  child: ExpandableText(
                                    notification.message ?? "",
                                    expandText: "Read More",
                                    collapseText: "Read less",
                                    maxLines: 2,
                                    expandOnTextTap: true,
                                    collapseOnTextTap: true,
                                    linkStyle: TextStyle(
                                      fontSize: Dimens.textDesc,
                                      fontStyle: FontStyle.normal,
                                      color: colorPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    style: TextStyle(
                                      fontSize: Dimens.textSmall,
                                      fontStyle: FontStyle.normal,
                                      color: gray,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                                if (_isCollaborationInvitation(notification)) ...[
                                  const SizedBox(height: 10),
                                  _buildCollaborationActions(
                                    notification,
                                    notifIndex,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      Constant.userID == null
                          ? const SizedBox.shrink()
                          : InkWell(
                              onTap: () async {
                                await notificationProvider.getReadNotification(
                                  notifIndex,
                                  notification.id?.toString() ?? "",
                                );
                              },
                              child: const Icon(
                                Icons.delete,
                                size: 20,
                                color: white,
                              ),
                            ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  bool _isCollaborationInvitation(payment.Result notification) {
    final type = (notification.type ?? '').toLowerCase();
    return notification.invitationId != null &&
        (type.contains('collaborat') || type.contains('invite'));
  }

  Widget _buildCollaborationActions(
    payment.Result notification,
    int index,
  ) {
    final status = (notification.collaborationStatus ?? 'pending').toLowerCase();
    if (status != 'pending') {
      return Row(
        children: [
          Icon(
            status == 'accepted' ? Icons.check_circle : Icons.cancel,
            size: 18,
            color: status == 'accepted' ? Colors.green : Colors.redAccent,
          ),
          const SizedBox(width: 6),
          MyText(
            text: status == 'accepted' ? 'Collaboration accepted' : 'Invitation declined',
            multilanguage: false,
            color: status == 'accepted' ? Colors.green : Colors.redAccent,
            fontsizeNormal: Dimens.textSmall,
            fontwaight: FontWeight.w600,
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: notificationProvider.readnotificationloading
                ? null
                : () => _respondToCollaboration(notification, index, false),
            child: const Text('Decline'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed: notificationProvider.readnotificationloading
                ? null
                : () => _respondToCollaboration(notification, index, true),
            child: const Text('Accept'),
          ),
        ),
      ],
    );
  }

  Future<void> _respondToCollaboration(
    payment.Result notification,
    int index,
    bool accept,
  ) async {
    final ok = await notificationProvider.respondToCollaboration(
      index: index,
      invitationId: notification.invitationId.toString(),
      accept: accept,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? (accept ? 'Collaboration accepted' : 'Invitation declined')
              : 'Could not update the invitation. Please try again.',
        ),
      ),
    );
  }

  // Helper method to group transactions by month and year
  Map<String, List<payment.Result>> _groupSearchTransactionsByTimeRange(
    List<payment.Result> transactions,
  ) {
    final Map<String, List<payment.Result>> grouped = {
      'New': [],
      'Today': [],
      'This Week': [],
      'This Month': [],
      'This Year': [],
      'Earlier': [],
    };

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfWeek = today.subtract(Duration(days: now.weekday - 1));
    final startOfMonth = DateTime(now.year, now.month);
    final startOfYear = DateTime(now.year);

    for (var item in transactions) {
      final createdAt = DateTime.tryParse(item.createdAt ?? "") ?? now;

      if (createdAt.isAfter(now.subtract(Duration(hours: 1)))) {
        grouped['New']!.add(item);
      } else if (createdAt.isAfter(today)) {
        grouped['Today']!.add(item);
      } else if (createdAt.isAfter(startOfWeek)) {
        grouped['This Week']!.add(item);
      } else if (createdAt.isAfter(startOfMonth)) {
        grouped['This Month']!.add(item);
      } else if (createdAt.isAfter(startOfYear)) {
        grouped['This Year']!.add(item);
      } else {
        grouped['Earlier']!.add(item);
      }
    }

    // Remove empty groups
    grouped.removeWhere((key, value) => value.isEmpty);

    return grouped;
  }

  Widget notificationShimmer() {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      scrollDirection: Axis.vertical,
      shrinkWrap: true,
      itemCount: 10,
      itemBuilder: (BuildContext ctx, index) {
        return Container(
          width: MediaQuery.of(context).size.width,
          margin: const EdgeInsets.fromLTRB(0, 0, 0, 10),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(5)),
          child: const Row(
            crossAxisAlignment: .center,
            mainAxisAlignment: .center,
            children: [
              CustomWidget.circular(width: 55, height: 55),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: .start,
                  crossAxisAlignment: .start,
                  children: [
                    CustomWidget.roundrectborder(width: 250, height: 8),
                    SizedBox(height: 5),
                    CustomWidget.roundrectborder(width: 250, height: 8),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
