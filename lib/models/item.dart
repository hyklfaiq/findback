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
}
