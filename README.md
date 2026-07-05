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

## Lancer le projet Flutter

Cette branche (`flutter`) contient l'implémentation Flutter complète à sa racine.
Seule la cible **web (Chrome)** est garantie de fonctionner sur toutes les machines
de correction ; le code `lib/` reste multiplateforme (Android/iOS/desktop) mais n'a
été vérifié qu'via le build web dans cet environnement.

```bash
flutter pub get
flutter run -d chrome
flutter build web
```

`flutter analyze` doit rester sans avertissement évitable et `flutter build web`
doit réussir avant tout commit.

### Identifiants de démonstration

Toutes les données sont mockées localement (pas de backend) :

- Téléphone : `777669595` (indicatif Sénégal `+221`)
- Code PIN : `1234`

## Auteur

Projet réalisé dans le cadre de l'examen de rattrapage L3 S2.
