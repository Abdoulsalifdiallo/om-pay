# OM Pay — Clone fonctionnel Orange Money (Examen de Rattrapage L3 S2)

Application mobile-first reproduisant les écrans clés d'Orange Money : connexion par numéro
de téléphone, vérification par code secret (PIN), tableau de bord (paiement / transfert +
historique), et profil / paramètres.

Le projet est livré en **deux implémentations** de la même spécification fonctionnelle :

- **Angular** (standalone components, signals, SCSS) — branche [`angular`](../../tree/angular)
- **Flutter** (Provider, Material 3) — branche [`flutter`](../../tree/flutter)

Les design patterns appliqués dans les deux applications sont documentés et illustrés
séparément dans la branche [`design-pattern`](../../tree/design-pattern).

## Stratégie Git

Un seul dépôt, trois branches indépendantes (chaque branche contient un livrable complet
à sa racine, pas de dossier partagé) :

| Branche          | Contenu                                                              |
|------------------|-----------------------------------------------------------------------|
| `main`           | Ce README + la spécification fonctionnelle commune (`SPEC.md`)       |
| `design-pattern` | Documentation et exemples de code des design patterns utilisés       |
| `angular`        | Application Angular complète                                         |
| `flutter`        | Application Flutter complète                                         |

Voir [`SPEC.md`](./SPEC.md) pour la spécification fonctionnelle détaillée (écrans, flux,
modèle de données, thème) commune aux deux implémentations.

## Contenu de cette branche (`design-pattern`)

Cette branche documente et illustre, indépendamment des frameworks Angular/Flutter, les
design patterns appliqués dans les deux implémentations de OM Pay :

- [`docs/DESIGN_PATTERNS.md`](./docs/DESIGN_PATTERNS.md) — pour chaque pattern : le
  problème résolu, la solution retenue, et l'endroit exact où il est implémenté dans
  chacune des deux applications (chemin de fichier précis).
- [`examples/`](./examples) — mini-projet Node/TypeScript **exécutable**, indépendant de
  tout framework, qui implémente les 6 patterns appliqués au domaine métier de OM Pay
  (transfert d'argent). Voir [`examples/README.md`](./examples/README.md) pour l'exécuter.

## Auteur

Projet réalisé dans le cadre de l'examen de rattrapage L3 S2.
