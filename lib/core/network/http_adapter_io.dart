import 'dart:io';
import 'package:dio/io.dart';
import 'package:dio/dio.dart';

/// IO adapter for platforms that support `dart:io` (Android, iOS).
HttpClientAdapter? createAdapter() {
  final adapter = IOHttpClientAdapter();
  adapter.createHttpClient = () {
    final client = HttpClient();
    client.idleTimeout = const Duration(seconds: 15);
    client.maxConnectionsPerHost = 6;
    return client;
  };
  return adapter;
}
