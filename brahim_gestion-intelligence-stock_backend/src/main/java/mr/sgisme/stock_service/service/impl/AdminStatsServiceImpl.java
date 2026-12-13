package mr.sgisme.stock_service.service.impl;

import lombok.RequiredArgsConstructor;
import mr.sgisme.stock_service.dto.AdminStatsResponse;
import mr.sgisme.stock_service.enums.StatutEntreprise;
import mr.sgisme.stock_service.repository.EntrepriseRepository;
import mr.sgisme.stock_service.repository.UtilisateurRepository;
import mr.sgisme.stock_service.service.AdminStatsService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AdminStatsServiceImpl implements AdminStatsService {

    private final EntrepriseRepository entrepriseRepository;
    private final UtilisateurRepository utilisateurRepository;

    @Override
    public AdminStatsResponse getGlobalStats() {
        long nbEntreprises = entrepriseRepository.count();
        long nbEntreprisesActives = entrepriseRepository.countByStatut(StatutEntreprise.ACTIVE);
        long nbUtilisateurs = utilisateurRepository.count();
        return new AdminStatsResponse(nbEntreprises, nbEntreprisesActives, nbUtilisateurs);
    }
}
