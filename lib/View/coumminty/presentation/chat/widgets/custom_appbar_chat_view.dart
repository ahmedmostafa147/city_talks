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
      title: _isSearching
          ? TextField(
              controller: _searchController,
              autofocus: true, // التركيز التلقائي على حقل البحث
              decoration: InputDecoration(
                hintText: 'Search...',
                hintStyle: TextStyle(
                  color: isDarkMode
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  fontSize: 18.sp,
                ),
                border: InputBorder.none, // إزالة الحدود
                filled: true,
                fillColor: isDarkMode
                    ? AppColors.darkSurfaceBackground
                    : AppColors.lightSurfaceBackground,
                contentPadding:
                    EdgeInsets.symmetric(vertical: 10.h, horizontal: 15.w),
                prefixIcon: Icon(
                  Icons.search,
                  color: isDarkMode
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    Icons.close,
                    color: isDarkMode
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                  onPressed: _stopSearch, // إيقاف البحث
                ),
              ),
              style: TextStyle(
                color: isDarkMode
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
                fontSize: 18.sp,
              ),
              onSubmitted: (query) {
                // عند إدخال نص البحث
                print("Search query: $query");
              },
            )
          : Text(
              widget.title,
              style: AppTextStyles.h1().copyWith(
                fontSize: 30.sp,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
                color: isDarkMode
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
      actions: [
        if (!_isSearching) // إظهار الأيقونات الأخرى فقط في الوضع العادي
          IconButton(
            icon: Icon(
              Icons.search,
              color: isDarkMode
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
            onPressed: _startSearch, // بدء البحث
          ),
        if (!_isSearching) // إظهار الأيقونات الأخرى فقط في الوضع العادي
          IconButton(
            icon: Icon(
              Icons.camera_alt_outlined,
              color: isDarkMode
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
            onPressed: () {},
          ),
        if (!_isSearching) // إظهار الأيقونات الأخرى فقط في الوضع العادي
          IconButton(
            icon: Icon(
              Icons.more_vert,
              color: isDarkMode
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
            onPressed: () {},
          ),
      ],
      backgroundColor: isDarkMode
          ? AppColors.darkBackground
          : AppColors.lightBackground, // لون خلفية AppBar
    );
  }

  @override
  void dispose() {
    _searchController.dispose(); // التخلص من التحكم في النص
    super.dispose();
  }
}
