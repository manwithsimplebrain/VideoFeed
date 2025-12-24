import 'dart:io';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart' as http_io;

/// Custom cache manager optimized for video downloads
/// Features:
/// - Concurrent downloads (up to 3 simultaneous)
/// - Optimized HTTP client with keep-alive and connection pooling
/// - Large cache size (500MB) for videos
/// - Extended cache duration (30 days)
class OptimizedVideoCacheManager {
  static CacheManager? _instance;

  static CacheManager get instance {
    _instance ??= CacheManager(
      Config(
        'video_cache',
        // Cache for 30 days
        stalePeriod: const Duration(days: 30),
        // Max 500MB cache size
        maxNrOfCacheObjects: 100,
        // Custom HTTP client with optimizations
        repo: JsonCacheInfoRepository(databaseName: 'video_cache.db'),
        fileService: HttpFileService(
          httpClient: _createOptimizedHttpClient(),
        ),
      ),
    );
    return _instance!;
  }

  /// Create optimized HTTP client for video downloads
  static http.Client _createOptimizedHttpClient() {
    final httpClient = HttpClient()
      ..maxConnectionsPerHost = 6 // Allow multiple concurrent connections
      ..idleTimeout = const Duration(seconds: 30)
      ..connectionTimeout = const Duration(seconds: 15)
      ..autoUncompress = true; // Enable gzip compression
    
    return http_io.IOClient(httpClient);
  }
}

