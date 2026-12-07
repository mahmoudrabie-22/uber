import 'package:flutter/material.dart';
import 'package:uber/features/passenger/map/presentation/widgets/confirmation_button.dart';

class ScrollBottomSheet extends StatelessWidget {
  const ScrollBottomSheet({
    super.key,
    required this.isLoadingAddress,
    required this.selectedAddress,
    required this.isSavingLocation,
    required this.confirmLocation,
  });

  final bool isLoadingAddress;
  final String selectedAddress;
  final bool isSavingLocation;
  final void Function()? confirmLocation;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.30,
      minChildSize: 0.20,
      maxChildSize: 0.65,
      builder: (context, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xff161616),
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: SingleChildScrollView(
            controller: controller,
            padding: const EdgeInsets.all(20),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sheet Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Title
                  const Center(
                    child: Text(
                      'Set Your Location',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Selected Address
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.white),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isLoadingAddress
                              ? 'Getting address...'
                              : selectedAddress,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Confirm Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ConfirmationButton(
                      isSavingLocation: isSavingLocation,
                      confirmLocation: confirmLocation,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
