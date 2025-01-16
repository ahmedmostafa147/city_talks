import '../../../../../core/utils/constants/images.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import '../../chat/widgets/all_user_available_view.dart';
import '../../chat/view/chats_view.dart';
import '../../group/view/create_group.dart';
import 'package:flutter/material.dart';

import '../../group/view/group_view.dart';

class CommunityView extends StatefulWidget {
  const CommunityView({
    super.key,
  });

  @override
  State<CommunityView> createState() => _CommunityViewState();
}

class _CommunityViewState extends State<CommunityView> {
  PersistentTabController? _controller;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = PersistentTabController(initialIndex: 0);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Widget> _buildScreens() =>
      [ChatsView(), GroupView(), AllUserAvailableView()];

  List<PersistentBottomNavBarItem> _navBarsItems() => [
        PersistentBottomNavBarItem(
          textStyle: TextStyle(
              fontSize: 12.sp, fontFamily: "Mano", fontWeight: FontWeight.w600),
          title: "Chat",
          icon: ImageIcon(
            AssetImage(
              Assets.imagesMessages,
            ),
          ),
          activeColorPrimary: Colors.teal,
          inactiveColorPrimary: Colors.grey,
        ),
        PersistentBottomNavBarItem(
          textStyle: TextStyle(
              fontSize: 12.sp, fontFamily: "Mano", fontWeight: FontWeight.w600),
          title: "Groups",
          icon: ImageIcon(
            AssetImage(Assets.imagesPeople),
          ),
          activeColorPrimary: Colors.teal,
          inactiveColorPrimary: Colors.grey,
        ),
        PersistentBottomNavBarItem(
          textStyle: TextStyle(
              fontSize: 12.sp, fontFamily: "Mano", fontWeight: FontWeight.w600),
          title: "People",
          icon: ImageIcon(
            AssetImage(Assets.imagesCircleUser),
          ),
          activeColorPrimary: Colors.teal,
          inactiveColorPrimary: Colors.grey,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          Navigator.pop(context);
          return true;
        },
        child: PersistentTabView(
          context,
          controller: _controller,
          screens: _buildScreens(),
          items: _navBarsItems(),
          navBarHeight: 60.h,
          bottomScreenMargin: 60.h,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          navBarStyle: NavBarStyle.style9,
        ));
  }
}
