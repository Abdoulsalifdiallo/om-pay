# Design Patterns appliqués dans OM Pay

Ce document explique les 6 design patterns utilisés dans les implémentations Angular et
Flutter de OM Pay : le problème qu'ils résolvent dans le contexte de l'application, la
solution retenue, et l'emplacement exact de leur implémentation dans chaque branche.
Des versions exécutables, indépendantes de tout framework, se trouvent dans
[`../examples`](../examples).

---

## 1. Singleton

**Problème.** L'état de session (utilisateur connecté, token, etc.) doit être unique et
partagé par toute l'application. Plusieurs instances divergentes casseraient la
cohérence de l'authentification (un écran croirait l'utilisateur connecté, un autre non).

**Solution.** Une seule instance du service de session, créée une fois et réutilisée
partout.

| Implémentation | Fichier | Mécanisme |
|---|---|---|
| Angular | `src/app/core/auth/auth.service.ts` | `@Injectable({ providedIn: 'root' })` — Angular DI garantit l'instance unique |
| Flutter | `lib/core/auth/auth_controller.dart` | Instance unique créée dans `main.dart` et fournie à la racine via `ChangeNotifierProvider` |
| Exemple isolé | `examples/src/patterns/singleton.ts` | `SessionManager.getInstance()` classique |

---

## 2. Repository

**Problème.** Les écrans ne doivent pas savoir *où* ni *comment* sont stockées les
données (utilisateur, transactions) : aujourd'hui en local (démo), potentiellement une
API REST demain. Coupler l'UI au mécanisme de stockage rendrait toute évolution coûteuse.

**Solution.** Une interface de dépôt (`findAll`, `save`, ...) avec une implémentation
locale actuelle, substituable sans toucher au code appelant.

| Implémentation | Fichier | Mécanisme |
|---|---|---|
| Angular | `src/app/core/data/user.repository.ts`, `transaction.repository.ts` | Implémentation locale persistée via `StorageService` (localStorage) |
| Flutter | `lib/core/data/user_repository.dart`, `transaction_repository.dart` | Implémentation locale persistée via `StorageService` (SharedPreferences) |
| Exemple isolé | `examples/src/patterns/repository.ts` | `TransactionRepository` + `InMemoryTransactionRepository` |

---

## 3. Factory

**Problème.** Construire une transaction correctement typée et labellisée ("Paiement
marchand" vs "Transfert d'argent") dépend de l'opération choisie. Sans point de
construction unique, cette logique se disperserait dans chaque écran appelant.

**Solution.** Une fabrique dédiée qui centralise la règle de construction.

| Implémentation | Fichier | Mécanisme |
|---|---|---|
| Angular | `src/app/core/wallet/transaction-factory.ts` | `TransactionFactory.create(type, ...)` |
| Flutter | `lib/core/wallet/transaction_factory.dart` | `TransactionFactory.create(type, ...)` |
| Exemple isolé | `examples/src/patterns/factory.ts` | idem |

---

## 4. Strategy

**Problème.** Valider une opération "Payer" (code marchand 4-8 chiffres) ou
"Transférer" (numéro sénégalais valide, différent du numéro de l'utilisateur) suit des
règles différentes. On veut pouvoir les échanger selon l'onglet actif sans `if/else` sur
le type dans l'écran.

**Solution.** Une interface `OperationValidator` commune, avec une implémentation
concrète par opération, sélectionnée dynamiquement.

| Implémentation | Fichier | Mécanisme |
|---|---|---|
| Angular | `src/app/core/wallet/validators/operation-validator.ts`, `payment-validator.ts`, `transfer-validator.ts` | Interface + 2 implémentations, injectées selon l'onglet actif |
| Flutter | `lib/core/wallet/validators/operation_validator.dart`, `payment_validator.dart`, `transfer_validator.dart` | idem |
| Exemple isolé | `examples/src/patterns/strategy.ts` | `PaymentValidator` / `TransferValidator` |

---

## 5. Observer

**Problème.** Quand le solde ou l'historique changent, tous les écrans qui les
affichent doivent réagir automatiquement, sans coupler le code métier à l'UI qui
l'observe.

**Solution.** Le code métier expose un état observable ; l'UI s'y abonne et se
re-rend automatiquement à chaque changement.

| Implémentation | Fichier | Mécanisme |
|---|---|---|
| Angular | `src/app/core/wallet/wallet.service.ts` | `Signals` (`signal`, `computed`) exposés en lecture seule, consommés dans les templates |
| Flutter | `lib/core/wallet/wallet_controller.dart` | `ChangeNotifier`, consommé via `Consumer` / `context.watch` (`Provider`) |
| Exemple isolé | `examples/src/patterns/observer.ts` | `Observable<T>` minimal, indépendant de tout framework |

---

## 6. Facade

**Problème.** Exécuter une opération (Payer/Transférer) implique de coordonner
plusieurs briques : validation (Strategy), création (Factory), persistance
(Repository), notification des écrans (Observer). L'écran ne doit pas orchestrer
tout cela lui-même.

**Solution.** Un service unique expose une API simple (`pay()`, `transfer()`,
`refreshHistory()`) qui masque l'orchestration interne.

| Implémentation | Fichier | Mécanisme |
|---|---|---|
| Angular | `src/app/core/wallet/wallet.service.ts` | `WalletService` — façade consommée par `home.ts` |
| Flutter | `lib/core/wallet/wallet_controller.dart` | `WalletController` — façade consommée par `home_screen.dart` |
| Exemple isolé | `examples/src/patterns/facade.ts` | `WalletFacade` |

---

## Pourquoi ces patterns et pas d'autres

Le choix a été guidé par les besoins réels de l'application plutôt que par
l'exhaustivité : chaque pattern retenu résout un problème concret rencontré en
construisant OM Pay (état partagé, accès aux données découplé, construction
d'objets typés, règles de validation interchangeables, réactivité UI, orchestration
métier). Aucun pattern n'a été ajouté "pour la démonstration" sans usage réel dans le
code.
