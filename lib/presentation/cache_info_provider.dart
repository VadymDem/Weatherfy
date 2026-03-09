import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weatherfy/presentation/repository_providers.dart';

final cacheInfoProvider = FutureProvider((ref) async {
  final cache = ref.read(diskCacheManagerProvider);
  return cache.getAllCacheInfo();
});
