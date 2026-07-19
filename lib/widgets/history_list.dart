import 'dart:io';
import 'package:flutter/material';
import '../models/scanned_food.dart';

class HistoryList extends StatelessWidget {
  final List<ScannedFood> history;
  final Function(ScannedFood) onItemClick;
  final Function(int) onDeleteItem;

  const HistoryList({
    Key? key,
    required this.history,
    required this.onItemClick,
    required this.onDeleteItem,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0),
          child: Column(
            children: [
              Icon(Icons.history_toggle_off, color: Colors.grey.shade300, size: 48),
              const SizedBox(height: 12),
              Text(
                'Belum Ada Riwayat Pemindaian',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Makanan yang Anda pindai akan muncul di sini',
                style: TextStyle(
                  color: Colors.grey.shade300,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: history.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = history[index];
        final bool isLocalFile = item.imagePath.isNotEmpty && 
            !item.imagePath.startsWith('http') && 
            !item.imagePath.startsWith('assets/') &&
            !item.imagePath.startsWith('public/');

        return InkWell(
          onTap: () => onItemClick(item),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade50),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade50,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: isLocalFile
                        ? Image.file(
                            File(item.imagePath),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: Colors.grey.shade100,
                              child: const Icon(Icons.fastfood, color: Colors.grey),
                            ),
                          )
                        : item.imagePath.startsWith('assets/') || item.imagePath.startsWith('public/')
                            ? Image.asset(
                                item.imagePath,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: Colors.grey.shade100,
                                  child: const Icon(Icons.fastfood, color: Colors.grey),
                                ),
                              )
                            : Image.network(
                                item.imagePath,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: Colors.grey.shade100,
                                  child: const Icon(Icons.fastfood, color: Colors.grey),
                                ),
                              ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.bolt, color: Colors.amber.shade600, size: 12),
                          const SizedBox(width: 2),
                          Text(
                            '${item.calories} kCal',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(Icons.calendar_today, color: Colors.grey.shade400, size: 11),
                          const SizedBox(width: 3),
                          Text(
                            item.date.split(' ')[0],
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: Colors.grey.shade300,
                  onPressed: () => onDeleteItem(item.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
