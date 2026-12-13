-- =====================================================================
--  SGISME stock-service — Row-Level Security (phase 3, defense-in-depth)
--  ACTIVATION des policies RLS. À appliquer MANUELLEMENT quand on active RLS.
--
--  Pré-requis / exécution :
--    - Sauvegarder la base AVANT (pg_dump).
--    - Exécuter en tant que PROPRIÉTAIRE des tables (rôle "stock_app") — suffisant,
--      PAS besoin de superuser :
--        psql -U stock_app -h localhost -d stock -v ON_ERROR_STOP=1 -f db/rls_policies.sql
--    - Puis mettre app.rls.enabled=true et REDÉMARRER le backend.
--
--  Idempotent : ré-exécutable sans erreur (DROP POLICY IF EXISTS avant CREATE ;
--  ENABLE/FORCE sont sans effet s'ils sont déjà posés).
--
--  Modèle d'isolation (sans variable "bypass", sans réglage de rôle => pas de superuser) :
--    - Variable de session app.current_entreprise_id :
--        * ABSENTE  -> contexte «système» (seed au démarrage, SUPER_ADMIN) : voit tout ;
--        * POSÉE    -> restriction STRICTE aux lignes de cette entreprise.
--    - Les requêtes web métier posent, DANS leur transaction (aspect applicatif) :
--        SET LOCAL app.current_entreprise_id = <id du JWT>
--      ce qui active l'isolation le temps de la requête (auto-reset en fin de tx).
--    - FORCE ROW LEVEL SECURITY est indispensable car le rôle applicatif est PROPRIÉTAIRE
--      des tables (sinon le propriétaire contourne le RLS).
--
--  Note de posture : «variable absente => voit tout» est un choix assumé (defense-in-depth).
--  Si l'aspect n'armait pas une requête métier, on retombe sur l'isolation applicative
--  (phase 1) + rôles (phase 2), qui restent en place. Ce n'est pas une régression de sécurité.
-- =====================================================================

-- ---------- article ----------
ALTER TABLE article ENABLE ROW LEVEL SECURITY;
ALTER TABLE article FORCE  ROW LEVEL SECURITY;
DROP POLICY IF EXISTS rls_article ON article;
CREATE POLICY rls_article ON article
  USING (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  )
  WITH CHECK (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  );

-- ---------- categorie ----------
ALTER TABLE categorie ENABLE ROW LEVEL SECURITY;
ALTER TABLE categorie FORCE  ROW LEVEL SECURITY;
DROP POLICY IF EXISTS rls_categorie ON categorie;
CREATE POLICY rls_categorie ON categorie
  USING (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  )
  WITH CHECK (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  );

-- ---------- entrepot ----------
ALTER TABLE entrepot ENABLE ROW LEVEL SECURITY;
ALTER TABLE entrepot FORCE  ROW LEVEL SECURITY;
DROP POLICY IF EXISTS rls_entrepot ON entrepot;
CREATE POLICY rls_entrepot ON entrepot
  USING (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  )
  WITH CHECK (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  );

-- ---------- mouvement_stock ----------
ALTER TABLE mouvement_stock ENABLE ROW LEVEL SECURITY;
ALTER TABLE mouvement_stock FORCE  ROW LEVEL SECURITY;
DROP POLICY IF EXISTS rls_mouvement_stock ON mouvement_stock;
CREATE POLICY rls_mouvement_stock ON mouvement_stock
  USING (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  )
  WITH CHECK (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  );

-- ---------- alerte ----------
ALTER TABLE alerte ENABLE ROW LEVEL SECURITY;
ALTER TABLE alerte FORCE  ROW LEVEL SECURITY;
DROP POLICY IF EXISTS rls_alerte ON alerte;
CREATE POLICY rls_alerte ON alerte
  USING (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  )
  WITH CHECK (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  );

-- ---------- inventaire ----------
ALTER TABLE inventaire ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventaire FORCE  ROW LEVEL SECURITY;
DROP POLICY IF EXISTS rls_inventaire ON inventaire;
CREATE POLICY rls_inventaire ON inventaire
  USING (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  )
  WITH CHECK (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  );

-- ---------- ligne_inventaire ----------
ALTER TABLE ligne_inventaire ENABLE ROW LEVEL SECURITY;
ALTER TABLE ligne_inventaire FORCE  ROW LEVEL SECURITY;
DROP POLICY IF EXISTS rls_ligne_inventaire ON ligne_inventaire;
CREATE POLICY rls_ligne_inventaire ON ligne_inventaire
  USING (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  )
  WITH CHECK (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  );

-- ---------- prevision ----------
ALTER TABLE prevision ENABLE ROW LEVEL SECURITY;
ALTER TABLE prevision FORCE  ROW LEVEL SECURITY;
DROP POLICY IF EXISTS rls_prevision ON prevision;
CREATE POLICY rls_prevision ON prevision
  USING (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  )
  WITH CHECK (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
  );

-- ---------- stock (CAS PARTICULIER : pas de colonne entreprise_id) ----------
-- L'entreprise du stock est celle de son article -> policy RELATIONNELLE via article.
ALTER TABLE stock ENABLE ROW LEVEL SECURITY;
ALTER TABLE stock FORCE  ROW LEVEL SECURITY;
DROP POLICY IF EXISTS rls_stock ON stock;
CREATE POLICY rls_stock ON stock
  USING (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR EXISTS (
      SELECT 1 FROM article a
      WHERE a.id = stock.article_id
        AND a.entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
    )
  )
  WITH CHECK (
    NULLIF(current_setting('app.current_entreprise_id', true), '') IS NULL
    OR EXISTS (
      SELECT 1 FROM article a
      WHERE a.id = stock.article_id
        AND a.entreprise_id = NULLIF(current_setting('app.current_entreprise_id', true), '')::bigint
    )
  );

-- Vérification rapide (optionnel) :
--   SELECT relname, relrowsecurity, relforcerowsecurity FROM pg_class
--   WHERE relname IN ('article','categorie','entrepot','mouvement_stock','alerte',
--                     'inventaire','ligne_inventaire','prevision','stock')
--   ORDER BY relname;
