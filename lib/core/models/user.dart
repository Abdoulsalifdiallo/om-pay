/// Code secret de démonstration utilisé par [AuthController] pour valider le PIN.
/// Documenté ici en clair car il s'agit d'une donnée mock : aucune vraie
/// authentification ni backend n'est impliqué dans ce projet pédagogique.
const String mockPin = '1234';

class User {
  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.countryCode,
    required this.pinCode,
    required this.balance,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String phone;
  final String countryCode;
  final String pinCode;
  final double balance;

  String get fullName => '$firstName $lastName';

  User copyWith({double? balance}) {
    return User(
      id: id,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      countryCode: countryCode,
      pinCode: pinCode,
      balance: balance ?? this.balance,
    );
  }
}
