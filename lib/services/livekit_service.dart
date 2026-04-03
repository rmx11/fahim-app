import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../config/livekit_config.dart';

class JoinRoomResponse {
  const JoinRoomResponse({
    required this.serverUrl,
    required this.token,
  });

  final String serverUrl;
  final String token;
}

class LiveKitJoinException implements Exception {
  const LiveKitJoinException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LiveKitService {
  LiveKitService({
    HttpClient? httpClient,
    this.joinApiUrl = kLiveKitJoinApiUrl,
  }) : _httpClient = httpClient ?? HttpClient();

  static const Duration _requestTimeout = Duration(seconds: 15);

  final HttpClient _httpClient;
  final String joinApiUrl;

  Future<JoinRoomResponse> joinRoom({
    required String roomId,
    required String userId,
    required String userName,
  }) async {
    final trimmedRoomId = roomId.trim();
    final trimmedUserId = userId.trim();
    final trimmedUserName = userName.trim();

    if (trimmedRoomId.isEmpty) {
      throw const LiveKitJoinException('Room ID is missing.');
    }
    if (trimmedUserId.isEmpty) {
      throw const LiveKitJoinException('User ID is missing.');
    }
    if (trimmedUserName.isEmpty) {
      throw const LiveKitJoinException('User name is missing.');
    }

    try {
      final uri = Uri.parse(joinApiUrl);
      final request = await _httpClient
          .postUrl(uri)
          .timeout(_requestTimeout);
      request.headers.contentType = ContentType.json;
      request.write(
        jsonEncode({
          'roomId': trimmedRoomId,
          'userId': trimmedUserId,
          'userName': trimmedUserName,
        }),
      );

      debugPrint(
        'LiveKit join request started. roomId: $trimmedRoomId, userId: $trimmedUserId',
      );

      final response = await request.close().timeout(_requestTimeout);
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        debugPrint(
          'LiveKit join request failed. statusCode: ${response.statusCode}',
        );
        throw LiveKitJoinException(
          'LiveKit join failed with status ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const LiveKitJoinException(
          'Invalid LiveKit join response format.',
        );
      }

      final success = decoded['success'] == true;
      final data = decoded['data'];
      if (!success || data is! Map<String, dynamic>) {
        throw const LiveKitJoinException('LiveKit join response is invalid.');
      }

      final serverUrl = (data['serverUrl'] as String?)?.trim() ?? '';
      final token = (data['token'] as String?)?.trim() ?? '';

      if (serverUrl.isEmpty) {
        throw const LiveKitJoinException(
          'LiveKit join response is missing serverUrl.',
        );
      }
      if (token.isEmpty) {
        throw const LiveKitJoinException(
          'LiveKit join response is missing token.',
        );
      }

      debugPrint(
        'LiveKit join request succeeded. roomId: $trimmedRoomId, serverUrlPresent: ${serverUrl.isNotEmpty}',
      );

      return JoinRoomResponse(serverUrl: serverUrl, token: token);
    } on SocketException catch (error, stackTrace) {
      debugPrint('LiveKit join network failure: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw const LiveKitJoinException(
        'Unable to reach the LiveKit join API.',
      );
    } on FormatException catch (error, stackTrace) {
      debugPrint('LiveKit join response parse failure: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw const LiveKitJoinException('Invalid LiveKit join response.');
    } on TimeoutException catch (error, stackTrace) {
      debugPrint('LiveKit join timed out: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw const LiveKitJoinException('LiveKit join request timed out.');
    } on LiveKitJoinException {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('LiveKit join unexpected failure: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw const LiveKitJoinException('Failed to join the LiveKit room.');
    }
  }

  void dispose() {
    _httpClient.close(force: true);
  }
}
