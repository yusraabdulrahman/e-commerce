class UserName {
  final String firstname;
  final String lastname;

  UserName({required this.firstname, required this.lastname});

  Map<String, dynamic> toJson() {
    return {'firstname': firstname, 'lastname': lastname};
  }
}

class UserAddress {
  final String city;
  final String street;
  final int number;
  final String zipcode;

  UserAddress({
    required this.city,
    required this.street,
    required this.number,
    required this.zipcode,
  });

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'street': street,
      'number': number,
      'zipcode': zipcode,
    };
  }
}

class UserModel {
  final int id;
  final String email;
  final String username;
  final UserName? name;
  final UserAddress? address;
  final String phone;

  UserModel({
    required this.id,
    required this.email,
    required this.username,
    this.name,
    this.address,
    required this.phone,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'name': name?.toJson(),
      'address': address?.toJson(),
      'phone': phone,
    };
  }
}
