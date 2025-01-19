import 'package:city_talks/widget/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart'; // تأكد من استيراد المكتبة

class ProgressHUDWrapper extends StatelessWidget {
  final bool inAsyncCall;
  final Widget child;
  double opacity;

  ProgressHUDWrapper({
    super.key,
    required this.inAsyncCall,
    required this.child,
    this.opacity = 0,
  });

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      opacity: opacity,
      progressIndicator: LoadingWidget(),
      inAsyncCall: inAsyncCall,
      child: child,
    );
  }
}
