import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasaflow/core/database/platform_repositories.dart';
import 'package:kasaflow/core/database/platform_repositories_native.dart'
    if (dart.library.js_interop) 'package:kasaflow/core/database/platform_repositories_web.dart';

final platformRepositoriesProvider = Provider<PlatformRepositories>((ref) {
  return createPlatformRepositories(ref.onDispose);
});
