import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sky_map/domain/entities/celestial_object.dart';
import 'package:sky_map/presentation/bloc/sky_map_bloc.dart';
import 'package:sky_map/presentation/bloc/sky_map_event.dart';

class ObjectDetailSheet extends StatelessWidget {
  final CelestialObject object;

  const ObjectDetailSheet({
    Key? key,
    required this.object,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade600,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () {
                  context.read<SkyMapBloc>().add(const SelectCelestialObject(null));
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            object.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _getTypeLabel(object.type),
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            object.description,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          _buildInfoRow('Magnitude', object.magnitude.toStringAsFixed(2)),
          const SizedBox(height: 12),
          _buildInfoRow('Right Ascension', '${object.rightAscension.toStringAsFixed(2)}°'),
          const SizedBox(height: 12),
          _buildInfoRow('Declination', '${object.declination.toStringAsFixed(2)}°'),
          if (object.metadata.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Additional Information',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...object.metadata.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildInfoRow(
                  _formatKey(entry.key),
                  entry.value.toString(),
                ),
              );
            }).toList(),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _getTypeLabel(CelestialType type) {
    switch (type) {
      case CelestialType.planet:
        return 'Planet';
      case CelestialType.star:
        return 'Star';
      case CelestialType.moon:
        return 'Moon';
      case CelestialType.constellation:
        return 'Constellation';
    }
  }

  String _formatKey(String key) {
    return key
        .replaceAllMapped(
          RegExp(r'([A-Z])'),
          (match) => ' ${match.group(0)}',
        )
        .trim()
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }
}
