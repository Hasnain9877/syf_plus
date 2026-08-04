import '/model/cointransactionlistmodel.dart' as coin;
import '/model/transactionlistmodel.dart' as payment;
import '/provider/transactionlistprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/customwidget.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import '/widget/nodata.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';

class TranscationList extends StatefulWidget {
  final String? type;
  const TranscationList({super.key, required this.type});

  @override
  State<TranscationList> createState() => _TranscationListState();
}

class _TranscationListState extends State<TranscationList> {
  TransactionListProvider transactionListProvider = TransactionListProvider();
  ScrollController scrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    transactionListProvider = Provider.of<TransactionListProvider>(
      context,
      listen: false,
    );
    scrollController.addListener(_scrollListener);
    getApiData(0);
  }

  void _scrollListener() {
    if (!scrollController.hasClients) return;
    if (scrollController.offset >= scrollController.position.maxScrollExtent &&
        !scrollController.position.outOfRange &&
        (transactionListProvider.currentPage ?? 0) <
            (transactionListProvider.totalPage ?? 0)) {
      transactionListProvider.setLoadMore(true);
      getApiData(transactionListProvider.currentPage ?? 0);
    }
  }

  Future<void> getApiData(dynamic pageno) async {
    if (widget.type == "package_type") {
      await transactionListProvider.getTransaction((pageno ?? 0) + 1);
    } else {
      await transactionListProvider.getCoinTransaction((pageno ?? 0) + 1);
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    scrollController.removeListener(_scrollListener);
    transactionListProvider.clearProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: Utils.myAppBarWithBack(
        context,
        widget.type == "package_type"
            ? "my_transactions"
            : "cointransectionhistory",
        true,
      ),
      body: Column(
        children: [
          Expanded(child: _buildMain()),
          Utils.showBannerAd(context),
        ],
      ),
    );
  }

  Widget _buildMain() {
    return Consumer<TransactionListProvider>(
      builder: (context, transactionListProvider, child) {
        if (transactionListProvider.loading &&
            !transactionListProvider.loadMore) {
          return shimmer();
        } else {
          if (widget.type == "package_type") {
            if (transactionListProvider.histroyList != null &&
                (transactionListProvider.histroyList?.length ?? 0) > 0) {
              return SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                physics: const AlwaysScrollableScrollPhysics(),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _buildData(),
                    const SizedBox(height: 10),
                    if (transactionListProvider.loadMore)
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
          } else {
            if (transactionListProvider.coinHistroy != null &&
                (transactionListProvider.coinHistroy?.length ?? 0) > 0) {
              return SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                physics: const AlwaysScrollableScrollPhysics(),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _buildCoinData(),
                    const SizedBox(height: 10),
                    if (transactionListProvider.loadMore)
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
      },
    );
  }

  Widget _buildData() {
    final transactions = transactionListProvider.histroyList ?? [];
    final groupedTransactions = _groupTransactionsByMonth(transactions);

    return ResponsiveGridList(
      minItemWidth: 400,
      maxItemsPerRow: 2,
      minItemsPerRow: 1,
      verticalGridMargin: 0,
      horizontalGridMargin: 10,
      verticalGridSpacing: 0,
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
      ),
      children: List.generate(groupedTransactions.keys.length, (index) {
        final monthYear = groupedTransactions.keys.toList()[index];
        final transactionsInMonth = groupedTransactions[monthYear] ?? [];

        return Column(
          crossAxisAlignment: .start,
          children: [
            // Month Header
            MyText(
              text: monthYear, // Display month and year
              multilanguage: false,
              fontsizeNormal: Dimens.textBig,
              fontwaight: FontWeight.w600,
              color: white,
            ),
            // Transactions for the Month
            ...transactionsInMonth.map((trans) {
              return Column(
                crossAxisAlignment: .start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadiusGeometry.circular(50),
                      child: MyNetworkImage(
                        imagePath: trans.image ?? "",
                        fit: BoxFit.cover,
                        height: 40,
                        width: 40,
                      ),
                    ),
                    title: MyText(
                      text: trans.userName ?? "",
                      multilanguage: false,
                      maxline: 1,
                      overflow: TextOverflow.ellipsis,
                      fontsizeNormal: Dimens.textTitle,
                      color: white,
                      fontwaight: FontWeight.w500,
                    ),
                    subtitle: MyText(
                      text: "Trans_Id : ${trans.transactionId}",
                      multilanguage: false,
                      maxline: 1,
                      overflow: TextOverflow.ellipsis,
                      fontsizeNormal: Dimens.textSmall,
                      color: white,
                      fontwaight: FontWeight.w400,
                    ),
                    trailing: MyText(
                      text:
                          "${Constant.currencySymbol} ${trans.price.toString()}",
                      multilanguage: false,
                      maxline: 1,
                      overflow: TextOverflow.ellipsis,
                      fontsizeNormal: Dimens.textTitle,
                      color: white,
                      fontwaight: FontWeight.w400,
                    ),
                  ),
                  MyText(
                    text: "Expiry Date: ${trans.expiryDate.toString()}",
                    multilanguage: false,
                    maxline: 1,
                    overflow: TextOverflow.ellipsis,
                    fontsizeNormal: Dimens.textMedium,
                    color: white,
                    fontwaight: FontWeight.w500,
                  ),
                ],
              );
            }),
          ],
        );
      }),
    );
  }

  /* Coin List UI */
  Widget _buildCoinData() {
    final transactions = transactionListProvider.coinHistroy ?? [];
    final groupedTransactions = _groupCoinTransactionsByMonth(transactions);

    return ResponsiveGridList(
      minItemWidth: 400,
      maxItemsPerRow: 2,
      minItemsPerRow: 1,
      verticalGridMargin: 0,
      horizontalGridMargin: 10,
      verticalGridSpacing: 0,
      listViewBuilderOptions: ListViewBuilderOptions(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
      ),
      children: List.generate(groupedTransactions.keys.length, (index) {
        final monthYear = groupedTransactions.keys.toList()[index];
        final transactionsInMonth = groupedTransactions[monthYear] ?? [];

        return Column(
          crossAxisAlignment: .start,
          children: [
            // Month Header
            MyText(
              text: monthYear, // Display month and year
              multilanguage: false,
              fontsizeNormal: Dimens.textBig,
              fontwaight: FontWeight.w600,
              color: white,
            ),
            // Transactions for the Month
            ...transactionsInMonth.map((trans) {
              return Column(
                crossAxisAlignment: .start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadiusGeometry.circular(50),
                      child: MyNetworkImage(
                        imagePath: trans.image ?? "",
                        fit: BoxFit.cover,
                        height: 40,
                        width: 40,
                      ),
                    ),
                    title: MyText(
                      text: trans.userName ?? "",
                      multilanguage: false,
                      maxline: 1,
                      overflow: TextOverflow.ellipsis,
                      fontsizeNormal: Dimens.textTitle,
                      color: white,
                      fontwaight: FontWeight.w500,
                    ),
                    subtitle: MyText(
                      text: "Trans_Id : ${trans.transactionId}",
                      multilanguage: false,
                      maxline: 1,
                      overflow: TextOverflow.ellipsis,
                      fontsizeNormal: Dimens.textSmall,
                      color: white,
                      fontwaight: FontWeight.w400,
                    ),
                    trailing: MyText(
                      text:
                          "${Constant.currencySymbol} ${trans.price.toString()}",
                      multilanguage: false,
                      maxline: 1,
                      overflow: TextOverflow.ellipsis,
                      fontsizeNormal: Dimens.textTitle,
                      color: white,
                      fontwaight: FontWeight.w400,
                    ),
                  ),
                  MyText(
                    text: "Coin: ${trans.coin.toString()}",
                    multilanguage: false,
                    maxline: 1,
                    overflow: TextOverflow.ellipsis,
                    fontsizeNormal: Dimens.textMedium,
                    color: white,
                    fontwaight: FontWeight.w500,
                  ),
                ],
              );
            }),
          ],
        );
      }),
    );
  }

  // Helper method to group transactions by month and year
  Map<String, List<payment.Result>> _groupTransactionsByMonth(
    List<payment.Result> transactions,
  ) {
    final Map<String, List<payment.Result>> groupedTransactions = {};

    for (int i = 0; i < (transactions.length); i++) {
      final date = DateTime.parse(transactions[i].updatedAt ?? "");
      final monthYear = DateFormat('MMMM yyyy').format(date);

      if (groupedTransactions.containsKey(monthYear)) {
        groupedTransactions[monthYear]!.add(transactions[i]);
      } else {
        groupedTransactions[monthYear] = [transactions[i]];
      }
    }

    return groupedTransactions;
  }

  // Helper method to group transactions by month and year
  Map<String, List<coin.Result>> _groupCoinTransactionsByMonth(
    List<coin.Result> transactions,
  ) {
    final Map<String, List<coin.Result>> groupedTransactions = {};

    for (int i = 0; i < (transactions.length); i++) {
      final date = DateTime.parse(transactions[i].updatedAt ?? "");
      final monthYear = DateFormat('MMMM yyyy').format(date);

      if (groupedTransactions.containsKey(monthYear)) {
        groupedTransactions[monthYear]!.add(transactions[i]);
      } else {
        groupedTransactions[monthYear] = [transactions[i]];
      }
    }

    return groupedTransactions;
  }
  /* Shimmer Data */

  Widget shimmer() {
    return ResponsiveGridList(
      minItemWidth: 400,
      maxItemsPerRow: 2,
      minItemsPerRow: 1,
      verticalGridMargin: 0,
      horizontalGridMargin: 20,
      verticalGridSpacing: 0,
      listViewBuilderOptions: ListViewBuilderOptions(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
      ),
      children: List.generate(10, (index) {
        return Column(
          children: [
            Row(
              children: [
                CustomWidget.circular(height: 30, width: 30),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    mainAxisAlignment: .start,
                    children: [
                      CustomWidget.roundcorner(
                        height: 10,
                        width: MediaQuery.sizeOf(context).width * .6,
                      ),
                      CustomWidget.roundcorner(
                        height: 10,
                        width: MediaQuery.sizeOf(context).width * .3,
                      ),
                    ],
                  ),
                ),
                const CustomWidget.roundcorner(height: 10, width: 60),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.topLeft,
              child: CustomWidget.roundcorner(
                height: 10,
                width: MediaQuery.sizeOf(context).width * .3,
              ),
            ),
          ],
        );
      }),
    );
  }
}
