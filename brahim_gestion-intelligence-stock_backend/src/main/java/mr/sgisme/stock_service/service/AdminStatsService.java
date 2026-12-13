package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.AdminStatsResponse;

public interface AdminStatsService {
    /** Statistiques globales agrégées (non sensibles) pour le SUPER_ADMIN. */
    AdminStatsResponse getGlobalStats();
}
