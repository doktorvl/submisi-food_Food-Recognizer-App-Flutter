import 'package:flutter/material';
import 'package:camera/camera.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  List<CameraDescription> cameras = [];
  try {
    cameras = await availableCameras();
  } catch (e) {
    // Graceful error recovery if running on simulator, emulator, or if camera is unavailable
  }

  runApp(FoodRecognizerApp(cameras: cameras));
}

class FoodRecognizerApp extends StatelessWidget {
  final List<CameraDescription> cameras;

  const FoodRecognizerApp({Key? key, required this.cameras}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Recognizer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.emerald,
        scaffoldBackgroundColor: Colors.grey[50],
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.emerald,
          primary: Colors.emerald,
        ),
      ),
      home: HomeScreen(cameras: cameras),
    );
  }
}
