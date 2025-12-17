// ═══════════════════════════════════════════════════════════════════════════
// MODÈLE UTILISATEUR
// ═══════════════════════════════════════════════════════════════════════════
//
// Classe pour représenter un utilisateur avec ses informations personnelles
// ═══════════════════════════════════════════════════════════════════════════

class User {
  final String id;                    // Identifiant unique de l'utilisateur
  final String username;              // Nom d'utilisateur
  final String email;                 // Email
  final String password;              // Mot de passe (hashé dans une vraie app)
  final String dateOfBirth;           // Date de naissance (YYYY-MM-DD)
  final String gender;                // Genre (M/F)
  final String name;                  // Nom complet
  final String age;                   // Âge
  final String phone;                 // Numéro de téléphone
  final String address;               // Adresse
  final String city;                  // Ville
  final String postalCode;            // Code postal
  final DateTime createdAt;           // Date de création du compte

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    required this.dateOfBirth,
    required this.gender,
    this.name = 'Patient',
    this.age = '0',
    this.phone = '',
    this.address = '',
    this.city = '',
    this.postalCode = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convertir l'objet en Map pour le stockage JSON
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'name': name,
      'age': age,
      'phone': phone,
      'address': address,
      'city': city,
      'postalCode': postalCode,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Créer un objet depuis une Map
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      dateOfBirth: map['dateOfBirth'] ?? '',
      gender: map['gender'] ?? '',
      name: map['name'] ?? 'Patient',
      age: map['age'] ?? '0',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      postalCode: map['postalCode'] ?? '',
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : null,
    );
  }

  // Créer une copie avec modifications
  User copyWith({
    String? id,
    String? username,
    String? email,
    String? password,
    String? dateOfBirth,
    String? gender,
    String? name,
    String? age,
    String? phone,
    String? address,
    String? city,
    String? postalCode,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      name: name ?? this.name,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
