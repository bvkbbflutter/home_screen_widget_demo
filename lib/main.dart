import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

const appGroupId = "group.homeScreenApp";
const dataKey = "text_from_flutter_app";
const androidWidgetName = "MyHomeWidget";
const IOSWidgetName = "MyHomeWidget";

// Background callback for handling widget clicks when app is in background
@pragma('vm:entry-point')
Future<void> backgroundCallback(Uri? data) async {
  debugPrint('Background callback triggered with data: $data');
  if (data != null && data.toString().contains('increment')) {
    // Read current counter from widget storage
    String? currentCount = await HomeWidget.getWidgetData<String>(dataKey);
    int count = 0;

    if (currentCount != null && currentCount.isNotEmpty) {
      final parts = currentCount.split('=');
      if (parts.length == 2) {
        count = int.tryParse(parts[1].trim()) ?? 0;
      }
    }

    // Increment
    count++;
    String newData = "Count = $count";

    // Save to widget storage
    await HomeWidget.saveWidgetData<String>(dataKey, newData);

    // Update widget UI
    await HomeWidget.updateWidget(
      androidName: androidWidgetName,
      iOSName: IOSWidgetName,
    );

    print('Background: Counter incremented to $count');
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Register background callback for widget interactions
  HomeWidget.registerInteractivityCallback(backgroundCallback);

  runApp(const MyApp());
}

// Global counter notifier
final ValueNotifier<int> counterNotifier = ValueNotifier<int>(0);

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  static const MethodChannel _widgetChannel =
      MethodChannel('com.example.widget/method_channel');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setupMethodChannel();
    _setupHomeWidget();
    _loadInitialCounter();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print('App lifecycle state: $state');
    if (state == AppLifecycleState.resumed) {
      // ALWAYS refresh counter when app resumes
      _loadInitialCounter();
    }
  }

  void _setupMethodChannel() {
    _widgetChannel.setMethodCallHandler((call) async {
      print('Received method call from widget: ${call.method}');

      switch (call.method) {
        case 'incrementCounter':
          await _incrementCounterFromWidget();
          return true;

        default:
          print('Unimplemented method: ${call.method}');
          return false;
      }
    });
  }

  void _setupHomeWidget() {
    HomeWidget.setAppGroupId(appGroupId);

    // Listen for widget clicks when app is open
    HomeWidget.widgetClicked.listen((Uri? uri) {
      print('Widget clicked with URI: $uri');
      if (uri != null && uri.toString().contains('increment')) {
        _incrementCounterFromWidget();
      }
    });
  }

  Future<void> _loadInitialCounter() async {
    try {
      print('Loading counter from widget storage...');
      final String? counterText =
          await HomeWidget.getWidgetData<String>(dataKey);
      print('Loaded data: $counterText');

      if (counterText != null && counterText.isNotEmpty) {
        final parts = counterText.split('=');
        if (parts.length == 2) {
          final newCounter = int.tryParse(parts[1].trim()) ?? 0;
          if (counterNotifier.value != newCounter) {
            print(
                'Updating counter from $counterNotifier.value to $newCounter');
            counterNotifier.value = newCounter;
          }
        }
      } else {
        // Initialize with 0 if no data
        if (counterNotifier.value == 0) {
          await HomeWidget.saveWidgetData<String>(dataKey, 'Count = 0');
          await HomeWidget.updateWidget(
            androidName: androidWidgetName,
            iOSName: IOSWidgetName,
          );
        }
      }
    } catch (e) {
      print('Error loading counter: $e');
    }
  }

  Future<void> _incrementCounterFromWidget() async {
    print('Increment from widget called');

    // IMPORTANT: First reload the latest counter from storage
    final String? currentStoredValue =
        await HomeWidget.getWidgetData<String>(dataKey);
    int currentCount = 0;

    if (currentStoredValue != null && currentStoredValue.isNotEmpty) {
      final parts = currentStoredValue.split('=');
      if (parts.length == 2) {
        currentCount = int.tryParse(parts[1].trim()) ?? 0;
      }
    }

    // Increment
    currentCount++;
    print('New counter value: $currentCount');

    // Update UI
    counterNotifier.value = currentCount;

    // Save to widget storage
    String data = "Count = $currentCount";
    await HomeWidget.saveWidgetData<String>(dataKey, data);

    // Update widget UI
    await HomeWidget.updateWidget(
      androidName: androidWidgetName,
      iOSName: IOSWidgetName,
      qualifiedAndroidName: "com.example.home_screen_widget_demo.MyHomeWidget",
    );

    // Show feedback
    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Counter incremented from widget! ✨'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  Future<void> _incrementFromApp(BuildContext context) async {
    // Increment counter
    counterNotifier.value++;

    // Save to widget storage
    String data = "Count = ${counterNotifier.value}";
    await HomeWidget.saveWidgetData<String>(dataKey, data);

    // Update widget UI
    await HomeWidget.updateWidget(
      androidName: androidWidgetName,
      iOSName: IOSWidgetName,
      qualifiedAndroidName: "com.example.home_screen_widget_demo.MyHomeWidget",
    );

    print('App: Counter incremented to ${counterNotifier.value}');

    // Show feedback
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Counter incremented! ✨'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _reloadFromWidget(BuildContext context) async {
    final String? counterText = await HomeWidget.getWidgetData<String>(dataKey);
    print('Reload from widget: $counterText');

    if (counterText != null && counterText.isNotEmpty) {
      final parts = counterText.split('=');
      if (parts.length == 2) {
        final newCounter = int.tryParse(parts[1].trim()) ?? 0;
        counterNotifier.value = newCounter;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Counter reloaded: $newCounter'),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('You have pushed the button this many times:'),

            // ValueListenableBuilder for automatic UI updates
            ValueListenableBuilder<int>(
              valueListenable: counterNotifier,
              builder: (context, counter, child) {
                return Text(
                  '$counter',
                  style: Theme.of(context).textTheme.headlineMedium,
                );
              },
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: () => _incrementFromApp(context),
              icon: const Icon(Icons.add),
              label: const Text('Increment from App'),
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: () => _reloadFromWidget(context),
              icon: const Icon(Icons.refresh),
              label: const Text('Reload from Widget'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.amber[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                children: [
                  Text(
                    '💡 How it works:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '1. App and widget share data via storage\n'
                    '2. Widget increments in background\n'
                    '3. App always reloads latest value on resume\n'
                    '4. ValueNotifier updates UI automatically\n'
                    '5. "Reload" button forces manual sync',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _incrementFromApp(context),
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
