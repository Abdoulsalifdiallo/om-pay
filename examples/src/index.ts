import { User } from "./domain/transaction";
import { SessionManager } from "./patterns/singleton";
import { InMemoryTransactionRepository } from "./patterns/repository";
import { PaymentValidator, TransferValidator } from "./patterns/strategy";
import { WalletFacade } from "./patterns/facade";

const user: User = {
  id: "u1",
  firstName: "Birane",
  lastName: "Baila Wane",
  phone: "777669595",
  pinCode: "1234",
  balance: 125430,
};

console.log("=== SINGLETON ===");
const session = SessionManager.getInstance();
session.login(user);
console.log("Utilisateur connecté :", session.getCurrentUser()?.firstName);
console.log(
  "Toujours la même instance :",
  SessionManager.getInstance() === session
);

console.log("\n=== REPOSITORY + FACTORY + STRATEGY + OBSERVER + FACADE ===");
const repository = new InMemoryTransactionRepository();
const wallet = new WalletFacade(user, repository, {
  payment: new PaymentValidator(),
  transfer: new TransferValidator(user.phone),
});

wallet.balance.subscribe((balance) => console.log(`[Observer] Nouveau solde : ${balance} FCFA`));
wallet.history.subscribe((history) =>
  console.log(`[Observer] Historique (${history.length} opération(s))`)
);

console.log("\n--- Paiement marchand valide ---");
console.log(wallet.execute("payment", "123456", 5000));

console.log("\n--- Transfert vers soi-même (doit échouer, Strategy Transfer) ---");
console.log(wallet.execute("transfer", user.phone, 1000));

console.log("\n--- Transfert valide ---");
console.log(wallet.execute("transfer", "781534929", 10000));

console.log("\n--- Solde final et historique ---");
console.log("Solde :", wallet.balance.get());
console.log("Historique :", wallet.history.get());
