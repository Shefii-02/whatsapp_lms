import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/reverb_service.dart';

final reverbServiceProvider = Provider<ReverbService>((ref) {
  return ReverbService();
});