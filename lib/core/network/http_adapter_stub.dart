import 'package:dio/dio.dart';

/// Stub adapter for non-IO platforms (web). Returns null so callers
/// can skip setting a platform-specific HttpClientAdapter.
HttpClientAdapter? createAdapter() => null;
