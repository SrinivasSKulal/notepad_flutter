
# Note App Mk1

A simple Flutter-based note-taking application with color-coded notes, persistent storage using SQLite, and the ability to create, edit, and delete notes.
Inspired from [here](https://github.com/santhalakshminarayana/zehero-note)

## Features

* Create new notes with title, content, and color.
* Edit existing notes.
* Delete one or multiple notes.
* Notes are color-coded using a customizable palette.
* Persistent storage using **SQLite** via `sqflite`.
* Automatic title generation if left empty.

## Screenshots
![image](./screenshots/Screenshot_20251022_204114.png)
![image1](./screenshots/Screenshot_20251022_215742.png)
![image2](./screenshots/Screenshot_20251022_215800.png)



## Getting Started

### Prerequisites

* Flutter SDK installed ([Flutter setup guide](https://flutter.dev/docs/get-started/install))
* Android Studio, VS Code, or another editor
* Emulator or physical device for testing

### Installation

1. Clone the repository:

```bash
git clone <your-repo-url>
cd noteapp
```

2. Get dependencies:

```bash
flutter pub get
```

3. Run the app:

```bash
flutter run
```

### Usage

* Tap the **+** button to create a new note.
* Tap on a note to view or edit it.
* Long press on a note to select it for deletion.
* Use the **color palette** button to change a note’s color.
* Notes are automatically saved when navigating back.

## Project Structure

* `lib/models/` → Database and note model (`NotesDatabase`, `Note`).
* `lib/screens/` → UI screens (`Home`, `NotesEdit`).
* `lib/theme/` → Color palette configuration.
* `main.dart` → App entry point.

## Dependencies

* `sqflite` – SQLite database
* `path` – File path utilities
* `flutter` – Flutter SDK

