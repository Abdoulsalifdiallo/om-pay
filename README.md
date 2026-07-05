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

## Lancer le projet Angular

Prérequis : Node.js 20+ et npm. Depuis la racine de cette branche (`angular`) :

```bash
npm install       # installe les dépendances (déjà fait si node_modules existe)
npm start         # ou: ng serve — lance l'app en dev sur http://localhost:4200
npm run build     # ou: ng build — build de production dans dist/om-pay
```

### Identifiants de démonstration

Toutes les données sont mockées en local (pas de backend) :

- Numéro de téléphone : `777669595` (indicatif `+221`)
- Code secret (PIN) : `1234`

## Auteur

Projet réalisé dans le cadre de l'examen de rattrapage L3 S2.
