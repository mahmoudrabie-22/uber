import 'package:flutter/material.dart';
import 'package:uber/features/passenger/home/presentation/widgets/item_for_you.dart';

class ItemsForYou extends StatelessWidget {
  const ItemsForYou({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ItemForYou(
          imagePath: 'assets/animation/personal_character.json',
          title: 'Seniors',
        ),
        ItemForYou(
          imagePath: 'assets/animation/calendar.json',
          title: 'Reserve',
        ),
        ItemForYou(
          imagePath: 'assets/animation/car_for_you.json',
          title: 'Ride',
        ),
      ],
    );
  }
}

