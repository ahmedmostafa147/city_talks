import 'package:flutter/material.dart';

class GroupImageWidget extends StatelessWidget {
  final VoidCallback onImageSelected;

  const GroupImageWidget({Key? key, required this.onImageSelected}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onImageSelected,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          Icons.camera_alt,
          size: 40,
          color: Colors.grey[600],
        ),
      ),
    );
  }
}