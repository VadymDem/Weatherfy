// lib/presentation/debug/cache_debug_screen.dart

import 'package:flutter/material.dart';
import 'package:weatherfy/core/utils/disk_cache_manager.dart';

class CacheDebugScreen extends StatefulWidget {
  const CacheDebugScreen({super.key});

  @override
  State<CacheDebugScreen> createState() => _CacheDebugScreenState();
}

class _CacheDebugScreenState extends State<CacheDebugScreen> {
  final DiskCacheManager _cacheManager = DiskCacheManager();
  List<CacheInfo> _cacheInfos = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadCacheInfo();
  }

  Future<void> _loadCacheInfo() async {
    setState(() => _loading = true);
    final infos = await _cacheManager.getAllCacheInfo();
    setState(() {
      _cacheInfos = infos;
      _loading = false;
    });
  }

  Future<void> _clearCache() async {
    await _cacheManager.clearAllCache();
    await _loadCacheInfo();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Кеш очищен')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Отладка кеша'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCacheInfo,
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _clearCache,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _cacheInfos.isEmpty
          ? const Center(
        child: Text('Кеш пуст'),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _cacheInfos.length,
        itemBuilder: (context, index) {
          final info = _cacheInfos[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.location_city,
                        color: info.isExpired ? Colors.red : Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          info.key,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (info.isExpired)
                        const Chip(
                          label: Text('Истёк'),
                          backgroundColor: Colors.red,
                          labelStyle: TextStyle(color: Colors.white),
                        ),
                    ],
                  ),
                  const Divider(height: 24),
                  _buildInfoRow('Сохранён', _formatDateTime(info.savedAt)),
                  const SizedBox(height: 8),
                  _buildInfoRow('Возраст', info.ageFormatted),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Осталось',
                    info.isExpired ? 'Истёк' : info.remainingTimeFormatted,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: info.age.inSeconds / DiskCacheManager.cacheDuration.inSeconds,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      info.isExpired ? Colors.red : Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadCacheInfo,
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}.${dateTime.month}.${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}