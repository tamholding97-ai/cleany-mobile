# Cleany - Student Document Management App

A Flutter application designed for students to manage documents, printing services, and academic resources.

## Features

### Book Details Screen
The book details screen provides a comprehensive view of individual materials/books with the following features:

#### User Interface
- **Header Navigation**: Back button and screen title
- **Book Cover Display**: Large book cover image with rating badge overlay
- **Pagination Indicators**: Visual dots showing image gallery navigation
- **Book Information**: Title, category, and order statistics
- **About Section**: Detailed description of the book content
- **Author Information**: Author card with avatar, name, and rating
- **Reviews Section**: Placeholder for user reviews
- **Action Buttons**: Preview and Print Now buttons with pricing

#### Visual Design
- **Dark Theme**: Consistent with app's teal-green color scheme
- **Card-based Layout**: Clean, modern card design for information sections
- **Rating Display**: Star ratings and numerical scores
- **Responsive Design**: Adapts to different screen sizes
- **Shadow Effects**: Subtle shadows for depth and visual hierarchy

#### Technical Implementation
- **Static UI**: Pure UI implementation without business logic
- **MaterialModel Integration**: Uses existing material data structure
- **Custom Components**: Utilizes shared UI components from the app
- **Navigation Ready**: Prepared for integration with app navigation
- **Null Safety**: Handles potential null values gracefully

### Material Search Screen
The material search screen provides a comprehensive interface for searching academic materials with the following features:

#### User Interface
- **Search Bar**: Real-time search with debounced input for optimal performance
- **Material Grid**: Masonry grid layout displaying materials with images, ratings, and download counts
- **Results Counter**: Shows number of search results found
- **Empty State**: User-friendly message when no materials are found

#### Search Functionality
- **Real-time Search**: Search materials by title or author name
- **Debounced Input**: Prevents excessive API calls during typing
- **Clear Search**: Easy reset functionality to show all materials
- **Case-insensitive**: Search works regardless of text case

#### Material Display
- **Material Cards**: Each material displays:
  - Cover image with status badge
  - Title and author information
  - Star rating and download count
  - Price information
  - Download button with snackbar feedback
- **Responsive Grid**: Adapts to different screen sizes
- **Status Indicators**: Color-coded badges for different material types

#### Technical Implementation
- **State Management**: Uses Riverpod for reactive state management
- **Search Manager**: Dedicated MaterialSearchManager for search logic
- **Dummy Data**: Integrated with existing dummyMaterials for testing
- **Error Handling**: Graceful handling of empty search results
- **Performance**: Optimized with debounced search and efficient filtering

### Doctor Overview Dashboard
The doctor overview dashboard provides a comprehensive analytics interface for doctors to monitor their teaching materials and student engagement with the following features:

#### User Interface
- **Dashboard Header**: Welcome message and screen title
- **Overview Statistics**: Four key metric cards displaying:
  - Total Materials uploaded
  - Total Downloads across all materials
  - Total Students accessing materials
  - Average Rating received
- **Recent Materials Section**: List of recently uploaded materials with download counts and ratings
- **Recent Activity Feed**: Real-time activity notifications showing student interactions

#### Statistics Cards
- **Total Materials Card**: Shows count of uploaded educational materials with document icon
- **Total Downloads Card**: Displays cumulative download count with download icon
- **Total Students Card**: Shows number of students accessing materials with people icon
- **Average Rating Card**: Displays average rating score with star icon
- **Color-coded Icons**: Each card has distinct colored icons for visual distinction

#### Recent Materials Display
- **Material Cards**: Each material shows:
  - Document icon with colored background
  - Material title (truncated if too long)
  - Download count with "Downloads" label
  - Star rating display
- **Responsive Layout**: Cards adapt to different screen sizes
- **Limited Display**: Shows only the 2 most recent materials

#### Activity Feed
- **Activity Cards**: Each activity shows:
  - Activity type icon (download, rating, etc.)
  - Descriptive message about the activity
  - Timestamp information
- **Activity Types**: Supports different activity types with appropriate icons
- **Limited Display**: Shows only the 3 most recent activities

#### Technical Implementation
- **Role-based Access**: Automatically displays for users with "doctor" role
- **Dummy Data Integration**: Uses comprehensive dummy data for testing and demonstration
- **Responsive Design**: Adapts to different screen sizes using Flutter ScreenUtil
- **State Management**: Uses Riverpod for reactive state management
- **Modular Components**: Separate widgets for statistics, materials, and activities
- **Consistent Styling**: Follows app's teal-green color scheme and design patterns

### Upload Material Screen
The upload material screen provides a structured submission form for doctors to add new study materials.

#### User Interface
- **Title Field**: Rounded text field mirroring the provided green card design
- **Type Selector**: Dropdown sourced from `MaterialStatus` options
- **Faculty Selector**: Dropdown fed by the supplies module’s faculty provider with loading placeholder
- **Course & Description Inputs**: Multi-field layout built on `CustomTextField`
- **Document Upload Placeholder**: Card summarizing supported formats (PDF, DOC, DOCX, XLS, PPT)
- **Publish Button**: Full-width call-to-action matching the mock-up

#### Technical Implementation
- **Form Group**: Implemented with `reactive_forms` to manage validation and data capture
- **Reusable Widgets**: Leverages shared `CustomTextField` and button components for consistency
- **Data Source**: Faculties fetched via `fetchAllFacultiesProvider`, defaulting to dummy data when necessary
- **Feedback**: Uses `Get.snackbar` as a stub until backend integration is in place
- **Navigation**: Exposed as the third root tab for doctor users (Upload) while other roles retain Print

### Print Screen
The print screen provides a comprehensive document printing interface with the following features:

#### User Interface
- **ScaffoldSliversBackGround**: Uses a custom background with teal-green gradient and wave-like decorative elements
- **User Greeting Section**: Displays user avatar, welcome message, and notification/support icons
- **Upload Document Section**: Large tap-to-upload card supporting PDF, DOC, DOCX, XLS, and PPT files
- **Print Settings Section**: Comprehensive print configuration options
- **Active Orders Section**: List of current printing orders with tracking functionality

#### Print Settings
- **Copies Control**: Increment/decrement buttons for setting number of copies
- **Paper Type Selection**: Toggle between A4, A3, and Letter paper sizes
- **Color Printing**: Toggle switch for color vs black & white printing
- **Double-Sided Printing**: Toggle switch for duplex printing
- **Print Now Button**: Executes the printing process with current settings

#### Order Management
- **Order Tracking**: View active printing orders with status indicators
- **Order Details**: Display book names, authors, and printing status
- **Track Button**: Navigate to detailed order tracking

#### Technical Implementation
- **State Management**: Uses StatefulWidget for local state management
- **Responsive Design**: Adapts to different screen sizes using Flutter's responsive design principles
- **Custom Components**: Utilizes reusable UI components from the shared widgets library
- **Navigation Integration**: Integrated with the main app navigation system

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
