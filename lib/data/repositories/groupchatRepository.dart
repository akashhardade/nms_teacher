import 'package:dio/dio.dart';
import 'package:eschool_saas_staff/utils/api.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class GroupChatRepository {
  Future<List<Map<String, dynamic>>> getGroups() async {
    try {
      final result = await Api.get(
        url: Api.getGroupChatList,
        useAuthToken: true,
      );

      return List<Map<String, dynamic>>.from(result['data'] ?? []);
    } catch (e) {
      if (kDebugMode) {
        print(e.toString());
      }
      throw ApiException(e.toString());
    }
  }

  Future<Map<String, dynamic>> getGroupMessages({
    required int groupId,
    required int page,
  }) async {
    try {
      final result = await Api.get(
        url: Api.getGroupMessage,
        useAuthToken: true,
        queryParameters: {
          'group_id': groupId,
          'page': page,
        },
      );

      return Map<String, dynamic>.from(result['data'] ?? []);
    } catch (e) {
      if (kDebugMode) {
        print(e.toString());
      }
      throw ApiException(e.toString());
    }
  }

  Future<void> sendGroupMessage({
    required int groupId,
    required String message,
    List<XFile>? files,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'group_id': groupId,
        'message': message,
        "files[]": <MultipartFile>[],
      };

      if (files != null && files.isNotEmpty) {
        for (var file in files) {
          (body['files[]'] as List).add(
            MultipartFile.fromFileSync(
              file.path,
              filename: file.name,
            ),
          );
        }
      } else {
        body.remove("files[]");
      }

      await Api.post(
        url: Api.getGroupMessage,
        useAuthToken: true,
        body: body,
      );
    } catch (e) {
      if (kDebugMode) {
        print(e.toString());
      }
      throw ApiException(e.toString());
    }
  }
}
