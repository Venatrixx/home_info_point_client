import 'package:home_info_point_client/src/models/hip_exception.dart';

enum HipResponseType { successful, successfulWithError, error }

class HipResponse {
  final HipResponseType type;

  final String? message;

  final dynamic data;

  final List<HipException> errors;
  bool get hasErrors => errors.isNotEmpty;

  HipResponse({
    required this.type,
    this.message,
    this.data,
    this.errors = const [],
  });
}
