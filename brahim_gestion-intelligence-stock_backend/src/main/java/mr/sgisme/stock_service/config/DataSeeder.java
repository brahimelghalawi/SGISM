package mr.sgisme.stock_service.config;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import mr.sgisme.stock_service.entity.*;
import mr.sgisme.stock_service.enums.*;
import mr.sgisme.stock_service.repository.*;
import mr.sgisme.stock_service.service.AlerteService;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

/**
 * Initialise les données de référence.
 * <ul>
 *   <li>Les <b>entreprises de test</b> et les <b>comptes utilisateurs</b> (avec mot de passe
 *       BCrypt) sont garantis de façon IDEMPOTENTE à chaque démarrage : créés s'ils manquent,
 *       sinon mis à jour (rôle, entreprise, mot de passe re-hashé). Cela permet de réparer une
 *       base déjà existante sans la vider.</li>
 *   <li>Les <b>données de démonstration</b> (catégories, articles, entrepôts, stocks, mouvements)
 *       ne sont insérées qu'une seule fois (si aucune catégorie n'existe), pour éviter les doublons.</li>
 * </ul>
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class DataSeeder implements CommandLineRunner {

    /** Mot de passe commun à tous les comptes de test (temporaire, pour faciliter les tests). */
    private static final String TEST_PASSWORD = "0000";

    private final EntrepriseRepository entrepriseRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final CategorieRepository categorieRepository;
    private final ArticleRepository articleRepository;
    private final EntrepotRepository entrepotRepository;
    private final StockRepository stockRepository;
    private final MouvementStockRepository mouvementStockRepository;
    private final PasswordEncoder passwordEncoder;
    private final AlerteService alerteService;

    @Override
    public void run(String... args) {
        // 1) Entreprises (idempotent : par nom)
        // Téléphones : EXACTEMENT 8 chiffres (cf. validation EntrepriseRequest).
        Entreprise demo = ensureEntreprise("Entreprise Demo",
                "Nouakchott, Mauritanie", "45250000", "contact@demo.mr");
        Entreprise sahara = ensureEntreprise("Sahara Distribution",
                "Nouadhibou, Mauritanie", "45740000", "contact@sahara.mr");

        // 2) Comptes de test (idempotent : par email, mot de passe re-hashé BCrypt)
        ensureUser("Super", "Admin", "superadmin@sgisme.mr", Role.SUPER_ADMIN, null);

        ensureUser("Admin", "Demo", "admin@demo.mr", Role.ADMIN, demo.getId());
        ensureUser("Gestionnaire", "Demo", "gestionnaire@demo.mr", Role.GESTIONNAIRE, demo.getId());
        ensureUser("Magasinier", "Demo", "magasinier@demo.mr", Role.MAGASINIER, demo.getId());
        ensureUser("Decideur", "Demo", "decideur@demo.mr", Role.DECIDEUR, demo.getId());

        ensureUser("Admin", "Sahara", "admin@sahara.mr", Role.ADMIN, sahara.getId());
        ensureUser("Magasinier", "Sahara", "magasinier@sahara.mr", Role.MAGASINIER, sahara.getId());

        // 3) Données de démonstration (une seule fois)
        seedDemoData(demo.getId());

        // 4) Génère les alertes de seuil de façon COHÉRENTE avec la vraie logique métier
        //    (pas d'alertes écrites en dur). Idempotent : evaluerAlerte ne crée pas de doublon
        //    NON_LUE, donc rejouer à chaque démarrage est sans effet de bord.
        evaluerAlertesSeuil();

        printAccounts(demo, sahara);
    }

    /** Réévalue l'alerte de seuil de TOUS les articles via la logique métier réelle. */
    private void evaluerAlertesSeuil() {
        List<Article> articles = articleRepository.findAll();
        for (Article article : articles) {
            alerteService.evaluerAlerte(article);
        }
        log.info("[SEED] Évaluation des alertes de seuil terminée pour {} article(s).", articles.size());
    }

    // ---------------------------------------------------------------------
    // Helpers idempotents
    // ---------------------------------------------------------------------

    private Entreprise ensureEntreprise(String nom, String adresse, String tel, String email) {
        return entrepriseRepository.findByNom(nom).orElseGet(() ->
                entrepriseRepository.save(Entreprise.builder()
                        .nom(nom)
                        .adresse(adresse)
                        .telephone(tel)
                        .email(email)
                        .dateCreation(LocalDate.now())
                        .statut(StatutEntreprise.ACTIVE)
                        .build()));
    }

    private void ensureUser(String nom, String prenom, String email, Role role, Long entrepriseId) {
        Utilisateur user = utilisateurRepository.findByEmail(email).orElseGet(Utilisateur::new);
        user.setNom(nom);
        user.setPrenom(prenom);
        user.setEmail(email);
        user.setRole(role);
        user.setActif(true);
        user.setEntrepriseId(entrepriseId);
        // Toujours (re)hashé en BCrypt -> garantit un login fonctionnel même sur base existante.
        user.setMotDePasse(passwordEncoder.encode(TEST_PASSWORD));
        utilisateurRepository.save(user);
    }

    // ---------------------------------------------------------------------
    // Données de démonstration (catégories / articles / stocks / mouvements)
    // ---------------------------------------------------------------------

    private void seedDemoData(Long entId) {
        if (categorieRepository.count() > 0) {
            log.info("[SEED] Données de démonstration déjà présentes, insertion ignorée.");
            return;
        }
        log.info("[SEED] Insertion des données de démonstration (entrepriseId={})...", entId);

        Categorie catInfo = categorieRepository.save(Categorie.builder()
                .nom("Informatique").description("Matériel informatique").entrepriseId(entId).build());
        Categorie catBureau = categorieRepository.save(Categorie.builder()
                .nom("Fournitures de bureau").description("Papeterie et consommables").entrepriseId(entId).build());
        Categorie catNettoyage = categorieRepository.save(Categorie.builder()
                .nom("Produits de nettoyage").description("Hygiène et entretien").entrepriseId(entId).build());

        Article a1 = articleRepository.save(Article.builder()
                .reference("ART-001").designation("Ordinateur portable").description("PC portable 15 pouces")
                .unite("Pièce").prixUnitaire(new BigDecimal("18500.00")).codeBarre("6001234500011")
                .seuilMin(5).categorie(catInfo).entrepriseId(entId).build());
        Article a2 = articleRepository.save(Article.builder()
                .reference("ART-002").designation("Souris optique").description("Souris USB")
                .unite("Pièce").prixUnitaire(new BigDecimal("350.00")).codeBarre("6001234500028")
                .seuilMin(20).categorie(catInfo).entrepriseId(entId).build());
        Article a3 = articleRepository.save(Article.builder()
                .reference("ART-003").designation("Ramette papier A4").description("500 feuilles 80g")
                .unite("Ramette").prixUnitaire(new BigDecimal("180.00")).codeBarre("6001234500035")
                .seuilMin(30).categorie(catBureau).entrepriseId(entId).build());
        Article a4 = articleRepository.save(Article.builder()
                .reference("ART-004").designation("Stylo bille bleu").description("Boîte de 50")
                .unite("Boîte").prixUnitaire(new BigDecimal("220.00")).codeBarre("6001234500042")
                .seuilMin(15).categorie(catBureau).entrepriseId(entId).build());
        Article a5 = articleRepository.save(Article.builder()
                .reference("ART-005").designation("Détergent multi-surfaces").description("Bidon 5L")
                .unite("Bidon").prixUnitaire(new BigDecimal("450.00")).codeBarre("6001234500059")
                .seuilMin(10).categorie(catNettoyage).entrepriseId(entId).build());

        Entrepot e1 = entrepotRepository.save(Entrepot.builder()
                .nom("Entrepôt Central").adresse("Zone industrielle, Nouakchott")
                .responsable("Sidi Mohamed").entrepriseId(entId).build());
        Entrepot e2 = entrepotRepository.save(Entrepot.builder()
                .nom("Entrepôt Nord").adresse("Nouadhibou")
                .responsable("Fatimetou").entrepriseId(entId).build());

        stockRepository.saveAll(List.of(
                Stock.builder().article(a1).entrepot(e1).quantite(12).build(),
                Stock.builder().article(a2).entrepot(e1).quantite(50).build(),
                Stock.builder().article(a3).entrepot(e1).quantite(100).build(),
                Stock.builder().article(a4).entrepot(e2).quantite(40).build(),
                Stock.builder().article(a5).entrepot(e2).quantite(8).build()
        ));

        mouvementStockRepository.saveAll(List.of(
                MouvementStock.builder().type(TypeMouvement.ENTREE).quantite(12)
                        .dateMouvement(LocalDateTime.now().minusDays(5)).motif("Réception fournisseur")
                        .article(a1).entrepot(e1).entrepriseId(entId).build(),
                MouvementStock.builder().type(TypeMouvement.SORTIE).quantite(2)
                        .dateMouvement(LocalDateTime.now().minusDays(2)).motif("Affectation service IT")
                        .article(a2).entrepot(e1).entrepriseId(entId).build(),
                MouvementStock.builder().type(TypeMouvement.TRANSFERT).quantite(10)
                        .dateMouvement(LocalDateTime.now().minusDays(1)).motif("Transfert vers Entrepôt Nord")
                        .article(a4).entrepot(e2).entrepriseId(entId).build()
        ));

        log.info("[SEED] Données de démonstration insérées avec succès.");
    }

    private void printAccounts(Entreprise demo, Entreprise sahara) {
        String line = "============================================================";
        log.info("\n{}\n  COMPTES DE TEST (mot de passe commun : {})\n{}", line, TEST_PASSWORD, line);
        log.info("  {} | {} | {}", padRight("EMAIL", 26), padRight("RÔLE", 12), "ENTREPRISE");
        log.info("  ------------------------------------------------------------");
        logAccount("superadmin@sgisme.mr", "SUPER_ADMIN", "(toutes les entreprises)");
        logAccount("admin@demo.mr", "ADMIN", entrepriseLabel(demo));
        logAccount("gestionnaire@demo.mr", "GESTIONNAIRE", entrepriseLabel(demo));
        logAccount("magasinier@demo.mr", "MAGASINIER", entrepriseLabel(demo));
        logAccount("decideur@demo.mr", "DECIDEUR", entrepriseLabel(demo));
        logAccount("admin@sahara.mr", "ADMIN", entrepriseLabel(sahara));
        logAccount("magasinier@sahara.mr", "MAGASINIER", entrepriseLabel(sahara));
        log.info("{}", line);
    }

    private String entrepriseLabel(Entreprise e) {
        return e.getNom() + " (id=" + e.getId() + ")";
    }

    private void logAccount(String email, String role, String entreprise) {
        log.info("  {} | {} | {}", padRight(email, 26), padRight(role, 12), entreprise);
    }

    private String padRight(String s, int n) {
        if (s.length() >= n) return s;
        return s + " ".repeat(n - s.length());
    }
}
