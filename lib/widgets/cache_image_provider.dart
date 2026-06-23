import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:f_limit/f_limit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' as painting;
import 'package:path_provider/path_provider.dart';

import '../services/device_performance_service.dart';
import '../services/network_service.dart';

@immutable
class CacheImageProvider extends painting.ImageProvider<painting.NetworkImage>
    implements painting.NetworkImage {
  const CacheImageProvider(this.url, {this.scale = 1.0, this.headers});

  @override
  final String url;
  @override
  final double scale;
  @override
  final Map<String, String>? headers;

  static int get _maxCacheSize =>
      DevicePerformanceService().getImageCacheSize();
  static Duration get _cacheExpireTime =>
      DevicePerformanceService().getImageCacheExpireTime();

  static const int _wifiMaxConcurrent = 8;
  static const int _cellularMaxConcurrent = 4;
  static const int _disconnectedMaxConcurrent = 0;

  static int _currentCacheSize = 0;
  static final Map<String, int> _cacheFileSizes = {};

  static FLimit? _imageLoader;
  static FLimit _getImageLoader() {
    if (_imageLoader == null) {
      final networkService = NetworkService();
      final performanceService = DevicePerformanceService();
      int limit = _wifiMaxConcurrent;
      switch (networkService.currentStatus) {
        case NetworkStatus.wifi:
          limit = performanceService.getMaxConcurrentLoads();
          break;
        case NetworkStatus.cellular:
          limit =
              (_cellularMaxConcurrent <
                  performanceService.getMaxConcurrentLoads())
              ? _cellularMaxConcurrent
              : performanceService.getMaxConcurrentLoads();
          break;
        case NetworkStatus.disconnected:
          limit = _disconnectedMaxConcurrent;
          break;
        default:
          limit = performanceService.getMaxConcurrentLoads();
      }
      _imageLoader = fLimit(limit, queueStrategy: QueueStrategy.lifo);
    }
    return _imageLoader!;
  }

  static void updateLoaderLimit() {
    final networkService = NetworkService();
    final performanceService = DevicePerformanceService();
    int newLimit = _wifiMaxConcurrent;
    switch (networkService.currentStatus) {
      case NetworkStatus.wifi:
        newLimit = performanceService.getMaxConcurrentLoads();
        break;
      case NetworkStatus.cellular:
        newLimit =
            (_cellularMaxConcurrent <
                performanceService.getMaxConcurrentLoads())
            ? _cellularMaxConcurrent
            : performanceService.getMaxConcurrentLoads();
        break;
      case NetworkStatus.disconnected:
        newLimit = _disconnectedMaxConcurrent;
        break;
      default:
        newLimit = performanceService.getMaxConcurrentLoads();
    }
    _imageLoader = fLimit(newLimit, queueStrategy: QueueStrategy.lifo);
  }

  @override
  Future<CacheImageProvider> obtainKey(
    painting.ImageConfiguration configuration,
  ) {
    return SynchronousFuture<CacheImageProvider>(this);
  }

  @override
  ImageStreamCompleter loadImage(
    painting.NetworkImage key,
    painting.ImageDecoderCallback decode,
  ) {
    final StreamController<ImageChunkEvent> chunkEvents =
        StreamController<ImageChunkEvent>();

    return MultiFrameImageStreamCompleter(
      chunkEvents: chunkEvents.stream,
      codec: _loadAsync(key, chunkEvents, decode: decode),
      scale: key.scale,
      debugLabel: key.url,
      informationCollector: () => [
        DiagnosticsProperty<ImageProvider>('Image provider', this),
        DiagnosticsProperty<String>('URL', key.url),
      ],
    );
  }

  Future<ui.Codec> _loadAsync(
    painting.NetworkImage key,
    StreamController<ImageChunkEvent> chunkEvents, {
    required painting.ImageDecoderCallback decode,
  }) async {
    return _getImageLoader()(() async {
      try {
        assert(key == this);

        final String cacheKey = _cacheKeyFromImage(key.url);
        final File cacheFile = await _getCacheFile(cacheKey);
        final networkService = NetworkService();
        final performanceService = DevicePerformanceService();

        if (cacheFile.existsSync()) {
          final fileStat = cacheFile.statSync();
          if (DateTime.now().difference(fileStat.modified) <=
              _cacheExpireTime) {
            try {
              final Uint8List buffer = await cacheFile.readAsBytes();
              _currentCacheSize += buffer.lengthInBytes;
              _cacheFileSizes[cacheKey] = buffer.lengthInBytes;
              await _checkCacheSize();
              final ui.ImmutableBuffer immutableBuffer =
                  await ui.ImmutableBuffer.fromUint8List(buffer);
              return await decode(immutableBuffer);
            } catch (e) {
              await cacheFile.delete().catchError((_) => {});
            }
          } else {
            await cacheFile.delete().catchError((_) => {});
          }
        }

        if (networkService.currentStatus == NetworkStatus.disconnected) {
          throw Exception('No network connection');
        }

        final bytes = await getBytesFromNetwork(
          key.url,
          headers: headers,
          chunkEvents: chunkEvents,
        ).timeout(Duration(seconds: networkService.isCellular ? 20 : 30));

        if (bytes.lengthInBytes == 0) {
          throw Exception('NetworkImage is an empty file');
        }

        if (networkService.isWifi && bytes.lengthInBytes < _maxCacheSize) {
          await cacheFile.writeAsBytes(bytes).catchError((_) => {});
          _currentCacheSize += bytes.lengthInBytes;
          _cacheFileSizes[cacheKey] = bytes.lengthInBytes;
          await _checkCacheSize();
        }

        final ui.ImmutableBuffer buffer =
            await ui.ImmutableBuffer.fromUint8List(bytes);
        final ui.Codec codec = await decode(buffer);

        return codec;
      } catch (e) {
        scheduleMicrotask(() {
          PaintingBinding.instance.imageCache.evict(key);
        });
        rethrow;
      } finally {
        chunkEvents.close();
      }
    });
  }

  static Future<void> _checkCacheSize() async {
    if (_currentCacheSize > _maxCacheSize) {
      await _cleanupCache();
    }
  }

  static Future<void> _cleanupCache() async {
    try {
      final directory = await getTemporaryDirectory();
      final cacheDir = Directory('${directory.path}/image-caches');
      if (!cacheDir.existsSync()) return;

      final files = cacheDir.listSync().whereType<File>().toList();
      files.sort(
        (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
      );

      int bytesToRemove = _currentCacheSize - (_maxCacheSize ~/ 2);
      int removedBytes = 0;

      for (final file in files) {
        if (removedBytes >= bytesToRemove) break;

        final fileStat = file.statSync();
        final fileName = file.path.split('/').last;

        try {
          await file.delete();
          removedBytes += fileStat.size;
          _currentCacheSize -= fileStat.size;
          _cacheFileSizes.remove(fileName);
        } catch (_) {}
      }
    } catch (_) {}
  }

  static String _cacheKeyFromImage(String url) {
    return base64Url.encode(utf8.encode(url));
  }

  static Future<File> _getCacheFile(String cacheKey) async {
    final directory = await getTemporaryDirectory();
    final cacheDir = Directory('${directory.path}/image-caches');
    if (!cacheDir.existsSync()) {
      await cacheDir.create(recursive: true);
    }
    return File('${cacheDir.path}/$cacheKey');
  }

  static Future<Uint8List> getBytesFromNetwork(
    String url, {
    Map<String, String>? headers,
    StreamController<ImageChunkEvent>? chunkEvents,
  }) async {
    final Uri resolved = Uri.base.resolve(url);
    final httpClient = HttpClient()
      ..autoUncompress = false
      ..connectionTimeout = const Duration(seconds: 15);

    final request = await httpClient.getUrl(resolved);
    headers?.forEach((name, value) => request.headers.add(name, value));

    final response = await request.close();

    if (response.statusCode != HttpStatus.ok) {
      await response.drain<List<int>>(<int>[]);
      throw painting.NetworkImageLoadException(
        statusCode: response.statusCode,
        uri: resolved,
      );
    }

    return consolidateHttpClientResponseBytes(
      response,
      onBytesReceived: (int cumulative, int? total) {
        chunkEvents?.add(
          ImageChunkEvent(
            cumulativeBytesLoaded: cumulative,
            expectedTotalBytes: total,
          ),
        );
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CacheImageProvider && url == other.url && scale == other.scale;

  @override
  int get hashCode => url.hashCode ^ scale.hashCode;

  @override
  WebHtmlElementStrategy get webHtmlElementStrategy =>
      throw UnimplementedError();
}
