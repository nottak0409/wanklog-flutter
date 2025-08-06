import 'package:flutter/material.dart';
import '../models/pet.dart';

class PetProfileCard extends StatelessWidget {
  final Pet pet;

  const PetProfileCard({
    required this.pet,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.grey[200],
              backgroundImage: pet.photoPath != null 
                  ? NetworkImage(pet.photoPath!)
                  : null,
              child: pet.photoPath == null
                  ? const Icon(
                      Icons.pets,
                      size: 40,
                      color: Colors.grey,
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pet.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pet.breed,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildInfoChip(
                        context,
                        Icons.cake,
                        _getAgeText(),
                      ),
                      const SizedBox(width: 8),
                      _buildInfoChip(
                        context,
                        Icons.monitor_weight,
                        '${pet.weight}kg',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ],
      ),
    );
  }

  String _getAgeText() {
    final ageInMonths = pet.ageInMonths;
    final years = ageInMonths ~/ 12;
    final months = ageInMonths % 12;

    if (years == 0) {
      return '${months}ヶ月';
    } else if (months == 0) {
      return '${years}歳';
    } else {
      return '${years}歳${months}ヶ月';
    }
  }
}