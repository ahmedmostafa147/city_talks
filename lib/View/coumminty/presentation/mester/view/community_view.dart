import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../users/view/all_user_available_view.dart';
import '../../chat/view/chats_view.dart';
import '../../group/view/group_view.dart';
import '../../../../../core/utils/constants/images.dart';

class CommunityView extends StatefulWidget {
  const CommunityView({super.key});

  @override
  State<CommunityView> createState() => _CommunityViewState();
}

class _CommunityViewState extends State<CommunityView> {
  int _selectedIndex = 0; // الفهرس الحالي للشاشة المحددة
  final PageController _pageController =
      PageController(initialPage: 0); // PageController لإدارة PageView

  // قائمة الشاشات
  final List<Widget> _screens = [
    const ChatView(),
    const GroupView(),
    const AllUserAvailableView(),
  ];

  // قائمة عناصر BottomNavigationBar
  final List<BottomNavigationBarItem> _navBarItems = [
    BottomNavigationBarItem(
      icon: ImageIcon(
        AssetImage(Assets.imagesMessages),
      ),
      label: "Chats",
    ),
    BottomNavigationBarItem(
      icon: ImageIcon(
        AssetImage(Assets.imagesPeople),
      ),
      label: "Groups",
    ),
    BottomNavigationBarItem(
      icon: ImageIcon(
        AssetImage(Assets.imagesCircleUser),
      ),
      label: "People",
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose(); // التخلص من PageController
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index; // تحديث الفهرس عند التمرير
          });
        },
        children: _screens, // عرض الشاشات
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex, // الفهرس الحالي
        onTap: (index) {
          setState(() {
            _selectedIndex = index; // تحديث الفهرس عند النقر
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            ); // التمرير إلى الصفحة المقابلة
          });
        },
        items: _navBarItems,
        selectedItemColor: Colors.teal, // لون العنصر المحدد
        unselectedItemColor: Colors.grey, // لون العناصر غير المحددة
        showUnselectedLabels: true, // إظهار تسميات العناصر غير المحددة
      ),
    );
  }
}
