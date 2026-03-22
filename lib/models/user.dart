class Geo {
  final String lat;
  final String lng;

  const Geo({
    required this.lat,
    required this.lng,
  });

  factory Geo.fromJson(Map<String, dynamic> json) {
    return Geo(
      lat: (json['lat'] ?? '').toString(),
      lng: (json['lng'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lng': lng,
    };
  }

  Geo copyWith({
    String? lat,
    String? lng,
  }) {
    return Geo(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
    );
  }
}

class Address {
  final String street;
  final String suite;
  final String city;
  final String zipcode;
  final Geo geo;

  const Address({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
    required this.geo,
  });

  factory Address.empty() {
    return const Address(
      street: '',
      suite: '',
      city: '',
      zipcode: '',
      geo: Geo(lat: '0', lng: '0'),
    );
  }

  factory Address.fromJson(Map<String, dynamic>? json) {
    if (json == null) return Address.empty();

    return Address(
      street: (json['street'] ?? '').toString(),
      suite: (json['suite'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      zipcode: (json['zipcode'] ?? '').toString(),
      geo: Geo.fromJson(json['geo'] as Map<String, dynamic>? ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'suite': suite,
      'city': city,
      'zipcode': zipcode,
      'geo': geo.toJson(),
    };
  }

  Address copyWith({
    String? street,
    String? suite,
    String? city,
    String? zipcode,
    Geo? geo,
  }) {
    return Address(
      street: street ?? this.street,
      suite: suite ?? this.suite,
      city: city ?? this.city,
      zipcode: zipcode ?? this.zipcode,
      geo: geo ?? this.geo,
    );
  }
}

class Company {
  final String name;
  final String catchPhrase;
  final String bs;

  const Company({
    required this.name,
    required this.catchPhrase,
    required this.bs,
  });

  factory Company.empty() {
    return const Company(
      name: '',
      catchPhrase: '',
      bs: '',
    );
  }

  factory Company.fromJson(Map<String, dynamic>? json) {
    if (json == null) return Company.empty();

    return Company(
      name: (json['name'] ?? '').toString(),
      catchPhrase: (json['catchPhrase'] ?? '').toString(),
      bs: (json['bs'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'catchPhrase': catchPhrase,
      'bs': bs,
    };
  }

  Company copyWith({
    String? name,
    String? catchPhrase,
    String? bs,
  }) {
    return Company(
      name: name ?? this.name,
      catchPhrase: catchPhrase ?? this.catchPhrase,
      bs: bs ?? this.bs,
    );
  }
}

class User {
  final int? id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String website;
  final Address address;
  final Company company;

  const User({
    this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.website,
    required this.address,
    required this.company,
  });

  factory User.empty() {
    return User(
      id: null,
      name: '',
      username: '',
      email: '',
      phone: '',
      website: '',
      address: Address.empty(),
      company: Company.empty(),
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int?,
      name: (json['name'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      website: (json['website'] ?? '').toString(),
      address: Address.fromJson(json['address'] as Map<String, dynamic>?),
      company: Company.fromJson(json['company'] as Map<String, dynamic>?),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'name': name,
      'username': username,
      'email': email,
      'phone': phone,
      'website': website,
      'address': address.toJson(),
      'company': company.toJson(),
    };

    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  User copyWith({
    int? id,
    bool keepNullId = false,
    String? name,
    String? username,
    String? email,
    String? phone,
    String? website,
    Address? address,
    Company? company,
  }) {
    return User(
      id: keepNullId ? id : (id ?? this.id),
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      website: website ?? this.website,
      address: address ?? this.address,
      company: company ?? this.company,
    );
  }
}
