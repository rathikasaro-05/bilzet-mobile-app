/// One supplier / vendor the shop buys stock from.
///
/// Immutable so Riverpod only rebuilds widgets whose supplier list changed.
/// All data is entered by the user at runtime (no preloaded sample data).
class Supplier {
  const Supplier({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    this.email,
    this.gstin,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String phone;
  final String address;
  final String? email;
  final String? gstin;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Short location line shown on supplier cards when an address is long.
  String get addressLine {
    final parts = address
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty);
    return parts.isEmpty ? address : parts.take(2).join(', ');
  }

  Supplier copyWith({
    String? id,
    String? name,
    String? phone,
    String? address,
    String? email,
    bool clearEmail = false,
    String? gstin,
    bool clearGstin = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Supplier(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      email: clearEmail ? null : (email ?? this.email),
      gstin: clearGstin ? null : (gstin ?? this.gstin),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
