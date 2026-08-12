import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_service.dart';

final alertsProvider = FutureProvider<List<dynamic>>((ref) async {
  return await ApiService().getAlerts();
});
