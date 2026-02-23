import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DigitalCoachingCard extends StatelessWidget {
  const DigitalCoachingCard({super.key});

  DateTime _getCurrentSaturday() {
    final today = DateTime.now();
    int diff = today.weekday - DateTime.saturday;
    if (diff < 0) diff += 7;
    return today.subtract(Duration(days: diff));
  }

  @override
  Widget build(BuildContext context) {
    final saturday = _getCurrentSaturday();
    final friday = saturday.add(const Duration(days: 6));

    final startDate = DateFormat('dd MMMM').format(saturday);
    final endDate = DateFormat('dd MMMM yyyy').format(friday);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12, // This is the corrected code
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_month, color: Colors.blue),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Week Of Observation',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$startDate to $endDate',
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
