class AddressModel {
  final String id;
  final String userId;
  final String label;
  final String addressLine;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.userId,
    required this.label,
    required this.addressLine,
    this.isDefault = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'label': label,
      'address_line': addressLine,
      'is_default': isDefault ? 1 : 0,
    };
  }

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      label: map['label']?.toString() ?? 'Home',
      addressLine: map['address_line']?.toString() ?? '',
      isDefault: map['is_default'] == 1 || map['is_default'] == true,
    );
  }
}
