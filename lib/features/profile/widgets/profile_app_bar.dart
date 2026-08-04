import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../utils/color.dart';
import '../../../utils/dimens.dart';
import '../../../widget/mytext.dart';

class ProfileAppBar extends StatelessWidget {
  const ProfileAppBar({
    super.key,
    required this.isOwnProfile,
    required this.canPop,
    required this.userName,
    required this.isVerified,
    required this.onBack,
    required this.onOpenSettings,
    required this.onOpenQrCode,
  });

  final bool isOwnProfile;
  final bool canPop;
  final String userName;
  final bool isVerified;
  final VoidCallback onBack;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenQrCode;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      automaticallyImplyLeading: false,
      backgroundColor: appbgcolor,
      surfaceTintColor: transparent,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: transparent,
        systemNavigationBarColor: transparent,
      ),
      leading: (isOwnProfile || !canPop)
          ? const SizedBox.shrink()
          : _ProfileAppBarAction(
              onTap: onBack,
              icon: Icons.arrow_back,
            ),
      centerTitle: isOwnProfile,
      titleSpacing: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 10,
        children: [
          Flexible(
            fit: FlexFit.loose,
            child: MyText(
              color: white,
              text: userName,
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textBig,
              multilanguage: false,
              maxline: 1,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ),
          if (isVerified)
            const Icon(Icons.verified, size: 20, color: blue),
        ],
      ),
      actions: [
        _ProfileAppBarAction(
          onTap: isOwnProfile ? onOpenSettings : onOpenQrCode,
          icon: isOwnProfile ? Icons.menu : Icons.qr_code,
        ),
        const SizedBox(width: 14),
      ],
      floating: true,
      snap: true,
      pinned: true,
    );
  }
}

class _ProfileAppBarAction extends StatelessWidget {
  const _ProfileAppBarAction({required this.onTap, required this.icon});

  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: transparent,
      focusColor: transparent,
      hoverColor: transparent,
      highlightColor: transparent,
      onTap: onTap,
      child: Icon(icon, size: 24, color: white),
    );
  }
}
