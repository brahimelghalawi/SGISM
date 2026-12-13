import '../core/network/api_service.dart';
import '../models/admin_stats.dart';

/// Accès REST aux statistiques globales de la plateforme (/api/admin/stats).
/// Réservé au SUPER_ADMIN.
class AdminStatsService {
  final ApiService _api;
  AdminStatsService(this._api);

  Future<AdminStats> getStats() async {
    final data = await _api.getObject('/admin/stats');
    return AdminStats.fromJson(data);
  }
}
