# Vadodara Bus Buddy (Bus Beep)

Vadodara Bus Buddy (working title: Bus Beep) is a city-bus companion app made for daily commuters in Vadodara (Baroda), Gujarat.

If you travel around Vadodara by city bus, you probably know the usual frustrations: waiting at a stop without knowing when the next bus will actually arrive, trying to look up a location when people call it by different names ("Baroda Station", "BRC", or in Gujarati), having no idea if an AC or non-AC bus is already packed, and keeping track of paper tickets or monthly passes.

This app brings those pieces together in one place. You can search across 50 Vadodara neighbourhoods using English names, Gujarati script, or common local aliases, check upcoming buses with realistic arrival times, watch a bus move along its street route on a map, see the crowd level and seat layout before boarding, generate a QR ticket once you get on, or apply for a digital pass.

## How the app works

The interface is split into four tabs: Home, Track, Tickets, and Profile.

- **Finding a bus:** In the Track tab, you pick a start and end area (or tap one of the popular route pairs), choose whether you're leaving right now or later, and get a list of matching routes. You can filter the results by AC, Non-AC, available seats, or crowd level.
- **Live map and bus view:** Tapping any bus opens an OpenStreetMap view showing the route polyline (what the bus has already covered vs. what's left) and a rotating marker moving along the road. Below the map, a stop timeline ticks off passed stops, and a top-down seat layout shows free, occupied, women-reserved, and accessible/senior seats. Seats are view-only so you can check how crowded a bus is before it arrives, since city buses don't take seat bookings.
- **Tickets and passes:** Once you're on board, you can grab a scannable QR ticket tied to that specific bus and route. Regular commuters can also go through a 5-step pass application for 30, 45, 60, or 90-day passes, including a 50% student concession option with college ID verification.
- **Home dashboard:** Keeps your active pass countdown, nearby stops with buses due soon, quick action shortcuts, an onboard ride card, and a color-coded monthly calendar of your ticket and pass trips.

## Data and technical details

Because live GPS feeds aren't publicly available for all city buses in Vadodara, the app combines real local transit data with a time-based simulation so bus locations and ETAs still behave naturally offline.

### What data is inside
The static transit datasets are generated using `scripts/generate_data.py` (with a fixed random seed so the fleet stays consistent) and saved as Dart files inside `lib/data/`:

- 50 Vadodara destinations (`destinations_data.dart`), including Vadodara Railway Station, Sayajigunj ST Depot, Alkapuri, Akota, Manjalpur, Makarpura, Fatehgunj, Karelibaug, Gotri, Gorwa, Parul University, Vadodara Airport, and SSG Hospital, mapped to real latitude/longitude coordinates (`22.23°N` to `22.46°N`, `73.10°E` to `73.38°E`) along with Gujarati names and commuter aliases.
- 43 bidirectional city routes and 53 popular origin-destination pairs (`routes_data.dart`, `popular_pairs_data.dart`) modeled after the VMC / Vinayak City Bus / VTCOS network, with stop sequences, travel times, and road polylines.
- 155 fleet buses (`fleet_data.dart`) carrying Vadodara RTO plates (`GJ-06-...`), split between AC Electric (28 seats) and Non-AC CNG/City (32 seats) layouts, along with generated local driver and conductor names.
- A starter history seed (`mock_history_seed.dart`) that loads a few sample trips, a completed ticket, and a pass on first launch so the calendar isn't empty.

Stop dwell times (20 to 60 seconds) and small per-session delays (-1 to +6 minutes) are factored in so arrival gaps look natural (for example `3 min`, `9 min`, `14 min`, `23 min`) instead of repeating every 5 minutes on the dot. Bus plates, drivers, and occupancy stay consistent across search results, detail screens, and tickets.

### Technical stack
The app is built with **Flutter** and **Dart**, using `provider` (`AppState` in `lib/providers/app_state.dart`) to broadcast live 1-second updates and ticket/pass changes across screens.

Bus tracking runs through `SimulationEngine` (`lib/services/simulation_engine.dart`) behind an `IBusDataSource` interface (`lib/services/bus_data_source.dart`). Instead of resetting buses from zero on startup, it computes each bus's position, heading angle, passed stops, and ETA from your device's India Standard Time, route timetable offsets, and a session seed. If you close the app and open it again a few hours later, the buses will be wherever they should be at that time of day. Under **Profile -> Simulation & Hours**, there's also an *Always-on* toggle if you want buses running 24/7 for late-night testing; turning it off restricts service to normal hours (5:45 AM to 11:00 PM).

For the rest of the stack, `flutter_map` and `latlong2` handle OpenStreetMap tile rendering and route polylines, `qr_flutter` generates QR codes for tickets and passes, `intl` handles date/time formatting, and `shared_preferences` (`StorageService`) saves your profile, tickets, passes, notifications, and trip history locally as JSON.

## Color scheme and visual design

Most transit screens end up either cluttered or hard to read outdoors in sunlight, so this app uses a bright, warm daytime palette with solid colors, 24px rounded cards, pill-shaped buttons, and the **Nunito** font (loaded via `google_fonts`). There are no gradients, neon accents, or dark-mode dashboards anywhere in the app.

Here is the palette used in `lib/core/constants/colors.dart`:
- Warm cream canvas (`#FFF7E6`), off-cream containers (`#F9F1E2`), and white cards (`#FFFFFF`) with light borders (`#EDE3D2`).
- Sunshine yellow (`#FFCC33`) for main buttons and highlights, deep warm brown-black (`#2B2118`) for primary text, and warm grey (`#8A7F73`) for secondary text.
- Soft terracotta (`#E8603C`) for active route lines and alerts, plus sky blue (`#8EC5E8`) for info tags.
- Fresh green (`#7BC67E`) for available seats, active tickets, and ticket-trip days on the calendar.
- Soft rose (`#F4A6B8`) for women-reserved seats, lavender-blue (`#9CC3E6`) for accessible/senior seats, warm taupe (`#CFC3B5`) for occupied seats, and coral (`#FF8A65`) on the calendar when both a pass and ticket were used on the same day.

On top of the palette, the cards and headers include custom-painted cartoon city buses, an animated bus mascot with four expressions (*Happy*, *Waiting*, *Sleepy*, and *Celebrating*), and a drawn mini transit map on the home screen with clouds, trees, and the Vishwamitri river curve.

## How to Run

### Requirements
- Flutter SDK (Channel stable >= 3.22.0)
- Dart SDK >= 3.4.0
- Android Studio / Android SDK (for Android build) or Chrome / Edge (for Web / Desktop preview)

### Run the App
```bash
# Get dependencies
flutter pub get

# Run on connected device or Chrome
flutter run

# Run on Chrome directly
flutter run -d chrome
```
