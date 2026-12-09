
# FindBack – Campus Lost & Found

## Project Overview

FindBack is a campus lost-and-found mobile application developed
using Flutter. It helps students report, search and manage lost
and found items within the university campus.

The application supports three item statuses: Lost, Found and
Returned. Reported items and user profile information are stored
locally using SharedPreferences, allowing data to remain available
after restarting the application.

## Course Information

- Course: CSCI 4311 – Mobile Application Development
- Section: 1
- Topic: 8 – Lost & Found
- Department: Computer Science
- Kulliyyah: Information and Communication Technology (KICT)
- University: International Islamic University Malaysia (IIUM)

## How to Run

### Prerequisites

- Flutter SDK
- Android emulator or physical Android device
- Visual Studio Code or Android Studio
- Git

### Run Instructions

1. Clone the repository:

   ```bash
   git clone https://github.com/hyklfaiq/findback.git
   ```

2. Navigate to the project directory:

   ```bash
   cd findback
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Start an Android emulator or connect a physical device.

5. Run the application:

   ```bash
   flutter run
   ```

## Application Screens

| Screen | Description |
|--------|-------------|
| Items | Displays reported items, search, status filters and statistics. |
| Item Details | Displays item information and supports editing, status changes, deletion and copying contact information. |
| Add/Edit Item | Provides a validated form for reporting and updating items. |
| Profile | Allows users to view and edit their personal information with local persistence. |
| About | Displays application information and development team members. |

## Features Checklist

### Core Features

- [x] **C1 – Four screens minimum:** Five screens, including
  Items, Item Details, Add/Edit Item, Profile and About,
  connected using Navigator and bottom navigation.

- [x] **C2 – Model class:** Item model with six fields:
  name, location, date, status, contact and description.
  A list of Item objects is maintained in application state.

- [x] **C3 – Full CRUD:** Create, read, update and delete
  reported items, including a delete confirmation dialog.

- [x] **C4 – Data persistence:** Reported items are saved
  locally using SharedPreferences and JSON serialization,
  allowing data to remain available after application restart.

- [x] **C5 – Search and filter:** Search by item name or
  location and filter by All, Lost, Found or Returned.

- [x] **C6 – Form validation:** Validation for item name,
  location and contact information when reporting or
  editing an item.

- [x] **C7 – Reusable custom widget:** StatusBadge widget
  reused across the Items, Item Details and About screens.

### Selected Extensions

- [x] **E3 – Stats Card:** Display the number of Lost,
  Found and Returned items, updated dynamically.

- [x] **E4 – Swipe to Delete + Undo SnackBar:** Allow users
  to swipe to delete an item and restore it using the Undo
  action in a SnackBar.

- [x] **E6 – Copy Item Details to Clipboard:** Allow users
  to copy complete item details, including name, location,
  date, status, description and contact information.
  Users can also copy contact information separately.

### Topic-Specific Feature

- [x] **Item status management:** Support status transitions
  from Lost to Found and Found to Returned, with confirmation
  dialogs and persistent status updates.

### Additional Features

- [x] Editable user profile with local persistence.
- [x] Profile input validation for name, matric number,
  email and contact number.
- [x] Item status timeline.
- [x] Item deletion with reason and Undo functionality.
- [x] Loading and error handling for item storage.
- [x] About screen with application and team information.

## Data Persistence

FindBack uses SharedPreferences to store application data
locally on the user's device.

The ItemStorage service handles saving and loading reported
items through JSON serialization and deserialization.

The following operations are persisted:

- Adding new items.
- Editing existing items.
- Changing item statuses.
- Deleting items.
- Restoring deleted items using Undo.
- Updating user profile information.

The application uses local storage and does not require a
backend server or online database. Data is not synchronized
between different devices.

## Project Structure

```text
lib/
├── data/
│   └── items.dart
├── models/
│   └── item.dart
├── screens/
│   ├── about_screen.dart
│   ├── item_detail_screen.dart
│   ├── items_screen.dart
│   ├── profile_screen.dart
│   └── report_screen.dart
├── services/
│   └── item_storage.dart
├── widgets/
│   └── status_badge.dart
├── main.dart
└── shell_screen.dart
```

## Team Members and Contributions

| Member | Matric No. | Contributions |
|--------|------------|---------------|
| Muhammad Hannan bin Rozlan | 2319717 | ItemStorage using SharedPreferences, JSON serialization and deserialization, CRUD and Undo persistence integration, Profile screen with editing, validation and local persistence, About screen, E6 full item details clipboard copy, merge conflict resolution, integration testing and README documentation. |
| Muhammad Haikal Faiq bin Hairulhuda | 2318463 | Git repository, Item model and sample data, bottom navigation shell, Navigator routes, Items screen, search functionality, status filter chips, E3 Stats Card. |
| Muhammad Harith Syafi bin Jasmi | 2313387 | Item Details screen, status transitions and confirmation dialogs, deletion with confirmation, status timeline, StatusBadge custom widget, E6 Copy Contact. |
| Muhammad Mirza Aqashah bin Abdul Razak | 2319639 | Add/Edit Item form, form validation, date picker, status dropdown, E4 Swipe to Delete and Undo SnackBar. |

## Technologies Used

- Flutter – Mobile application framework.
- Dart – Programming language.
- Material Design – User interface components.
- SharedPreferences – Local data persistence.
- JSON – Item serialization and deserialization.
- Git and GitHub – Version control and collaboration.

## Version

Version 1.0 – Built with Flutter
