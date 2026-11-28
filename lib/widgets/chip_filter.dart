// Widget chip filter genre reaktif berbasis GetX untuk menyaring daftar film.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymovielist_103082400033/controllers/film_controller.dart';

class ChipFilter extends StatelessWidget {
  ChipFilter({super.key});

  static const List<String> daftarGenre = [
    'Action',
    'Drama',
    'Comedy',
    'Horror',
    'Sci-Fi',
  ];

  final FilmController _controller = Get.find<FilmController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final aktifGenre = _controller.filterGenre.value;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: daftarGenre.map((genre) {
            final isSelected = aktifGenre == genre;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(genre),
                selected: isSelected,
                selectedColor: Colors.indigo,
                backgroundColor: Colors.grey.shade200,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                onSelected: (_) => _controller.gantiFilter(genre),
              ),
            );
          }).toList(),
        ),
      );
    });
  }
}
