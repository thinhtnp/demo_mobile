import 'package:flutter/material.dart';

class FilterBar extends StatelessWidget {
  final String selectedCity;
  final String selectedType;

  final List<String> cities;
  final List<String> types;

  final ValueChanged<String> onCityChanged;
  final ValueChanged<String> onTypeChanged;

  const FilterBar({
    super.key,
    required this.selectedCity,
    required this.selectedType,
    required this.cities,
    required this.types,
    required this.onCityChanged,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    // ===== SAFETY: ĐẢM BẢO selectedCity TỒN TẠI =====
    final String cityValue =
    cities.contains(selectedCity) && cities.isNotEmpty
        ? selectedCity
        : (cities.isNotEmpty ? cities.first : '');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          // ===== CITY FILTER =====
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.orange),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: cityValue.isNotEmpty ? cityValue : null,
                isExpanded: true,
                items: cities
                    .map(
                      (city) => DropdownMenuItem(
                    value: city,
                    child: Text(city),
                  ),
                )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    onCityChanged(value);
                  }
                },
              ),
            ),
          ),

          const SizedBox(height: 8),

          // ===== TYPE FILTER =====
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: types.map((type) {
                final bool isSelected = selectedType == type;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type),
                    selected: isSelected,
                    selectedColor: Colors.yellow,
                    onSelected: (_) => onTypeChanged(type),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
