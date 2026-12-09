class Item {
  final String name;
  final String location;
  final String date;
  final String status;
  final String contact;
  final String description;

  const Item(
    this.name,
    this.location,
    this.date,
    this.status,
    this.contact,
    this.description,
  );

  Item copyWith({
    String? name,
    String? location,
    String? date,
    String? status,
    String? contact,
    String? description,
  }) {
    return Item(
      name ?? this.name,
      location ?? this.location,
      date ?? this.date,
      status ?? this.status,
      contact ?? this.contact,
      description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'location': location,
      'date': date,
      'status': status,
      'contact': contact,
      'description': description,
    };
  }

  // Reconstruct Item object from a JSON Map
  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      json['name'] as String,
      json['location'] as String,
      json['date'] as String,
      json['status'] as String,
      json['contact'] as String,
      json['description'] as String,
    );
  }
}
