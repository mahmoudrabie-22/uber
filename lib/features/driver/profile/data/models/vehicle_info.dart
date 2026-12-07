/// The car a driver uses. Saved on `users/{uid}` under `vehicle`, and
/// copied onto a ride when the driver accepts it so the passenger sees
/// the right car.
class VehicleInfo {
  const VehicleInfo({
    this.make = '',
    this.model = '',
    this.colour = '',
    this.plate = '',
  });

  final String make;
  final String model;
  final String colour;
  final String plate;

  static const VehicleInfo empty = VehicleInfo();

  bool get isEmpty =>
      make.trim().isEmpty &&
      model.trim().isEmpty &&
      plate.trim().isEmpty &&
      colour.trim().isEmpty;

  /// "Toyota Corolla".
  String get title {
    final parts = [make.trim(), model.trim()]
        .where((part) => part.isNotEmpty)
        .toList();

    return parts.join(' ');
  }

  /// "Toyota Corolla · White · 4821 ABC", or "Car" when nothing is saved.
  String get display {
    final parts = [title, colour.trim(), plate.trim()]
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'Car';

    return parts.join(' · ');
  }

  bool get isComplete =>
      title.isNotEmpty && plate.trim().isNotEmpty;

  VehicleInfo copyWith({
    String? make,
    String? model,
    String? colour,
    String? plate,
  }) {
    return VehicleInfo(
      make: make ?? this.make,
      model: model ?? this.model,
      colour: colour ?? this.colour,
      plate: plate ?? this.plate,
    );
  }

  Map<String, dynamic> toMap() => {
    'make': make.trim(),
    'model': model.trim(),
    'colour': colour.trim(),
    'plate': plate.trim(),
  };

  /// Reads what is on the user document. Older accounts stored a plain
  /// string there, so that is still understood.
  factory VehicleInfo.fromValue(Object? value) {
    if (value is Map) {
      return VehicleInfo(
        make: value['make'] as String? ?? '',
        model: value['model'] as String? ?? '',
        colour: value['colour'] as String? ?? '',
        plate: value['plate'] as String? ?? '',
      );
    }

    if (value is String && value.trim().isNotEmpty) {
      return VehicleInfo(make: value.trim());
    }

    return empty;
  }
}
