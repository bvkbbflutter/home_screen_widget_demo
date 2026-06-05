# home_screen_widget_demo

## 📸 Screenshots

![Home Screen](assets/screenshots/flutter_home_screen_widget.png)

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


# Flutter Home Screen Widget Counter App Documentation

## Project Overview

This project demonstrates a **Flutter + Android Home Screen Widget** integration using the `home_widget` package.

The application provides:

* Counter synchronization between Flutter App and Android Widget
* Widget button click handling
* Native Android widget updates using Kotlin
* Shared storage between Flutter and Android
* Automatic UI synchronization
* Background widget interactions
* App lifecycle handling

Source Code Reference: 

---

# Architecture

```text
┌────────────────────┐
│   Flutter App      │
└─────────┬──────────┘
          │
          ▼
 HomeWidget Storage
 (SharedPreferences)
          ▲
          │
┌─────────┴──────────┐
│ Android Widget     │
│ (Kotlin Native)    │
└────────────────────┘
```

Data Flow:

```text
Flutter App
    ↓
saveWidgetData()
    ↓
SharedPreferences
    ↓
Widget Reads Data
    ↓
Widget Displays Count

Widget Button Click
    ↓
BroadcastReceiver
    ↓
Native Kotlin
    ↓
SharedPreferences Update
    ↓
Widget Refresh
    ↓
Flutter Reloads on Resume
```

---

# Project Structure

```text
lib/
 └── main.dart

android/
 └── app/
      ├── src/main/
      │    ├── AndroidManifest.xml
      │    ├── kotlin/
      │    │     ├── MainActivity.kt
      │    │     └── MyHomeWidget.kt
      │    ├── res/
      │    │     ├── layout/
      │    │     │     └── my_home_widget.xml
      │    │     ├── drawable/
      │    │     │     ├── widget_background.xml
      │    │     │     └── button_background.xml
      │    │     ├── values/
      │    │     │     └── ids.xml
      │    │     └── xml/
      │    │           └── my_home_widget_info.xml
      │
      └── build.gradle
```

---

# Dependencies

## pubspec.yaml

```yaml
dependencies:
  flutter:
    sdk: flutter

  home_widget: latest_version
```

Purpose:

* Communication between Flutter and Android Widget
* Shared storage access
* Widget updates

---

# Android Manifest Configuration

## Location

```text
android/app/src/main/AndroidManifest.xml
```

### Widget Receiver Registration

```xml
<receiver
    android:name=".MyHomeWidget"
    android:exported="true">

    <intent-filter>
        <action android:name="android.appwidget.action.APPWIDGET_UPDATE"/>
        <action android:name="INCREMENT_FROM_WIDGET"/>
    </intent-filter>

    <meta-data
        android:name="android.appwidget.provider"
        android:resource="@xml/my_home_widget_info"/>
</receiver>
```

Purpose:

Registers Android widget provider and custom increment action.

Source: 

---

# MainActivity.kt

## Location

```text
android/app/src/main/kotlin/com/example/home_screen_widget_demo/MainActivity.kt
```

---

## Purpose

Acts as bridge between Flutter and Android using MethodChannel.

---

### Channel Definition

```kotlin
private val CHANNEL =
    "com.example.widget/method_channel"
```

Used for Flutter ↔ Native communication.

---

### Method Channel

```kotlin
MethodChannel(
    flutterEngine.dartExecutor.binaryMessenger,
    CHANNEL
)
```

Handles requests from Flutter.

---

### Supported Method

```kotlin
updateWidgetData
```

Receives:

```json
{
   "key": "...",
   "value": "..."
}
```

Source: 

---

# Flutter Application

## Location

```text
lib/main.dart
```

Source: 

---

# Background Callback

```dart
@pragma('vm:entry-point')
Future<void> backgroundCallback(Uri? data)
```

Purpose:

Handles widget clicks when app is closed/background.

Process:

1. Reads stored counter
2. Increments value
3. Saves value
4. Updates widget

```dart
HomeWidget.registerInteractivityCallback(
    backgroundCallback
);
```

---

# Global State

```dart
final ValueNotifier<int> counterNotifier =
    ValueNotifier<int>(0);
```

Purpose:

Reactive counter updates.

Advantages:

* Lightweight
* No Provider required
* Automatic UI refresh

---

# MyApp Widget

## Responsibilities

### 1. App Lifecycle Observer

```dart
with WidgetsBindingObserver
```

Used for:

```dart
didChangeAppLifecycleState()
```

Reloads latest widget data whenever app resumes.

---

### 2. Setup Method Channel

```dart
_setupMethodChannel()
```

Listens for:

```dart
incrementCounter
```

from Android.

---

### 3. Setup HomeWidget

```dart
_setupHomeWidget()
```

Configures:

```dart
HomeWidget.setAppGroupId(
   'group.homeScreenApp'
);
```

and click listener.

---

### 4. Load Initial Counter

```dart
_loadInitialCounter()
```

Reads:

```dart
text_from_flutter_app
```

from shared storage.

---

# Counter Synchronization Logic

Storage Key:

```dart
text_from_flutter_app
```

Stored Value Example:

```text
Count = 12
```

---

# Increment From Widget

Method:

