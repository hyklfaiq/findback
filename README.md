
# FindBack – Campus Lost & Found

## Project Overview

FindBack is a campus lost-and-found mobile application developed
using Flutter. It helps students report, search and manage lost
and found items within the university campus.

The application supports three item statuses: Lost, Found and
Returned.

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

## Features Checklist

### Core Features

- [x] **C1 – Four screens minimum:** Items list, item details,
  add/edit form and About screen, connected using Navigator
  and bottom navigation.

- [x] **C2 – Model class:** Item model with at least five
  fields, with a list of Item objects held in state.

- [ ] **C3 – Full CRUD:** Create, read, update and delete
  reported items, including a delete confirmation dialog.

- [ ] **C4 – Data persistence:** Reported items remain
  available after restarting the application.

- [x] **C5 – Search and filter:** Search by item name or
  location and filter by All, Lost, Found or Returned.

- [ ] **C6 – Form validation:** At least two validation
  rules for item reporting and editing.

- [x] **C7 – Reusable custom widget:** StatusBadge widget
  reused across the Items, Item Details and About screens.

### Selected Extensions

- [ ] **E3 – Stats Card:** Display statistics for reported
  items based on their status.

- [ ] **E4 – Swipe to Delete + Undo SnackBar:** Allow users
  to swipe to delete an item and undo the deletion.

- [x] **E6 – Copy Item Details to Clipboard:** Allow users
  to copy item contact information to the clipboard.

### Topic-Specific Feature

- [ ] Item status management: Lost, Found and Returned,
  with status transition functionality.

## Team Members and Contributions

|                   Member               | Matric No. | Contributions |
|----------------------------------------|------------|---------------|
| Muhammad Hannan bin Rozlan             | 2319717    | ItemStorage (shared_preferences), Profile, About screen, README |
| Muhammad Haikal Faiq bin Hairulhuda    | 2318463    | Git repo, Item model and data sample, bottom-nav shell + Navigator routes, List screen, search-as-you-type, status                                                           filter chips (All / Lost / Found / Returned), E3 Stats card |
| Muhammad Harith Syafi bin Jasmi        | 2313387    | Detail screen, Change status flow + confirm, delete with confirm dialog, StatusBadge custom widget, E6 Copy contact |
| Muhammad Mirza Aqashah bin Abdul Razak | 2319639    |Add/Edit form screen, 3 validators, date picker, status dropdown, E4 Swipe to delete + Undo |

## Technologies Used

- Flutter
- Dart
- Material Design
- Git and GitHub

## Version

Version 1.0 – Built with Flutter
