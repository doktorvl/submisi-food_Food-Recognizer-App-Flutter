import 'dart:io';
import 'package:flutter/material';
import '../models/scanned_food.dart';
import '../widgets/macro_card.dart';

class ResultScreen extends StatelessWidget {
  final ScannedFood item;
  final VoidCallback onBack;

  const ResultScreen({
    Key? key,
    required this.item,
    required this.onBack,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isLocalFile = item.imagePath.isNotEmpty &&
        !item.imagePath.startsWith('http') &&
        !item.imagePath.startsWith('assets/') &&
        !item.imagePath.startsWith('public/');

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Detail Nutrisi & Resep'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: SizedBox(
                      width: double.infinity,
                      height: 220,
                      child: isLocalFile
                          ? Image.file(
                              File(item.imagePath),
                              fit: BoxFit.cover,
                            )
                          : item.imagePath.startsWith('assets/') || item.imagePath.startsWith('public/')
                              ? Image.asset(
                                  item.imagePath,
                                  fit: BoxFit.cover,
                                )
                              : Image.network(
                                  item.imagePath,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: Colors.grey.shade100,
                                    child: const Icon(Icons.fastfood, size: 64, color: Colors.grey),
                                  ),
                                ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.black,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.emerald[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_circle, color: Colors.emerald, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          'Akurasi: ${(item.confidence * 100).toStringAsFixed(1)}%',
                          style: const TextStyle(
                            color: Colors.emerald,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kandungan Nutrisi (Estimasi)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 1.25,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: [
                      MacroCard(
                        label: 'Energi',
                        value: '${item.calories} kCal',
                        target: 'Target: 2000',
                        color: Colors.amber,
                        icon: Icons.bolt,
                      ),
                      MacroCard(
                        label: 'Protein',
                        value: '${item.protein} g',
                        target: 'Target: 60g',
                        color: Colors.red,
                        icon: Icons.fitness_center,
                      ),
                      MacroCard(
                        label: 'Karbohidrat',
                        value: '${item.carbs} g',
                        target: 'Target: 250g',
                        color: Colors.blue,
                        icon: Icons.grain,
                      ),
                      MacroCard(
                        label: 'Lemak',
                        value: '${item.fat} g',
                        target: 'Target: 65g',
                        color: Colors.purple,
                        icon: Icons.opacity,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.restaurant, color: Colors.emerald, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        item.recipe,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Bahan-bahan:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (item.ingredients.isEmpty)
                    const Text('Bahan-bahan resep tidak tersedia.')
                  else
                    ...item.ingredients.map((ing) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(color: Colors.emerald, fontWeight: FontWeight.bold)),
                              Expanded(
                                child: Text(
                                  ing,
                                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                                ),
                              ),
                            ],
                          ),
                        )),
                  const SizedBox(height: 20),
                  const Text(
                    'Langkah Pembuatan:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.instructions,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