```dart
_incrementCounterFromWidget()
```

Steps:

```text
Read Latest Value
      ↓
Increment
      ↓
Save
      ↓
Update Widget
      ↓
Update UI
      ↓
Show Snackbar
```

---

# MyHomePage

## Responsibilities

### Increment Counter

```dart
_incrementFromApp()
```

Flow:

```text
Button Click
      ↓
Counter++
      ↓
SaveWidgetData()
      ↓
UpdateWidget()
```

---

### Reload Widget Data

```dart
_reloadFromWidget()
```

Force synchronization from widget storage.

---

# ValueListenableBuilder

```dart
ValueListenableBuilder<int>(
  valueListenable: counterNotifier
)
```

Purpose:

Automatically rebuild UI when counter changes.

---

# Android Widget Provider

## Location

```text
android/app/src/main/kotlin/com/example/home_screen_widget_demo/MyHomeWidget.kt
```

Source: 

---

# MyHomeWidget Class

Extends:

```kotlin
AppWidgetProvider
```

---

## onUpdate()

```kotlin
override fun onUpdate(...)
```

Called by Android whenever widget needs refresh.

Updates every widget instance.

---

## onReceive()

```kotlin
override fun onReceive(...)
```

Receives:

```text
INCREMENT_FROM_WIDGET
```

action.

---

# Native Counter Increment

Function:

```kotlin
incrementCounterNatively()
```

Purpose:

Update counter without launching Flutter Engine.

---

### Steps

#### Read Existing Value

```kotlin
HomeWidgetPlugin.getData(context)
```

---

#### Parse Counter

```kotlin
Count = 5
```

becomes:

```kotlin
5
```

---

#### Increment

```kotlin
val newCount = currentCount + 1
```

---

#### Save

```kotlin
prefs.edit()
     .putString(...)
     .apply()
```

---

#### Refresh Widget

```kotlin
updateAppWidget(...)
```

---

# Widget UI Update

Function:

```kotlin
updateAppWidget(...)
```

Responsibilities:

### Read Data

```kotlin
HomeWidgetPlugin.getData(context)
```

### Update Text

```kotlin
views.setTextViewText(...)
```

### Attach Button Action

```kotlin
setOnClickPendingIntent(...)
```

### Refresh Widget

```kotlin
appWidgetManager.updateAppWidget(...)
```

---

# Widget Layout XML

## Location

```text
android/app/src/main/res/layout/my_home_widget.xml
```

Source: 

---

## Structure

```text
RelativeLayout
│
├── Title
├── Counter Display
└── Increment Button
```

---

### Title Text

```xml
<TextView
    android:id="@+id/title_text"/>
```

Displays:

```text
Counter Widget
```

---

### Counter Text

```xml
<TextView
    android:id="@+id/text_id"/>
```

Displays:

```text
Count = X
```

---

### Increment Button

```xml
<Button
    android:id="@+id/increment_button"/>
```

Sends:

```text
INCREMENT_FROM_WIDGET
```

broadcast.

---

# Drawable Resources

## Widget Background

Location:

```text
res/drawable/widget_background.xml
```

Purpose:

Blue gradient widget background.

Source: 

---

## Button Background

Location:

```text
res/drawable/button_background.xml
```

Purpose:

Rounded button styling.

Source: 

---

# IDs Resource

## Location

```text
res/values/ids.xml
```

```xml
<item name="text_id" type="id"/>
<item name="timestamp_text" type="id"/>
<item name="header_text" type="id"/>
<item name="info_text" type="id"/>
```

Purpose:

Reusable widget view identifiers.

Source: 

---

# Gradle Configuration

## Location

```text
android/build.gradle
```

```gradle
id "com.android.application" version "8.6.1" apply false
id "org.jetbrains.kotlin.android" version "2.0.21" apply false
```

Purpose:

* Android Build Plugin
* Kotlin Support

Source: 

---

# Widget Interaction Flow

## Increment From App

```text
Flutter Button
      ↓
counterNotifier++
      ↓
saveWidgetData()
      ↓
updateWidget()
      ↓
Widget Refresh
```

---

## Increment From Widget

```text
Widget Button
      ↓
BroadcastReceiver
      ↓
MyHomeWidget.onReceive()
      ↓
incrementCounterNatively()
      ↓
SharedPreferences
      ↓
updateAppWidget()
      ↓
Widget Updated
      ↓
App Reloads On Resume
```

---

# Features Implemented

### Flutter Side

✅ ValueNotifier State Management

✅ Widget Storage Read/Write

✅ Background Click Handling

✅ App Lifecycle Sync

✅ Widget Reload

✅ Widget Update Trigger

---

### Android Side

✅ AppWidgetProvider

✅ BroadcastReceiver

✅ SharedPreferences Storage

✅ Native Counter Increment

✅ PendingIntent Click Actions

✅ Multiple Widget Support

---

# Conclusion

This implementation provides a complete Flutter ↔ Android Home Screen Widget solution where:

* Counter stays synchronized between App and Widget
* Widget works without opening Flutter
* Native Kotlin handles widget clicks efficiently
* SharedPreferences acts as a common storage layer
* Flutter UI automatically refreshes when reopened
* Widget updates instantly after every change

Source Implementation: 
