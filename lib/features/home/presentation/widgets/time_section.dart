
import 'package:flutter/material.dart';

class TimeSection extends StatelessWidget {
  final String time;
  final String date;

  const TimeSection({
    super.key,
    required this.time,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          time,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          date,
          style: const TextStyle(color: Colors.black54),
        ),
      ],
    );
  }
} 