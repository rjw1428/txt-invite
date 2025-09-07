class Location {
  final String? address;
  final String? displayLabel;

  Location({
    this.address,
    this.displayLabel,
  });

  Location copyWith({
    String? address,
    String? displayLabel,
  }) {
    return Location(
      address: address ?? this.address,
      displayLabel: displayLabel ?? this.displayLabel,
    );
  }

  factory Location.fromMap(Map<String, dynamic> map) {
    return Location(
      address: map['address'],
      displayLabel: map['displayLabel'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'address': address,
      'displayLabel': displayLabel,
    };
  }
}
