import 'dart:async';

import 'package:flutter/material.dart';

import '../data/moment_data.dart';
import '../services/bing_image_service.dart';
import '../services/device_performance_service.dart';
import '../services/network_service.dart';
import '../widgets/cache_image_provider.dart';
import '../widgets/moment_card.dart';

class MomentFeedPage extends StatefulWidget {
  const MomentFeedPage({super.key});

  @override
  State<MomentFeedPage> createState() => _MomentFeedPageState();
}

class _MomentFeedPageState extends State<MomentFeedPage> {
  List<Moment> _moments = [];
  List<String> _bingImages = [];
  bool _isLoading = false;
  bool _isInitialLoading = true;
  final ScrollController _scrollController = ScrollController();

  NetworkStatus _networkStatus = NetworkStatus.connected;
  late StreamSubscription<NetworkStatus> _networkSubscription;

  late DevicePerformanceService _performanceService;

  @override
  void initState() {
    super.initState();
    _performanceService = DevicePerformanceService();
    _scrollController.addListener(_onScroll);
    _initNetworkService();
    _fetchImagesAndLoadMoments();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _networkSubscription.cancel();
    super.dispose();
  }

  Future<void> _initNetworkService() async {
    final networkService = NetworkService();
    await networkService.initialize();
    setState(() {
      _networkStatus = networkService.currentStatus;
    });

    _networkSubscription = networkService.onStatusChanged.listen((status) {
      setState(() {
        _networkStatus = status;
      });
      CacheImageProvider.updateLoaderLimit();
      _showNetworkStatusSnackBar(status);
    });
  }

  void _showNetworkStatusSnackBar(NetworkStatus status) {
    if (!mounted) return;

    String message;
    Color backgroundColor;

    switch (status) {
      case NetworkStatus.wifi:
        message = '已连接Wi-Fi';
        backgroundColor = Colors.green;
        break;
      case NetworkStatus.cellular:
        message = '已切换至蜂窝网络';
        backgroundColor = Colors.orange;
        break;
      case NetworkStatus.disconnected:
        message = '网络连接已断开';
        backgroundColor = Colors.red;
        break;
      default:
        message = '网络状态已更新';
        backgroundColor = Colors.grey;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _fetchImagesAndLoadMoments() async {
    setState(() {
      _isInitialLoading = true;
    });

    final networkService = NetworkService();
    if (!networkService.isConnected) {
      setState(() {
        _isInitialLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('当前无网络连接，无法加载新内容'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      final images = await BingImageService.fetchImages(count: 10);
      setState(() {
        _bingImages = images;
        _moments = createMockMoments(_bingImages);
        _isInitialLoading = false;
      });
    } catch (e) {
      setState(() {
        _isInitialLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('加载失败，请重试')));
      }
    }
  }

  Future<void> _handleRefresh() async {
    await _fetchImagesAndLoadMoments();
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading) return;

    final networkService = NetworkService();
    if (!networkService.isConnected) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('当前无网络连接，无法加载更多'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 1500));

    setState(() {
      _moments.addAll(createMockMoments(_bingImages));
      _isLoading = false;
    });
  }

  Widget _buildNetworkStatusBar() {
    if (_networkStatus == NetworkStatus.connected) {
      return const SizedBox.shrink();
    }

    String message;
    Color backgroundColor;
    IconData icon;

    switch (_networkStatus) {
      case NetworkStatus.wifi:
        message = 'Wi-Fi连接';
        backgroundColor = Colors.green;
        icon = Icons.wifi;
        break;
      case NetworkStatus.cellular:
        message = '蜂窝网络';
        backgroundColor = Colors.orange;
        icon = Icons.signal_cellular_4_bar;
        break;
      case NetworkStatus.disconnected:
        message = '无网络连接';
        backgroundColor = Colors.red;
        icon = Icons.signal_cellular_0_bar;
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      height: 28,
      color: backgroundColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            message,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cacheExtent = _performanceService.getListViewCacheExtent();
    final useShadows = _performanceService.shouldUseShadows();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: useShadows ? 0.5 : 0,
        leading: IconButton(
          icon: const Icon(Icons.camera_alt, color: Colors.black),
          onPressed: () {},
        ),
        title: const Text(
          '朋友圈',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildNetworkStatusBar(),
          Expanded(
            child: _isInitialLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _handleRefresh,
                    backgroundColor: Colors.white,
                    color: Colors.green,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      cacheExtent: cacheExtent.toDouble(),
                      itemCount: _moments.length + (_isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _moments.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        return MomentCard(moment: _moments[index]);
                      },
                      controller: _scrollController,
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final networkService = NetworkService();
          if (!networkService.isConnected) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('当前无网络连接，无法发布'),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('发布朋友圈功能开发中')));
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }
}
