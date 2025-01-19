import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';

class CustomAppBarChatView extends StatefulWidget
    implements PreferredSizeWidget {
  final String title;

  const CustomAppBarChatView({super.key, required this.title});

  @override
  State<CustomAppBarChatView> createState() => _CustomAppBarChatViewState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarChatViewState extends State<CustomAppBarChatView> {
  bool _isSearching = false; // حالة التبديل بين الوضع العادي ووضع البحث
  final TextEditingController _searchController =
      TextEditingController(); // تحكم في نص البحث

  void _startSearch() {
    setState(() {
      _isSearching = true; // تفعيل وضع البحث
    });
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false; // إيقاف وضع البحث
      _searchController.clear(); // مسح نص البحث
    });
    FocusScope.of(context).unfocus(); // إغلاق الكيبورد
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // الحصول على الثيم الحالي
    final isDarkMode =
        theme.brightness == Brightness.dark; // التحقق من الوضع الداكن

    return AppBar(
      backgroundColor: AppColors.primary,
      title: _isSearching
          ? TextField(
              controller: _searchController,
              autofocus: true, // التركيز التلقائي على حقل البحث
              decoration: InputDecoration(
                hintText: 'Search...',

                border: InputBorder.none, // إزالة الحدود
                filled: true,

                contentPadding:
                    EdgeInsets.symmetric(vertical: 10.h, horizontal: 15.w),
                prefixIcon: Icon(
                  Icons.search,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    Icons.close,
                  ),
                  onPressed: _stopSearch,
                ),
              ),

              onSubmitted: (query) {},
            )
          : Text(
              widget.title,
              style: AppTextStyles.h2().copyWith(
                  fontSize: 30.sp,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 2,
                  fontFamily: AppTextStyles.cairo),
            ),
      actions: [
        if (!_isSearching)
          IconButton(
            icon: Icon(
              Icons.search,
            ),
            onPressed: _startSearch, // بدء البحث
          ),
        if (!_isSearching)
          IconButton(
            icon: Icon(
              Icons.camera_alt_outlined,
            ),
            onPressed: () {},
          ),
        if (!_isSearching) // إظهار الأيقونات الأخرى فقط في الوضع العادي
          IconButton(
            icon: Icon(
              Icons.more_vert,
            ),
            onPressed: () {},
          ),
      ],
    );
  }

  @override
  void dispose() {
    _searchController.dispose(); // التخلص من التحكم في النص
    super.dispose();
  }
}
