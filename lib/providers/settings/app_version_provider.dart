import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The installed game's version and build number.
final appVersionProvider = FutureProvider<PackageInfo>((ref) {
  return PackageInfo.fromPlatform();
});
