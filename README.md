# CRUD_API_Bloc
# Home Kitchen Recipe Book

Home Kitchen Recipe Book is a Flutter-based Recipe Manager application developed for Assignment 2.

The project demonstrates full CRUD (Create, Read, Update, Delete) functionality using:

- **Flutter BLoC** for state management
- **Dio** for network communication
- **Equatable** for state comparison
- **Material 3** for modern UI design

The application follows a clean architecture structure and includes recipe management, bookmarking, loading states, and error handling.

---

## Features

### Recipe Management
- View all recipes
- Add new recipes
- Edit existing recipes
- Delete recipes

### Search and Filter
- Search recipes by name
- Filter recipes by category

### Saved Recipes
- Save favorite recipes
- View saved recipes on a dedicated page

### Profile Page
- User profile information
- Recipe statistics

### Error Handling
- Retry button for failed requests
- User-friendly error messages

### Loading States
- Loading placeholders while fetching data

---

## Technologies Used

- Flutter
- flutter_bloc
- Dio
- Equatable
- Material 3

---

## Project Structure

```text
lib/
│
├── core/
│   ├── constants/
│   │   └── api_constants.dart
│   │
│   └── network/
│       └── dio_client.dart
│
└── features/
        ├── data/
        │   ├── datasources/
        │   ├── models/
        │   └── repositories/
        │
        └── presentation/
            ├── bloc/
            └── screens/
```

---

## CRUD Implementation

### Create
Users can add new recipes through the Add Recipe form.

### Read
Recipes are fetched from the API when the app loads.

### Update
Existing recipes can be edited and updated instantly in the UI.

### Delete
Recipes can be removed from the list.

---

## State Management Flow

UI  
→ Bloc Event  
→ RecipeBloc  
→ Repository  
→ Remote Data Source  
→ Dio API Request  
→ New State  
→ UI Update

---

## API Used

This project uses:

**DummyJSON Recipes API**

https://dummyjson.com/recipes

---

## Running the Project

### Install dependencies

```bash
flutter pub get
```

### Run static analysis

```bash
flutter analyze
```

### Run the application

```bash
flutter run
```

---

## Screenshots

### Splash Screen
<img src="assets/images/splash.png" width="300"/>

### Home Screen
<img src="assets/images/home.png" width="300"/>

### Add Recipe Screen
<img src="assets/images/add_recipe.png" width="300"/>

### Edit Recipe Screen
<img src="assets/images/edit_recipe.png" width="300"/>

### Detail Screen
<img src="assets/images/detail.png" width="300"/>

### Saved Screen
<img src="assets/images/saved.png" width="300"/>

### Profile Screen
<img src="assets/images/profile.png" width="300"/>

### delete screen
<img src="assets/images/delete.png" width="300"/>

---

## Assignment Requirements Checklist

- [x] Flutter application
- [x] CRUD operations
- [x] BLoC state management
- [x] Dio package for network requests
- [x] Clean project structure
- [x] Error handling
- [x] Loading states
- [x] README with screenshots

---

## Notes

The application includes local state synchronization for newly created recipes to ensure immediate UI updates even when working with mock API limitations.