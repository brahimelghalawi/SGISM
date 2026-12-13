-- =====================================================================
--  SGISME stock-service — DÉSACTIVATION du Row-Level Security (retour arrière)
--
--  Procédure de rollback :
--    1) app.rls.enabled=false  (application.properties) puis REDÉMARRER le backend,
--    2) appliquer ce script :
--         psql -U stock_app -h localhost -d stock -f db/disable_rls.sql
--
--  Après ce script, les tables ne sont plus soumises au RLS : l'app retrouve
--  EXACTEMENT le comportement des phases 1 & 2. Idempotent / ré-exécutable.
--  Exécuter en tant que propriétaire des tables (stock_app) — pas besoin de superuser.
-- =====================================================================

-- Supprime les policies et désactive le RLS table par table.

DROP POLICY IF EXISTS rls_article ON article;
ALTER TABLE article NO FORCE ROW LEVEL SECURITY;
ALTER TABLE article DISABLE  ROW LEVEL SECURITY;

DROP POLICY IF EXISTS rls_categorie ON categorie;
ALTER TABLE categorie NO FORCE ROW LEVEL SECURITY;
ALTER TABLE categorie DISABLE  ROW LEVEL SECURITY;

DROP POLICY IF EXISTS rls_entrepot ON entrepot;
ALTER TABLE entrepot NO FORCE ROW LEVEL SECURITY;
ALTER TABLE entrepot DISABLE  ROW LEVEL SECURITY;

DROP POLICY IF EXISTS rls_mouvement_stock ON mouvement_stock;
ALTER TABLE mouvement_stock NO FORCE ROW LEVEL SECURITY;
ALTER TABLE mouvement_stock DISABLE  ROW LEVEL SECURITY;

DROP POLICY IF EXISTS rls_alerte ON alerte;
ALTER TABLE alerte NO FORCE ROW LEVEL SECURITY;
ALTER TABLE alerte DISABLE  ROW LEVEL SECURITY;

DROP POLICY IF EXISTS rls_inventaire ON inventaire;
ALTER TABLE inventaire NO FORCE ROW LEVEL SECURITY;
ALTER TABLE inventaire DISABLE  ROW LEVEL SECURITY;

DROP POLICY IF EXISTS rls_ligne_inventaire ON ligne_inventaire;
ALTER TABLE ligne_inventaire NO FORCE ROW LEVEL SECURITY;
ALTER TABLE ligne_inventaire DISABLE  ROW LEVEL SECURITY;

DROP POLICY IF EXISTS rls_prevision ON prevision;
ALTER TABLE prevision NO FORCE ROW LEVEL SECURITY;
ALTER TABLE prevision DISABLE  ROW LEVEL SECURITY;

DROP POLICY IF EXISTS rls_stock ON stock;
ALTER TABLE stock NO FORCE ROW LEVEL SECURITY;
ALTER TABLE stock DISABLE  ROW LEVEL SECURITY;
