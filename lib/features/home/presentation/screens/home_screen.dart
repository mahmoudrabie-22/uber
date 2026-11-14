import 'package:flutter/material.dart';
import 'package:uber/core/constants/colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LocationCubit, LocationState>(
      listener: (context, state) {
        if (state is LocationError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        print('Location State: $state');
        if (state is LocationLoading) {
          return ListView(
            children: [
              CustomAppBar(
                onTap: () {
                  context.read<LocationCubit>().getCurrentLocation();
                },
              ),
              SizedBox(height: 16),
              SkeletonWidget(),
              SizedBox(height: 16),
              Image.asset('assets/images/uber_logo.png', width: 10, height: 25),
              SizedBox(height: 16),
              CustomSearchWidget(),
              SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'For you',
                      style: TextStyle(
                        color: myGrayFont,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: myDarkGray,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Icon(Icons.arrow_forward, color: myGrayFont),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Row(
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
              ),
            ],
          );
        } else if (state is LocationSuccess) {
          return ListView(
            children: [
              SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Current Location',
                      style: TextStyle(color: myGrayFont, fontSize: 14),
                    ),
                    SizedBox(width: 8),
                    Transform.rotate(
                      angle:
                          math.pi / 180 * 270, // Rotate the icon by 270 degrees
                      child: Icon(
                        Icons.arrow_back_ios,
                        color: myGrayFont,
                        size: 16,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.notifications, color: myGrayFont, size: 16),
                    Text(
                      'Inbox',
                      style: TextStyle(color: myGrayFont, fontSize: 14),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Image.asset('assets/images/uber_logo.png', width: 10, height: 25),
              SizedBox(height: 16),
              CustomSearchWidget(),
              SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'For you',
                      style: TextStyle(
                        color: myGrayFont,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: myDarkGray,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Icon(Icons.arrow_forward, color: myGrayFont),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Row(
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
              ),
            ],
          );
        } else if (state is LocationError) {
          print('Location State: ${state.message}');
          return Center(child: Text('Error occurred'));
        } else {
          return ListView(
            children: [
              CustomAppBar(
                onTap: () {
                  context.read<LocationCubit>().saveUserLocation();
                },
              ),
              SizedBox(height: 16),
              SkeletonWidget(),
              SizedBox(height: 16),
              Image.asset('assets/images/uber_logo.png', width: 10, height: 25),
              SizedBox(height: 16),
              CustomSearchWidget(),
              SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'For you',
                      style: TextStyle(
                        color: myGrayFont,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: myDarkGray,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Icon(Icons.arrow_forward, color: myGrayFont),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Row(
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
              ),
            ],
          );
        }
      },
    );
  }
}

class ItemForYou extends StatelessWidget {
  const ItemForYou({super.key, required this.imagePath, required this.title});
  final String imagePath;
  final String title;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: myDarkGray,
            borderRadius: BorderRadius.circular(999),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Lottie.asset(
              imagePath,
              width: 48,
              height: 48,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
