# Uber clone (Flutter)

A small Uber-like app with two roles, **passenger** and **driver**, sharing
one ride flow on Firebase.

## What works now

**Passenger**

- Location: GPS, place search (Geoapify), map picker, saved in Firestore.
- Destination: "Where to?" opens a search sheet or the map picker.
- Route: distance, ETA and a polyline on the map, with a fare estimate.
- Request: creates a `rides` document and listens to it live.
- Live status: looking for a driver, driver on the way, arriving, on trip,
  completed or cancelled. Driver card with name, car and phone once accepted.
- Cancel while the ride has not started.
- An open ride survives closing the app: it comes back on Home.

**Driver**

- Online / offline switch, written to `drivers/{uid}`.
- Position published from the GPS stream (throttled).
- Incoming requests arrive live; accept or decline.
- Status buttons: heading to pickup, arrived, complete the trip, cancel.

## Setup

### 1. Geoapify key

The key is no longer in the source. Pass it at build time:

```bash
flutter run --dart-define=GEOAPIFY_API_KEY=your_key_here
```

For a release build:

```bash
flutter build apk --release --dart-define=GEOAPIFY_API_KEY=your_key_here
```

A missing key throws a clear error on search and reverse geocoding. Routing
falls back to the public OSRM server, so a missing key still gives you a
distance and a route.

### 2. Firestore rules

`firestore.rules` is in the repo root and already wired in `firebase.json`.

```bash
firebase deploy --only firestore:rules
```

### 3. Android application id

`applicationId` is now `com.mahmoudrabie.uber` (it was `com.example.uber`).
Firebase only accepts the new id after you register it:

1. Firebase console -> project `uber-1ce35` -> Project settings.
2. Add app -> Android -> package name `com.mahmoudrabie.uber`.
3. Download the new `google-services.json` and replace
   `android/app/google-services.json`.

Until you do that the build fails with "No matching client found for package
name". If you want to keep testing first, set `applicationId` back to
`com.example.uber` in `android/app/build.gradle.kts`.

## Firestore data model

```
users/{uid}
  role: 'passenger' | 'driver'
  roleSelectionPending: bool
  currentLocation / selectedLocation / lastMapLocation: {latitude, longitude, address}

drivers/{uid}
  isOnline: bool
  location: {latitude, longitude, address}
  name, phone, vehicle
  updatedAt

rides/{rideId}
  passengerId, passengerName
  driverId, driverName, driverPhone, driverVehicle
  pickup, destination: {latitude, longitude, address}
  distanceMeters, durationSeconds, fare, currency
  status: requested | accepted | arriving | started | completed | cancelled
  createdAt, acceptedAt, startedAt, completedAt, cancelledAt, cancelledBy
```

## Testing the flow

You need two accounts on two devices (or one device and one emulator).

1. Device A: sign in as **passenger**, pick a location, tap "Where to?",
   choose a destination, wait for the route and the fare, tap **Request ride**.
2. Device B: sign in as **driver**, switch **online**. The request appears in
   the bottom panel with the passenger name, pickup, destination and fare.
3. Device B: **Accept**. Device A changes to "Driver is on the way" by itself
   and shows the driver card.
4. Device B: "Start heading to pickup" -> "I arrived at pickup" -> "Complete
   the trip". Device A follows every step live.
5. On the passenger device, **Cancel ride** works until the trip starts.

## Fare

`lib/features/ride/business_logic/fare/fare_calculator.dart` holds the rules:
base fare, price per km, price per minute, minimum fare. Change them there.

## Tests

```bash
flutter test
```

## Architecture

Feature first, Cubit + get_it, same as before. The ride domain is shared by
both roles:

```
lib/features/ride/
  data/models        ride_model, ride_place, route_info
  data/services      ride_service (Firestore), routing_service (Geoapify/OSRM)
  business_logic     repositories/ride_repository, fare/fare_calculator,
                     cubits/rider_ride, cubits/driver_ride
  presentation       screens/rider_ride_screen, widgets/*
```

`RiderRideCubit` is provided once per passenger session (in `RoleGate`), so
Home and the ride screen share the same live ride. `DriverRideCubit` does the
same for the driver screen.
