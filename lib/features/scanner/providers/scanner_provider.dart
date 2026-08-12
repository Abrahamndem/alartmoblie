import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_service.dart';

final scannerStatusProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return await ApiService().getScannerStatus();
});
