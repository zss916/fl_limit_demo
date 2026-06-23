import 'package:flutter/material.dart';
import 'package:untitled5/pages/moment_feed.dart';
import 'package:untitled5/services/network_service.dart';
import 'package:untitled5/services/device_performance_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final networkService = NetworkService();
  await networkService.initialize();
  final performanceService = DevicePerformanceService();
  await performanceService.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '朋友圈',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const MomentFeedPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}