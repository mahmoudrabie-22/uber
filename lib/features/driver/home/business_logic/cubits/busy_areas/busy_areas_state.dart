import 'package:uber/features/driver/home/business_logic/models/busy_area.dart';

class BusyAreasState {
  const BusyAreasState({
    this.isLoading = true,
    this.areas = const [],
    this.errorMessage,
  });

  final bool isLoading;
  final List<BusyArea> areas;
  final String? errorMessage;

  bool get isEmpty => areas.isEmpty;

  BusyAreasState copyWith({
    bool? isLoading,
    List<BusyArea>? areas,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BusyAreasState(
      isLoading: isLoading ?? this.isLoading,
      areas: areas ?? this.areas,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
