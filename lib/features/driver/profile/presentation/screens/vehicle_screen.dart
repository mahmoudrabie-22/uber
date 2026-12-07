import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:uber/core/theme/app_colors.dart';
import 'package:uber/core/theme/app_spacing.dart';
import 'package:uber/core/theme/app_typography.dart';
import 'package:uber/core/widgets/ui/app_button.dart';
import 'package:uber/core/widgets/ui/app_card.dart';
import 'package:uber/core/widgets/ui/app_top_bar.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_cubit.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_state.dart';
import 'package:uber/features/driver/profile/data/models/vehicle_info.dart';

/// The driver's car. Saved on his user document and copied onto every trip
/// he accepts, so the passenger sees the right car.
class VehicleScreen extends StatelessWidget {
  const VehicleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverProfileCubit, DriverProfileState>(
      listenWhen: (previous, current) =>
          current.saveError != null &&
          previous.saveError != current.saveError,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.saveError!)));
      },
      builder: (context, state) {
        return VehicleView(
          initial: state.profile?.vehicle ?? VehicleInfo.empty,
          isSaving: state.isSaving,
          onSave: (vehicle) async {
            final cubit = context.read<DriverProfileCubit>();

            final saved = await cubit.saveVehicle(vehicle);

            if (!context.mounted) return;

            if (saved) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('Your car is saved')),
                );

              Navigator.of(context).maybePop();
            }
          },
        );
      },
    );
  }
}

class VehicleView extends StatefulWidget {
  const VehicleView({
    super.key,
    required this.initial,
    required this.onSave,
    this.isSaving = false,
  });

  final VehicleInfo initial;
  final Future<void> Function(VehicleInfo vehicle) onSave;
  final bool isSaving;

  @override
  State<VehicleView> createState() => _VehicleViewState();
}

class _VehicleViewState extends State<VehicleView> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _make = TextEditingController(
    text: widget.initial.make,
  );
  late final TextEditingController _model = TextEditingController(
    text: widget.initial.model,
  );
  late final TextEditingController _colour = TextEditingController(
    text: widget.initial.colour,
  );
  late final TextEditingController _plate = TextEditingController(
    text: widget.initial.plate,
  );

  @override
  void dispose() {
    _make.dispose();
    _model.dispose();
    _colour.dispose();
    _plate.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    await widget.onSave(
      VehicleInfo(
        make: _make.text,
        model: _model.text,
        colour: _colour.text,
        plate: _plate.text,
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';

    return null;
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextCapitalization textCapitalization = TextCapitalization.words,
  }) {
    return TextFormField(
      controller: controller,
      validator: _required,
      textCapitalization: textCapitalization,
      style: AppTypography.body,
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar(title: 'Vehicle'),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.sm,
                    AppSpacing.screen,
                    AppSpacing.xxxl,
                  ),
                  children: [
                    Text(
                      'Your car is shown to the passenger when you accept a '
                      'trip, together with your name.',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      child: Column(
                        children: [
                          _field(
                            controller: _make,
                            label: 'Make',
                            hint: 'Toyota',
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _field(
                            controller: _model,
                            label: 'Model',
                            hint: 'Corolla',
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _field(
                            controller: _colour,
                            label: 'Colour',
                            hint: 'White',
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _field(
                            controller: _plate,
                            label: 'Plate number',
                            hint: '4821 ABC',
                            textCapitalization: TextCapitalization.characters,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(
                      label: 'Save car',
                      isLoading: widget.isSaving,
                      onPressed: widget.isSaving ? null : _save,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
