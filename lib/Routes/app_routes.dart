import 'package:get/get.dart';
import '../pages/bottombar.dart';
import '../utils/constant.dart';
import 'routes.dart';

class AppRoutes {
  static final List<GetPage> routes = [
    GetPage(
      name: Routes.navigation,
      page: () => Bottombar(bottomIndex: 0, userId: Constant.userID, isAd: '0'),
    ),
  ];
}
