# Exemples exécutables — Design Patterns OM Pay

Mini-projet Node/TypeScript indépendant de tout framework, qui implémente les 6 design
patterns utilisés dans les applications Angular et Flutter, appliqués au domaine métier
de OM Pay (transfert d'argent / paiement marchand).

Voir [`../docs/DESIGN_PATTERNS.md`](../docs/DESIGN_PATTERNS.md) pour l'explication
détaillée de chaque pattern et son équivalent exact dans chaque application.

## Lancer la démonstration

```bash
cd examples
npm install
npm run demo
```

Le script [`src/index.ts`](./src/index.ts) exécute un scénario complet (connexion,
paiement valide, transfert refusé car vers soi-même, transfert valide) et affiche dans
la console l'effet de chaque pattern.

## Structure

```
src/
  domain/transaction.ts   // modèles partagés (User, Transaction)
  patterns/
    singleton.ts          // SessionManager
    repository.ts         // TransactionRepository
    factory.ts             // TransactionFactory
    strategy.ts             // OperationValidator (Payment/Transfer)
    observer.ts             // Observable
    facade.ts               // WalletFacade
  index.ts                 // scénario de démonstration
```
