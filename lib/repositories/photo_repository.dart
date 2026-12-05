import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'data_failure.dart';

const String cloudName = 'leebb7gq';
const String uploadPreset = 'notes_unsigned';

/// Uploads images to Cloudinary with an UNSIGNED preset.
/// No API secret is ever used or stored in the app.
class PhotoRepository {
  PhotoRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static final Uri _endpoint = Uri.parse(
    'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
  );

  /// Uploads the file at [filePath] and returns its `secure_url`.
  Future<String> upload(String filePath) async {
    try {
      final request = http.MultipartRequest('POST', _endpoint)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', filePath));
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamed);

      Map<String, dynamic>? json;
      try {
        json = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {}

      if (response.statusCode == 200 && json?['secure_url'] is String) {
        return json!['secure_url'] as String;
      }
      final reason = (json?['error'] as Map?)?['message'];
      throw DataFailure(
        reason is String
            ? 'Photo upload was rejected: $reason'
            : 'Photo upload failed. Please try again.',
      );
    } on DataFailure {
      rethrow;
    } on SocketException {
      throw const DataFailure(_offline);
    } on http.ClientException {
      throw const DataFailure(_offline);
    } on TimeoutException {
      throw const DataFailure(
        'The photo upload timed out. Check your connection and try again.',
      );
    } on FileSystemException {
      throw const DataFailure(
        'Could not read one of the photos. Remove it and add it again.',
      );
    } catch (_) {
      throw const DataFailure('Photo upload failed. Please try again.');
    }
  }

  static const _offline =
      'No internet connection. Check your network and try again.';
}
