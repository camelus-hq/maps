import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The device's local-network IPv4 address, or `null` when it is not on a
/// network. Shown in settings so an agents host can reach the control server.
final FutureProvider<String?> localNetworkAddressProvider =
    FutureProvider<String?>((Ref ref) => resolveLocalNetworkAddress());

/// Picks the first non-loopback IPv4 address across the device's interfaces.
/// Pure and failure-tolerant: a platform that hides its interfaces (or a device
/// with no network) yields `null`, never an error.
Future<String?> resolveLocalNetworkAddress() async {
  try {
    final List<NetworkInterface> interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
      includeLinkLocal: false,
    );
    for (final NetworkInterface interface in interfaces) {
      for (final InternetAddress address in interface.addresses) {
        if (address.isLoopback) {
          continue;
        }
        return address.address;
      }
    }
  } catch (_) {
    // No network, or the platform does not expose the interfaces.
  }
  return null;
}
