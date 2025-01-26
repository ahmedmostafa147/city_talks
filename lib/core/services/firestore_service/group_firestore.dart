import 'dart:developer';

import '../../../View/auth/data/model/auth_user_model.dart';
import '../database_service/group_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../View/coumminty/data/model/group_model.dart';
import '../../error/exceptions.dart';

class GroupFirestore extends GroupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<void> createGroup({
    required GroupModel group,
    required String path,
  }) async {
    try {
      await _firestore.collection(path).doc(group.id).set(group.toMap());
      log('Group created successfully with ID: ${group.id}');
    } catch (e) {
      throw CustomException(
          message: 'An error occurred. Please try again later $e');
    }
  }

  @override
  Future<List<GroupModel>> getGroups(
      {required String userId, required String path}) async {
    try {
      final snapshot = await _firestore
          .collection(path)
          .where('membersWithRoles.$userId', isNotEqualTo: null)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id; // إضافة id إلى البيانات
        return GroupModel.fromMap(data, doc.id); // استخدام fromMap مع id
      }).toList();
    } catch (e) {
      throw CustomException(
          message: 'An error occurred in firebase. Please try again later $e');
    }
  }

  @override
  Future<void> addMemberToGroup({
    required GroupModel group,
    required AuthUserModel user,
    required String path,
    required String role,
  }) async {
    try {
      await _firestore
          .collection(path)
          .doc(group.id)
          .collection('members')
          .add({
        'user': user.toJson(),
        'role': role,
      });
      log('Member added to group successfully');
    } catch (e) {
      throw CustomException(
          message: 'An error occurred. Please try again later $e');
    }
  }

  @override
  Future<List<AuthUserModel>> loadUsersNotInThisGroup(
      {required String path, required String groupId}) async {
    try {
      final snapshot = await _firestore.collection(path).get();
      final usersNotInGroup = <AuthUserModel>[];

      for (var doc in snapshot.docs) {
        final user = AuthUserModel.fromJson(doc.data());
        usersNotInGroup.add(user);
      }

      return usersNotInGroup;
    } catch (e) {
      throw CustomException(
          message: 'An error occurred. Please try again later $e');
    }
  }
}
