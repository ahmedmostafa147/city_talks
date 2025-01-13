import 'package:city_talks/View/coumminty/data/model/group_message_model.dart';
import 'package:city_talks/core/services/database_service/group_message_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';

class GroupMessageFirestore extends GroupMessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

 
}
