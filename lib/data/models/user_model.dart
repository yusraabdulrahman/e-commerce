class UserName {
  final String firstname;
  final String lastname;

  const UserName({required this.firstname, required this.lastname});

  factory UserName.fromJson(Map<String, dynamic> json) {
    return UserName(
      firstname: json['firstname'] as String? ?? '',
      lastname: json['lastname'] as String? ?? '',
    );
  }

  String get fullName => '$firstname $lastname'.trim();
}

class UserAddress {
  final String city;
  final String street;
  final String number;
  final String zipcode;

  const UserAddress({
    required this.city,
    required this.street,
    required this.number,
    required this.zipcode,
  });

  factory UserAddress.fromJson(Map<String, dynamic> json) {
    return UserAddress(
      city: json['city'] as String? ?? '',
      street: json['street'] as String? ?? '',
      number: '${json['number'] ?? ''}',
      zipcode: json['zipcode'] as String? ?? '',
    );
  }

  String get formatted {
    final parts = [
      street,
      number,
      city,
      zipcode,
    ].where((p) => p.trim().isNotEmpty).join(', ');
    return parts.isEmpty ? 'No address on file' : parts;
  }
}

class UserModel {
  final int id;
  final String email;
  final String username;
  final UserName name;
  final UserAddress? address;
  final String phone;

  const UserModel({
    required this.id,
    required this.email,
    required this.username,
    required this.name,
    required this.phone,
    this.address,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num).toInt(),
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
      name: json['name'] != null
          ? UserName.fromJson(json['name'] as Map<String, dynamic>)
          : const UserName(firstname: '', lastname: ''),
      address: json['address'] != null
          ? UserAddress.fromJson(json['address'] as Map<String, dynamic>)
          : null,
      phone: json['phone'] as String? ?? '',
    );
  }
}
