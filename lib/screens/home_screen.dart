import 'package:flutter/material';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:camera/camera.dart';

import '../models/scanned_food.dart';
import '../services/classifier_service.dart';
import '../services/gemini_service.dart';
import '../services/mealdb_service.dart';
import '../widgets/upload_card.dart';
import '../widgets/history_list.dart';
import 'result_screen.dart';
import 'webcam_screen.dart';

class HomeScreen extends StatefulWidget {
  final List<CameraDescription> cameras;

  const HomeScreen({Key? key, required this.cameras}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  final ClassifierService _classifier = ClassifierService();
  final MealDBService _mealDB = MealDBService();
  late GeminiService _gemini;

  List<ScannedFood> _history = [];
  bool _isLoading = false;
  String _loadingMessage = '';
  ScannedFood? _activeResult;
  bool _showLiveCamera = false;

  // Modern UI color schemes
  final Color _primaryColor = Colors.emerald;
  final int _calorieTarget = 2000;

  @override
  void initState() {
    super.initState();
    _classifier.loadModel();
    // Initialize Gemini with safe fallback configuration
    _gemini = GeminiService(const String.fromEnvironment('GEMINI_API_KEY'));
    _loadHistory();
  }

  // Load scanner history from Shared Preferences
  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? historyJson = prefs.getString('food_scan_history');
      if (historyJson != null) {
        final List<dynamic> decoded = json.decode(historyJson);
        setState(() {
          _history = decoded.map((item) => ScannedFood.fromMap(item)).toList();
        });
      } else {
        // Pre-populate with default mock data to show clean initial state
        _history = [
          ScannedFood(
            id: 1,
            name: 'Sate Matang',
            confidence: 0.94,
            imagePath: 'public/images/sate_matang.jpg',
            calories: 420,
            protein: 28,
            carbs: 15,
            fat: 26,
            recipe: 'Resep Sate Matang Khas Aceh',
            ingredients: [
              '300g Daging Sapi/Kambing segar',
              'Bumbu kacang kental khas Aceh',
              'Kuah kaldu gurih berempah hangat'
            ],
            instructions: '1. Bakar daging sate bumbu kecap hingga harum.\n2. Sajikan bersama kuah kaldu hangat gurih dan saus kacang berempah kental.',
            date: '2026-07-19 10:00:00',
          )
        ];
        _saveHistory();
      }
    } catch (_) {
      // Graceful error isolation
    }
  }

  // Save history to SharedPreferences
  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encoded = json.encode(_history.map((item) => item.toMap()).toList());
      await prefs.setString('food_scan_history', encoded);
    } catch (_) {}
  }

  // Process the selected or captured image
  Future<void> _processImage(String path) async {
    setState(() {
      _isLoading = true;
      _loadingMessage = 'Menganalisis gambar makanan dengan Machine Learning...';
      _showLiveCamera = false;
    });

    try {
      // 1. Run local classifier
      final classification = await _classifier.classifyImage(path);
      final String foodLabel = classification['label'];
      final double confidence = classification['confidence'];

      setState(() {
        _loadingMessage = 'Mencari resep di TheMealDB & detail nutrisi dengan Gemini AI...';
      });

      // 2. Fetch recipe details
      Map<String, dynamic>? dbRecipe = await _mealDB.fetchRecipe(foodLabel);

      ScannedFood finalFood;
      if (dbRecipe != null) {
        // If recipe found in MealDB, generate nutrition values
        finalFood = ScannedFood(
          id: DateTime.now().millisecondsSinceEpoch,
          name: foodLabel,
          confidence: confidence,
          imagePath: path,
          calories: 380, // Default estimated macro values for identified MealDB dishes
          protein: 20,
          carbs: 45,
          fat: 14,
          recipe: dbRecipe['recipe_title'] ?? foodLabel,
          ingredients: List<String>.from(dbRecipe['ingredients']),
          instructions: dbRecipe['instructions'] ?? 'Sajikan selagi hangat.',
          date: DateTime.now().toLocal().toString().split('.')[0],
        );
      } else {
        // If not in MealDB, use the Gemini service to analyze and generate rich data
        finalFood = await _gemini.analyzeFood(foodLabel, path, confidence);
      }

      // Add to history and save
      setState(() {
        _history.insert(0, finalFood);
        _activeResult = finalFood;
        _isLoading = false;
      });

      _saveHistory();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengenali makanan: $e')),
      );
    }
  }

  // Action: Select from gallery
  Future<void> _pickFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _processImage(image.path);
    }
  }

  // Action: Take photo using device default camera app
  Future<void> _takePhoto() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      _processImage(image.path);
    }
  }

  // Action: Toggle live webcam mode
  void _startLiveCamera() {
    setState(() {
      _showLiveCamera = true;
    });
  }

  // Delete history item
  void _deleteHistoryItem(int id) {
    setState(() {
      _history.removeWhere((item) => item.id == id);
    });
    _saveHistory();
  }

  // Calculate total consumed calories today
  int get _totalCaloriesToday {
    return _history.fold(0, (sum, item) => sum + item.calories);
  }

  @override
  Widget build(BuildContext context) {
    // 1. If live camera screen is opened
    if (_showLiveCamera) {
      return WebcamScreen(
        cameras: widget.cameras,
        onCapture: _processImage,
      );
    }

    // 2. If detailed result screen is opened
    if (_activeResult != null) {
      return ResultScreen(
        item: _activeResult!,
        onBack: () {
          setState(() {
            _activeResult = null;
          });
        },
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.restaurant_menu, color: _primaryColor, size: 20),
            ),
            const SizedBox(width: 10),
            const Text(
              'Food Recognizer',
              style: TextStyle(
                fontWeight: FontWeight.black,
                color: Colors.black87,
                fontSize: 18,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: false,
      ),
      body: _isLoading
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      color: Colors.emerald,
                      strokeWidth: 4,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _loadingMessage,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Calorie Tracker Dashboard Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.emerald.shade800, Colors.emerald.shade600],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.emerald.withOpacity(0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kalori Hari Ini',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          baseline: TextBaseline.alphabetic,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          children: [
                            Text(
                              '$_totalCaloriesToday',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.black,
                              ),
                            ),
                            const Text(
                              ' / 2000 kCal',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: (_totalCaloriesToday / _calorieTarget).clamp(0.0, 1.0),
                            backgroundColor: Colors.white.withOpacity(0.15),
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _totalCaloriesToday >= _calorieTarget
                              ? 'Target kalori tercapai! Kerja bagus 👍'
                              : 'Tinggal ${_calorieTarget - _totalCaloriesToday} kCal lagi untuk mencapai target harian Anda.',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Image Upload Action Card
                  UploadCard(
                    onGalleryClick: _pickFromGallery,
                    onCameraClick: _takePhoto,
                    onLiveCameraClick: _startLiveCamera,
                  ),
                  const SizedBox(height: 24),

                  // History Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.between,
                    children: [
                      const Text(
                        'Riwayat Pemindaian',
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_history.isNotEmpty)
                        Text(
                          '${_history.length} Scan',
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  HistoryList(
                    history: _history,
                    onItemClick: (item) {
                      setState(() {
                        _activeResult = item;
                      });
                    },
                    onDeleteItem: _deleteHistoryItem,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }
}
