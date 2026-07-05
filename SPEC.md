# Spécification fonctionnelle — OM Pay

Cette spécification est la référence commune pour les implémentations Angular et Flutter.
Toute divergence doit être documentée dans le README de la branche concernée.

## 1. Écrans

### 1.1 Connexion (`/login`)
- Logo "OM Pay" (icône vectorielle maison, pas d'asset externe) + carrousel de 3 slides
  (titre + description) avec indicateurs à points : "Transférer de l'argent",
  "Payer vos factures", "Payer un marchand".
- Carte du bas : titre "Bienvenue sur OM Pay !", sous-titre, sélecteur d'indicatif pays
  (liste fixe : Sénégal +221 par défaut, Côte d'Ivoire +225, Mali +223) + champ numéro.
- Bouton "Se connecter" (orange, plein) :
  - Validation : numéro sénégalais = 9 chiffres commençant par 7.
  - Simule l'envoi d'un SMS (toast "Code envoyé par SMS") puis navigue vers `/pin`
    après un court délai (~600 ms).
- Pied de page : copyright.

### 1.2 Vérification PIN (`/pin`)
- Fond sombre, logo, message : « SMS d'authentification vérifié ! Veuillez saisir votre
  code secret Orange Money ! ».
- 4 indicateurs ronds (vides → remplis au fur et à mesure de la saisie).
- Clavier numérique **personnalisé et mélangé aléatoirement à chaque affichage**
  (protection anti-regard, comportement réel d'Orange Money) : 10 chiffres + bouton
  effacer (⌫) + bouton valider (✔, visible seulement quand 4 chiffres saisis).
- Bouton "Fermer" : annule et retourne à `/login`.
- Code secret mocké : `1234` (constante `MOCK_PIN`, clairement documentée comme donnée
  de démo, jamais en clair côté "production").
- 3 tentatives maximum : au-delà, message d'erreur puis retour forcé à `/login`.
- Succès : crée une session persistée puis navigue vers `/home`.

### 1.3 Accueil (`/home`, protégé)
- En-tête clair : icône menu (☰ → ouvre `/profile`), "Bonjour {Prénom}", icône QR
  (→ ouvre une modale avec un QR code généré à partir du numéro de l'utilisateur).
- Solde masqué par défaut : `••••••• FCFA` + icône œil pour afficher/masquer
  (préférence non persistée, réinitialisée à chaque lancement pour la confidentialité).
- Carte sombre "opération" :
  - Onglets segmentés **Payer** / **Transférer**.
  - Icône scanner (visible seulement si le réglage "Scanner" est activé dans le profil) :
    ouvre une modale de simulation de scan qui pré-remplit le champ code marchand.
  - Champ 1 : "Code marchand" (Payer, numérique 4–8 chiffres) ou "Numéro du bénéficiaire"
    (Transférer, 9 chiffres commençant par 7, différent du numéro de l'utilisateur).
  - Champ 2 : "Montant" (numérique, > 0, ≤ solde courant).
  - Bouton "Valider" : exécute l'opération (voir §3), affiche un message de succès/erreur,
    vide le formulaire.
- Bannière "Pour toute autre opération → Accéder à Max it" : hors périmètre de l'examen,
  affiche un message "Fonctionnalité non disponible dans cette démo" au clic (choix de
  scope assumé, pas de fonctionnalité factice non finie).
- Section "Historique" avec icône de rafraîchissement (recharge la liste avec un léger
  délai simulé) : liste triée du plus récent au plus ancien, chaque ligne affiche icône,
  libellé ("Transfert d'argent" / "Paiement marchand"), numéro/code, montant (`- X CFA`),
  date (`JJ/MM HH:mm`).

### 1.4 Profil / Paramètres (`/profile`, protégé)
- Avatar (icône par défaut), nom complet, numéro de téléphone.
- "Sombre" (toggle) : bascule réelle du thème clair/sombre, persistée.
- "Scanner" (toggle) : active/désactive l'icône scanner sur `/home`, persistée.
- "Français" (sélecteur FR/EN) : bascule effective des libellés de l'interface via un
  dictionnaire i18n minimal, persistée.
- "Se déconnecter" : demande confirmation, efface la session, retourne à `/login`.
- Pied de page : "OM PAY Version — 1.0.0".

## 2. Modèle de données (mock, en mémoire + stockage local)

```
User {
  id: string
  firstName: string        // "Birane"
  lastName: string         // "Baila Wane"
  phone: string            // "777669595"
  countryCode: string      // "+221"
  pinCode: string          // "1234" (mock)
  balance: number          // FCFA, ex. 125430
}

Transaction {
  id: string
  type: "transfer" | "payment"
  counterparty: string     // numéro ou code marchand
  amount: number           // toujours positif, affiché en débit
  createdAt: string        // ISO 8601
}
```

Données de départ (seed) : utilisateur Birane Baila Wane / 777669595 / solde 125 430 FCFA,
avec 3 transactions historiques pré-remplies (2 transferts, 1 paiement).

## 3. Règles métier

- **Payer** : code marchand requis (4–8 chiffres) + montant valide → débite le solde,
  crée une transaction `type: "payment"`.
- **Transférer** : numéro bénéficiaire requis (format sénégalais, ≠ numéro utilisateur)
  + montant valide → débite le solde, crée une transaction `type: "transfer"`.
- Montant invalide ou > solde → message d'erreur, aucune écriture.
- Persistance : session, thème, langue, réglage scanner et historique des transactions
  survivent au redémarrage de l'app (localStorage côté Angular, SharedPreferences côté
  Flutter).

## 4. Thème (design tokens communs)

| Token             | Valeur     | Usage                              |
|-------------------|------------|-------------------------------------|
| `om-orange`       | `#FF7900`  | Couleur de marque, boutons primaires|
| `om-orange-dark`  | `#E86A00`  | États pressés/hover                |
| `om-bg-dark`      | `#121214`  | Fond mode sombre                   |
| `om-surface-dark` | `#1E1E22`  | Cartes en mode sombre              |
| `om-bg-light`     | `#F5F5F7`  | Fond mode clair                    |
| `om-surface-light`| `#FFFFFF`  | Cartes en mode clair               |
| `om-danger`       | `#FF3B30`  | Erreurs, montants débités          |
| `om-success`      | `#2ECC71`  | Confirmations                      |

## 5. Design patterns à appliquer (détaillés sur la branche `design-pattern`)

| Pattern    | Rôle dans l'app                                                          |
|------------|---------------------------------------------------------------------------|
| Singleton  | Service de session (`AuthService` / `AuthController`), source unique de vérité de l'utilisateur connecté |
| Repository | Abstraction de l'accès aux données (`UserRepository`, `TransactionRepository`) — implémentation locale, remplaçable par une API réelle |
| Factory    | `TransactionFactory` : construit une transaction correctement typée/labellisée selon Payer vs Transférer |
| Strategy   | Validation de l'opération : une stratégie différente pour Payer vs Transférer, interchangeable |
| Observer   | Réactivité de l'UI aux changements d'état (Signals/RxJS en Angular, ChangeNotifier/Provider en Flutter) |
| Facade     | `WalletService`/`WalletFacade` : API simplifiée (`pay()`, `transfer()`, `refreshHistory()`) consommée par l'écran d'accueil, masquant l'orchestration interne |

## 6. Hors périmètre (assumé, documenté)

- Pas de vrai backend / API réseau : toutes les données sont mockées localement.
- Pas de scan caméra réel (simulation UI uniquement).
- Pas d'envoi de vrai SMS.
- QR code : généré localement à partir du numéro (bibliothèque légère), pas de lecture
  caméra réelle.
