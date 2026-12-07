import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:uber/features/driver/home/business_logic/cubits/driver_map/driver_map_cubit.dart';
import 'package:uber/features/driver/home/business_logic/repos/driver_map_repo.dart';
import 'package:uber/features/driver/home/data/driver_map_service.dart';
import 'package:uber/features/passenger/home/data/services/location_service.dart';
import 'package:uber/features/passenger/home/business_logic/location/location_cubit.dart';
import 'package:uber/features/passenger/map/business_logic/cubits/map_cubit/map_cubit.dart';
import 'package:uber/features/passenger/map/business_logic/repos/map_repository.dart';
import 'package:uber/features/passenger/map/data/services/map_service.dart';
import 'package:uber/features/driver/home/business_logic/repos/driver_presence_repo.dart';
import 'package:uber/features/driver/home/data/services/driver_presence_service.dart';
import 'package:uber/features/driver/home/business_logic/cubits/busy_areas/busy_areas_cubit.dart';
import 'package:uber/features/driver/profile/business_logic/cubits/driver_profile/driver_profile_cubit.dart';
import 'package:uber/features/driver/profile/data/driver_profile_service.dart';
import 'package:uber/features/ride/business_logic/cubits/driver_ride/driver_ride_cubit.dart';
import 'package:uber/features/ride/business_logic/cubits/rider_ride/rider_ride_cubit.dart';
import 'package:uber/features/ride/business_logic/repositories/ride_repository.dart';
import 'package:uber/features/ride/data/services/ride_service.dart';
import 'package:uber/features/ride/data/services/routing_service.dart';
import 'package:uber/features/role/business_logic/cubits/role_cubit/role_cubit.dart';
import 'package:uber/features/role/business_logic/repos/role_repository.dart';
import 'package:uber/features/role/data/services/role_service.dart';
import 'package:uber/features/signup/business_logic/repositories/email_auth_repository.dart';

import 'package:uber/features/signup/business_logic/repositories/get_countries_repository.dart';
import 'package:uber/features/signup/business_logic/repositories/google_auth_repository.dart';
import 'package:uber/features/signup/data/services/email_auth_service.dart';

import 'package:uber/features/signup/data/services/get_countries_web_services.dart';
import 'package:uber/features/signup/data/services/google_auth_service.dart';
import 'package:uber/features/signup/data/services/phone_auth_service.dart';
import 'package:uber/features/passenger/home/business_logic/repositories/location_service_repo.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  getIt.registerSingleton<GetCountriesWebServices>(GetCountriesWebServices());

  getIt.registerLazySingleton<GetCountriesRepository>(
    () => GetCountriesRepository(webServices: getIt<GetCountriesWebServices>()),
  );

  getIt.registerLazySingleton<PhoneAuthService>(
    () => PhoneAuthService(firebaseAuth: FirebaseAuth.instance),
  );

  getIt.registerLazySingleton<GoogleAuthService>(() => GoogleAuthService());

  getIt.registerLazySingleton<GoogleAuthRepository>(
    () => GoogleAuthRepository(googleAuthService: getIt<GoogleAuthService>()),
  );
  getIt.registerLazySingleton<EmailAuthService>(
    () => EmailAuthService(firebaseAuth: FirebaseAuth.instance),
  );
  getIt.registerLazySingleton<EmailAuthRepository>(
    () => EmailAuthRepository(emailAuthService: getIt<EmailAuthService>()),
  );

  // Location Service
  getIt.registerLazySingleton<LocationService>(
    () => LocationService(
      firestore: FirebaseFirestore.instance,
      auth: FirebaseAuth.instance,
    ),
  );

  // Location Repository
  getIt.registerLazySingleton<LocationServiceRepo>(
    () => LocationServiceRepo(locationService: getIt<LocationService>()),
  );

  // Location Cubit
  getIt.registerFactory<LocationCubit>(
    () => LocationCubit(locationServiceRepo: getIt<LocationServiceRepo>()),
  );

  getIt.registerLazySingleton<MapService>(
    () => MapService(locationServiceRepo: getIt<LocationServiceRepo>()),
  );
  getIt.registerLazySingleton<MapRepository>(
    () => MapRepository(mapService: getIt<MapService>()),
  );
  getIt.registerFactory<MapCubit>(
    () => MapCubit(mapRepository: getIt<MapRepository>()),
  );

  // Role Service
  getIt.registerLazySingleton<RoleService>(
    () => RoleService(
      firestore: FirebaseFirestore.instance,
      auth: FirebaseAuth.instance,
    ),
  );

  // Role Repository
  getIt.registerLazySingleton<RoleRepository>(
    () => RoleRepository(roleService: getIt<RoleService>()),
  );

  // Role Cubit
  getIt.registerFactory<RoleCubit>(
    () => RoleCubit(roleRepository: getIt<RoleRepository>()),
  );

  getIt.registerLazySingleton<DriverMapService>(() => DriverMapService());

  getIt.registerLazySingleton<DriverMapRepo>(
    () => DriverMapRepo(driverMapService: getIt<DriverMapService>()),
  );

  getIt.registerFactory<DriverMapCubit>(
    () => DriverMapCubit(repository: getIt<DriverMapRepo>()),
  );

  // Rides: one service, one repository, used by both roles.
  getIt.registerLazySingleton<RideService>(
    () => RideService(
      firestore: FirebaseFirestore.instance,
      auth: FirebaseAuth.instance,
    ),
  );

  getIt.registerLazySingleton<RoutingService>(() => RoutingService());

  getIt.registerLazySingleton<RideRepository>(
    () => RideRepository(
      rideService: getIt<RideService>(),
      routingService: getIt<RoutingService>(),
    ),
  );

  // Passenger side of a ride
  getIt.registerFactory<RiderRideCubit>(
    () => RiderRideCubit(rideRepository: getIt<RideRepository>()),
  );

  // Driver presence and driver side of a ride
  getIt.registerLazySingleton<DriverPresenceService>(
    () => DriverPresenceService(
      firestore: FirebaseFirestore.instance,
      auth: FirebaseAuth.instance,
    ),
  );

  getIt.registerLazySingleton<DriverPresenceRepo>(
    () => DriverPresenceRepo(presenceService: getIt<DriverPresenceService>()),
  );

  // Driver profile: name, contact details and the car.
  getIt.registerLazySingleton<DriverProfileService>(
    () => DriverProfileService(
      firestore: FirebaseFirestore.instance,
      auth: FirebaseAuth.instance,
    ),
  );

  getIt.registerFactory<DriverProfileCubit>(
    () => DriverProfileCubit(profileService: getIt<DriverProfileService>()),
  );

  // Where the open requests are, grouped by area.
  getIt.registerFactory<BusyAreasCubit>(
    () => BusyAreasCubit(rideRepository: getIt<RideRepository>()),
  );

  getIt.registerFactory<DriverRideCubit>(
    () => DriverRideCubit(
      rideRepository: getIt<RideRepository>(),
      presenceRepo: getIt<DriverPresenceRepo>(),
    ),
  );
}
