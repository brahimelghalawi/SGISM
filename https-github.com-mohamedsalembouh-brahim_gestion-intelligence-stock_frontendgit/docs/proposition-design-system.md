# Inventiq — Proposition de Design System

> Document de proposition **uniquement**. Aucun code applicatif n'est modifié.
> À valider avant toute implémentation. Cible : look **moderne, pro, élégant, distinctif**
> (esprit SaaS haut de gamme), sans être criard. Marque conservée : **Inventiq**.

---

## Étape 1 — Audit visuel (factuel)

Le thème est **déjà centralisé** dans `lib/core/theme/app_theme.dart` + `app_colors.dart`,
ce qui est une excellente base : le changement pourra se propager presque partout sans
toucher les écrans. Les faiblesses observées :

1. **Palette terne.** Le teal `#0F4C5C` est sombre et désaturé ; associé au fond gris-vert
   `#F4F6F7` et au texte quasi-noir `#1A2A2E`, l'ensemble paraît « éteint ». L'accent
   terracotta `#E07A5F` est doux mais peu distinctif. Aucun dégradé de neutres moderne.

2. **Manque de profondeur.** Les cartes sont en `elevation: 0` avec seulement une bordure
   et une ombre quasi invisible (`IndicatorCard` : noir à **3 %** d'opacité). Résultat « plat ».
   L'AppBar est une bande teal pleine, `elevation: 0` — lourde et un peu datée.

3. **Hiérarchie typographique faible et dispersée.** Aucune police custom : on hérite du
   Roboto système. Les tailles/graisses sont **codées en dur partout** (`fontSize: 22/18/13`,
   `FontWeight.w800/w700`) au lieu de s'appuyer sur les tokens du `textTheme`. Le composant
   `_SectionTitle` est même **dupliqué** (dashboard + dashboard plateforme). Difficile à
   maintenir et incohérent d'un écran à l'autre.

4. **Arabe non géré typographiquement.** Sans `google_fonts`, le rendu arabe retombe sur la
   police système de l'OS → incohérence visuelle entre fr/en et ar, et rendu souvent médiocre.

5. **Sémantique des boutons ambiguë.** `ElevatedButton` = primaire (teal), mais
   `FilledButton` = accent (terracotta) et le `FAB` = accent aussi. Deux « boutons pleins »
   de couleurs différentes brouillent la hiérarchie d'action.

6. **Icônes de tailles hétérogènes.** On trouve `13, 20, 28, 32, 44, 52, 58` selon les écrans,
   sans échelle définie. Les conteneurs d'icônes KPI (54×54, radius 14) sont corrects mais
   isolés.

7. **Espacements irréguliers.** Mélange de `10/12/14/16/18/22/28` sans échelle d'espacement
   formelle → rythme visuel un peu flottant.

8. **Badges/contrastes limites.** `StatusBadge` teinte la couleur à 12 % et écrit le label
   dans la couleur pleine : OK pour rouge/vert/bleu, mais limite en lisibilité pour le
   warning ambré sur fond très clair.

**Bonne nouvelle :** la structure est saine (thème central, widgets partagés `IndicatorCard`,
`StatusBadge`, `EmptyState`, `AsyncView`…). La refonte est surtout une affaire de **tokens**
(couleurs, typo, ombres, rayons, espacements) et de quelques composants, pas de réécriture.

---

## Étape 2 — Design System proposé

### 2.1 Palette de couleurs

Deux options cohérentes. **Option A recommandée** (indigo + ambre) : chaleureuse, premium,
distinctive. **Option B** (bleu nuit + émeraude) : plus sobre/« corporate finance ».

Les **neutres** sont communs aux deux (gris légèrement froids, type « slate », plus nets que
l'actuel gris-vert).

#### Neutres & sémantiques (communs)

| Rôle | HEX | Note |
|---|---|---|
| Background (fond app) | `#F8FAFC` | gris froid très clair, plus net que l'actuel |
| Surface (cartes) | `#FFFFFF` | blanc pur |
| Surface « muted » | `#F1F5F9` | fonds secondaires, états vides |
| Bordure | `#E2E8F0` | fine, discrète |
| Texte titre | `#0F172A` | quasi-noir bleuté, élégant |
| Texte corps | `#334155` | gris ardoise |
| Texte secondaire | `#64748B` | légendes, sous-titres |
| Texte tertiaire / hint | `#94A3B8` | placeholders |
| Succès | `#16A34A` | vert |
| Warning | `#F59E0B` | ambre (Option B uniquement, voir note) |
| Erreur / destructif | `#DC2626` | rouge |
| Info | `#2563EB` | bleu |

#### Option A — « Indigo & Ambre » (recommandée)

| Rôle | HEX |
|---|---|
| Primaire | `#4F46E5` (indigo) |
| Primaire foncé | `#3730A3` |
| Primaire clair | `#818CF8` |
| Accent (secondaire) | `#F59E0B` (ambre/or) |
| Accent foncé | `#D97706` |

> ⚠️ En Option A, l'accent ambré sert aux **highlights/FAB/éléments mis en avant**. Pour éviter
> toute confusion avec l'accent, le **warning sémantique** passe à l'orange `#EA580C`
> (distinct de l'ambre). Le rouge reste l'erreur, le vert le succès, le bleu l'info.

Esprit : cool indigo (confiance, tech) réchauffé par un or vibrant. Très « SaaS premium ».

#### Option B — « Bleu nuit & Émeraude » (alternative sobre)

| Rôle | HEX |
|---|---|
| Primaire | `#1D4ED8` (bleu profond) |
| Primaire foncé | `#1E3A8A` |
| Primaire clair | `#60A5FA` |
| Accent (secondaire) | `#10B981` (émeraude) |
| Accent foncé | `#059669` |

Esprit : enterprise/finance, calme et crédible. Ici le warning ambré `#F59E0B` ne pose pas de
conflit (l'accent est vert).

**Contraste / accessibilité :** texte titre `#0F172A` et corps `#334155` sur surface blanche
dépassent largement WCAG AA. Le texte blanc sur primaire (indigo `#4F46E5` ou bleu `#1D4ED8`)
passe AA pour le texte de boutons/AppBar. Éviter le texte ambre/jaune sur blanc en taille
corps (réserver l'ambre aux pastilles, icônes, fonds teintés).

---

### 2.2 Typographie

**Police Google Fonts unique latin + arabe : `Readex Pro`** (recommandée) — moderne,
géométrique, excellent support arabe, très lisible aux petites tailles. Via le package
`google_fonts`.

Alternatives valables : **IBM Plex Sans Arabic** (corporate, très propre) ou **Cairo**
(géométrique, populaire en arabe). Une seule famille pour les 3 langues garantit la cohérence
et simplifie le RTL.

> Optionnel : police « display » distincte pour le wordmark Inventiq (splash/login), p.ex.
> `Plus Jakarta Sans` en latin uniquement. Non indispensable.

#### Hiérarchie (mapping sur `TextTheme` Material 3)

| Token | Usage | Taille | Graisse | Couleur |
|---|---|---|---|---|
| `displaySmall` | Wordmark Inventiq | 30 | 800 | — |
| `headlineSmall` | Titre d'écran (gros) | 24 | 700 | titre |
| `titleLarge` | Titre AppBar | 20 | 700 | onPrimary |
| `titleMedium` | Titres de section (`_SectionTitle`) | 18 | 700 | titre |
| `titleSmall` | Titres de carte / item | 15–16 | 700 | titre |
| `bodyLarge` | Valeur KPI | 22–24 | 800 | titre |
| `bodyMedium` | Corps de texte | 14 | 400/500 | corps |
| `bodySmall` | Légendes, dates | 12–13 | 500 | secondaire |
| `labelLarge` | Texte de bouton | 15 | 600 | — |
| `labelSmall` | Badges / surtitres | 11–12 | 700 | couleur du badge |

Objectif : remplacer **tous** les `TextStyle` codés en dur par ces tokens (`Theme.of(context)
.textTheme.titleMedium`, etc.) → hiérarchie nette et uniforme.

---

### 2.3 Profondeur & forme

**Échelle de rayons :**
- Cartes / conteneurs : **16**
- Boutons / champs : **12**
- Pastilles d'icônes KPI : **14**
- Badges / chips : **8**
- Logo (splash/login) : **24–28**

**Échelle d'espacement (rythme 4 pt) :** `4 · 8 · 12 · 16 · 20 · 24 · 32`. S'y tenir partout.

**Ombres douces (2 niveaux) :**
- *Niveau 1* (cartes, KPI) : `color: primary @ 6–8 %`, `blur: 16`, `offset: (0, 4)` — une ombre
  **teintée** par la primaire donne un relief subtil et premium (vs l'actuel noir à 3 %, presque
  invisible).
- *Niveau 2* (éléments flottants, bottom sheets, FAB) : `color: noir @ 12 %`, `blur: 24`,
  `offset: (0, 8)`.

Style de carte cible : surface blanche + bordure `#E2E8F0` très fine **+ ombre niveau 1**.
La bordure seule (actuelle) sera complétée par l'ombre teintée pour casser l'effet « plat ».

---

### 2.4 Icônes

- Set : **Material Symbols Rounded** (cohérent avec les `_rounded` déjà utilisés), un seul
  style partout (rounded), jamais de mélange outlined/filled aléatoire.
- **Échelle de tailles harmonisée :** `18` (inline/dense), `20` (badges), `24` (standard
  liste/bouton), `28` (raccourcis), `32` (KPI). Plus de `13`/`52`/`58` arbitraires.
- Conteneur d'icône standard : carré `48×48`, radius `14`, fond = couleur @ 12 %, icône en
  couleur pleine `24`.
- **Couleur d'accent** sur les icônes clés (FAB, action principale, KPI mis en avant) pour
  guider l'œil.

---

### 2.5 Composants (direction visuelle cible)

- **AppBar** : fond **surface blanche** (et non plus bande teal pleine), titre en `titleLarge`
  couleur titre, fine ombre niveau 1 au scroll. Variante « héro » (dashboard) possible avec
  léger dégradé primaire. → look plus léger et moderne.
- **Boutons** :
  - *Primaire* = `ElevatedButton` plein **primaire**, radius 12, ombre niveau 1, label
    `labelLarge`.
  - *Secondaire* = `OutlinedButton` bordure primaire, fond transparent.
  - *Destructif* = plein **erreur** `#DC2626` (ou outlined rouge selon contexte).
  - *Accent / mise en avant* = réservé au FAB et aux CTA marketing, couleur **accent**.
  - Clarifier : ne plus utiliser `FilledButton` accent comme « second bouton » générique.
- **Champs de formulaire** : `filled` fond `surfaceMuted` (#F1F5F9) au repos, bordure fine,
  bordure primaire 1.6 px au focus, radius 12, icône préfixe couleur secondaire → couleur
  primaire au focus.
- **Cartes KPI** (`IndicatorCard`) : surface blanche, ombre niveau 1, pastille d'icône 48×48
  teintée, valeur `bodyLarge` 800, label `bodySmall`. Optionnel : petit delta/tendance.
- **Badges de statut** (`StatusBadge`) : fond couleur @ 12–14 %, texte `labelSmall` 700 dans une
  teinte **assez foncée** de la couleur (pas la couleur pure pour le warning) → lisibilité.
  Variantes : actif/inactif (vert/gris), lu/non-lu (gris/accent), écart inventaire
  (vert/orange/rouge selon ampleur).
- **États vides** (`EmptyState`) : cercle teinté primaire @ 8 %, icône 44, titre `titleSmall`,
  message `bodyMedium` secondaire. À conserver, harmoniser tailles.
- **Listes** : items en cartes blanches espacées (déjà le cas), padding 16, ombre niveau 1,
  séparateur évité au profit de l'espacement.
- **NavigationBar** : conserver, indicateur teinté primaire, icône/label primaire si
  sélectionné.

---

### 2.6 Cohérence RTL & multilingue

- Police unique latin+arabe (Readex Pro) → rendu **identique en qualité** sur fr/ar/en.
- Material 3 + `flutter_localizations` gèrent déjà la bascule LTR/RTL automatiquement
  (`Directionality`). À l'implémentation : utiliser **`EdgeInsetsDirectional`** et
  `AlignmentDirectional` plutôt que `left/right` pour tout padding asymétrique (les paddings
  actuels sont surtout symétriques ou `bottom`, donc faible risque).
- Icônes directionnelles (`chevron_right`) : préférer `Icons.chevron_right_rounded` qui se
  retourne via `AutoMirroredIcons` / `textDirection` — à vérifier au cas par cas.
- Aucune couleur/typo proposée n'a de dépendance à la direction → palette et hiérarchie
  **impeccables en arabe**.

---

## Étape 3 — Plan d'implémentation par phases

> À exécuter dans des sessions séparées. Chaque phase préserve i18n (fr/ar/en), RTL et la
> logique métier.

### Phase A — Tokens & ThemeData centralisé *(le plus structurant)*
- Refondre `app_colors.dart` avec la palette validée (A ou B) + neutres + tertiaire.
- Ajouter `google_fonts` à `pubspec.yaml`, brancher `Readex Pro` sur `textTheme` dans
  `app_theme.dart`, définir tous les tokens (`headlineSmall`…`labelSmall`).
- Définir radii, ombres (2 niveaux) et compléter `ColorScheme` (onSurface, tertiary…).
- **Change :** rendu global (couleurs, police, formes) sur tous les écrans d'un coup.
- **Risque :** faible-moyen. Les `TextStyle` codés en dur ne reprendront pas encore les
  nouveaux tokens (ils gardent leurs tailles), mais hériteront couleur + police. Vérifier les
  contrastes texte-sur-couleur.
- **i18n/RTL :** la police arabe s'applique immédiatement ; aucun texte touché.

### Phase B — Composants partagés
- `IndicatorCard`, `StatusBadge`, `EmptyState`, `_SectionTitle` (à **extraire** en widget
  partagé, supprimer la duplication), boutons, champs.
- Remplacer les `TextStyle` en dur par les tokens du `textTheme` ; appliquer ombres niveau 1.
- **Change :** cartes/badges/sections homogènes partout.
- **Risque :** faible (widgets isolés, API inchangée).

### Phase C — Écrans clés
- Splash, Login (alléger les dégradés, wordmark sur nouvelle police), Dashboard métier,
  Dashboard plateforme (AppBar blanche/héro, grille KPI).
- **Change :** première impression et écrans les plus vus.
- **Risque :** moyen (mise en page) — traiter écran par écran, vérifier fr/ar.

### Phase D — Finitions
- Harmoniser tailles d'icônes (échelle 18→32), espacements (rythme 4 pt), micro-animations
  légères (fade/scale existants, transitions de page douces).
- Passer les paddings asymétriques restants en `EdgeInsetsDirectional`.
- **Risque :** très faible.

---

## Décisions (validées le 2026-06-26)

1. **Palette : Option A — Indigo & Ambre** (primaire `#4F46E5`, accent `#F59E0B`).
2. **Police : Readex Pro** (latin + arabe, via `google_fonts`).
3. **Implémentation : en attente.** Le document est en cours de relecture/ajustement par
   le propriétaire avant toute Phase A. **Ne rien coder** tant que le feu vert n'est pas donné.
