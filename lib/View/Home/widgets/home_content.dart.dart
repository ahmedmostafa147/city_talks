import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'custom_option.dart.dart';
import 'may_like_section.dart.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomOptionsWidget(),
        SizedBox(height: 15.h),
        // const MayLikedListView(),
      ],
    );
  }
}
