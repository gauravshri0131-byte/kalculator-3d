import 'package:flutter/material.dart';
import '../models/conversion_unit.dart';

/// Searchable and alphabetically sortable Bottom Sheet for Unit Selection
class UnitPickerBottomSheet extends StatefulWidget {
  final String title;
  final List<ConversionUnit> units;
  final ConversionUnit selectedUnit;
  final ValueChanged<ConversionUnit> onSelected;

  const UnitPickerBottomSheet({
    super.key,
    required this.title,
    required this.units,
    required this.selectedUnit,
    required this.onSelected,
  });

  static Future<ConversionUnit?> show({
    required BuildContext context,
    required String title,
    required List<ConversionUnit> units,
    required ConversionUnit selectedUnit,
  }) {
    return showModalBottomSheet<ConversionUnit>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1C1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (ctx) => UnitPickerBottomSheet(
        title: title,
        units: units,
        selectedUnit: selectedUnit,
        onSelected: (u) => Navigator.pop(ctx, u),
      ),
    );
  }

  @override
  State<UnitPickerBottomSheet> createState() => _UnitPickerBottomSheetState();
}

class _UnitPickerBottomSheetState extends State<UnitPickerBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  bool _sortAlphabetical = false;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ConversionUnit> get _filteredUnits {
    var list = widget.units.where((u) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return u.name.toLowerCase().contains(q) || u.symbol.toLowerCase().contains(q);
    }).toList();

    if (_sortAlphabetical) {
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final units = _filteredUnits;

    return Container(
      height: MediaQuery.of(context).size.height * 0.65 + bottomInset,
      padding: EdgeInsets.fromLTRB(16.0, 12.0, 16.0, bottomInset + 12.0),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 36.0,
              height: 4.0,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2.0),
              ),
            ),
          ),
          const SizedBox(height: 12.0),

          // Header: Title & Alphabetical sort toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'BarlowCondensed',
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: Color(0xFFC88208),
                ),
              ),
              IconButton(
                icon: Icon(
                  _sortAlphabetical ? Icons.sort_by_alpha_rounded : Icons.list_rounded,
                  color: _sortAlphabetical ? const Color(0xFFC88208) : Colors.white60,
                ),
                tooltip: _sortAlphabetical ? 'Default Order' : 'Sort A-Z',
                onPressed: () {
                  setState(() {
                    _sortAlphabetical = !_sortAlphabetical;
                  });
                },
              ),
            ],
          ),

          // Search Field
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            decoration: BoxDecoration(
              color: const Color(0xFF282522),
              borderRadius: BorderRadius.circular(10.0),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              style: const TextStyle(
                fontFamily: 'BarlowCondensed',
                fontSize: 16.0,
                color: Color(0xFFEDE8E1),
              ),
              decoration: InputDecoration(
                icon: const Icon(Icons.search, color: Colors.white54, size: 20.0),
                hintText: 'Search unit or symbol...',
                hintStyle: TextStyle(
                  fontFamily: 'BarlowCondensed',
                  fontSize: 15.0,
                  color: Colors.white.withOpacity(0.35),
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10.0),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white54, size: 18.0),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Units List
          Expanded(
            child: units.isEmpty
                ? Center(
                    child: Text(
                      'No matching units',
                      style: TextStyle(
                        fontFamily: 'BarlowCondensed',
                        fontSize: 16.0,
                        color: Colors.white.withOpacity(0.4),
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: units.length,
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (ctx, idx) {
                      final u = units[idx];
                      final isSelected = u.id == widget.selectedUnit.id;

                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 2.0),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFC88208).withOpacity(0.15) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8.0),
                          border: isSelected
                              ? Border.all(color: const Color(0xFFC88208).withOpacity(0.6), width: 1.0)
                              : null,
                        ),
                        child: ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 0.0),
                          title: Text(
                            u.name,
                            style: TextStyle(
                              fontFamily: 'BarlowCondensed',
                              fontSize: 17.0,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? const Color(0xFFC88208) : const Color(0xFFEDE8E1),
                            ),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(6.0),
                            ),
                            child: Text(
                              u.symbol,
                              style: TextStyle(
                                fontFamily: 'BarlowCondensed',
                                fontSize: 14.0,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? const Color(0xFFC88208) : Colors.white60,
                              ),
                            ),
                          ),
                          onTap: () => widget.onSelected(u),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
