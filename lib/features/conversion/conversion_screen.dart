import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/preferences_service.dart';
import '../../core/services/audio_service.dart';
import '../../core/widgets/noise_overlay.dart';
import 'models/conversion_unit.dart';
import 'models/conversion_category.dart';
import 'services/unit_converter.dart';
import 'services/exchange_rate_service.dart';
import 'widgets/unit_picker_bottom_sheet.dart';

class ConversionScreen extends StatefulWidget {
  final PreferencesService prefs;
  final String? initialCategoryId;

  const ConversionScreen({
    super.key,
    required this.prefs,
    this.initialCategoryId,
  });

  @override
  State<ConversionScreen> createState() => _ConversionScreenState();
}

class _ConversionScreenState extends State<ConversionScreen> {
  late ConversionCategory _selectedCategory;
  late ConversionUnit _fromUnit;
  late ConversionUnit _toUnit;
  String _inputValue = '1';
  String _outputValue = '1';

  final TextEditingController _globalSearchController = TextEditingController();
  List<UnitSearchResult> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Initialize category
    final initialId = widget.initialCategoryId ?? 'currency';
    _selectedCategory = UnitConverter.categories.firstWhere(
      (c) => c.id == initialId,
      orElse: () => UnitConverter.categories.first,
    );
    _fromUnit = _selectedCategory.defaultFromUnit;
    _toUnit = _selectedCategory.defaultToUnit;

    ExchangeRateService.instance.init().then((_) {
      if (mounted) setState(_recompute);
    });

    _recompute();
  }

  @override
  void dispose() {
    _globalSearchController.dispose();
    super.dispose();
  }

  void _recompute() {
    final val = double.tryParse(_inputValue.replaceAll(',', '')) ?? 0.0;
    final converted = UnitConverter.convert(
      val,
      _fromUnit,
      _toUnit,
      exchangeService: ExchangeRateService.instance,
    );
    _outputValue = UnitConverter.formatConvertedValue(converted);
  }

  void _onCategorySelected(ConversionCategory cat) {
    if (_selectedCategory.id == cat.id) return;
    AudioService.vibrateLight();
    AudioService.playKeySound(soundEnabled: widget.prefs.soundEnabled);

    setState(() {
      _selectedCategory = cat;
      _fromUnit = cat.defaultFromUnit;
      _toUnit = cat.defaultToUnit;
      _isSearching = false;
      _globalSearchController.clear();
      _searchResults.clear();
      _recompute();
    });
  }

  void _swapUnits() {
    AudioService.vibrateLight();
    AudioService.playOpSound(soundEnabled: widget.prefs.soundEnabled);

    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
      _recompute();
    });
  }

  void _selectFromUnit() async {
    AudioService.vibrateLight();
    final chosen = await UnitPickerBottomSheet.show(
      context: context,
      title: 'Select From Unit (${_selectedCategory.name})',
      units: _selectedCategory.units,
      selectedUnit: _fromUnit,
    );
    if (chosen != null && mounted) {
      setState(() {
        _fromUnit = chosen;
        _recompute();
      });
    }
  }

  void _selectToUnit() async {
    AudioService.vibrateLight();
    final chosen = await UnitPickerBottomSheet.show(
      context: context,
      title: 'Select To Unit (${_selectedCategory.name})',
      units: _selectedCategory.units,
      selectedUnit: _toUnit,
    );
    if (chosen != null && mounted) {
      setState(() {
        _toUnit = chosen;
        _recompute();
      });
    }
  }

  void _inputDigit(String digit) {
    AudioService.vibrateLight();
    AudioService.playDigitSound(digit: int.tryParse(digit) ?? 0, soundEnabled: widget.prefs.soundEnabled);

    setState(() {
      if (_inputValue == '0') {
        _inputValue = digit;
      } else {
        if (_inputValue.replaceAll(RegExp(r'[^0-9]'), '').length >= 12) return;
        _inputValue += digit;
      }
      _recompute();
    });
  }

  void _inputDecimal() {
    AudioService.vibrateLight();
    AudioService.playDigitSound(digit: 5, soundEnabled: widget.prefs.soundEnabled);

    setState(() {
      if (!_inputValue.contains('.')) {
        _inputValue += '.';
        _recompute();
      }
    });
  }

  void _toggleSign() {
    AudioService.vibrateLight();
    AudioService.playOpSound(soundEnabled: widget.prefs.soundEnabled);

    setState(() {
      if (_inputValue.startsWith('-')) {
        _inputValue = _inputValue.substring(1);
      } else if (_inputValue != '0') {
        _inputValue = '-$_inputValue';
      }
      _recompute();
    });
  }

  void _backspace() {
    AudioService.vibrateLight();
    AudioService.playClearSound(soundEnabled: widget.prefs.soundEnabled);

    setState(() {
      if (_inputValue.length > 1) {
        _inputValue = _inputValue.substring(0, _inputValue.length - 1);
        if (_inputValue == '-' || _inputValue.isEmpty) _inputValue = '0';
      } else {
        _inputValue = '0';
      }
      _recompute();
    });
  }

  void _clearInput() {
    AudioService.vibrateLight();
    AudioService.playClearSound(soundEnabled: widget.prefs.soundEnabled);

    setState(() {
      _inputValue = '0';
      _recompute();
    });
  }

  void _copyResult() {
    AudioService.vibrateLight();
    Clipboard.setData(ClipboardData(text: _outputValue));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied $_outputValue ${_toUnit.symbol} to clipboard'),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF282522),
      ),
    );
  }

  void _onSearchQueryChanged(String q) {
    if (q.trim().isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
      return;
    }
    final results = UnitConverter.searchAllUnits(q);
    setState(() {
      _isSearching = true;
      _searchResults = results;
    });
  }

  void _selectSearchResult(UnitSearchResult result) {
    final cat = UnitConverter.categories.firstWhere((c) => c.id == result.categoryId);
    setState(() {
      _selectedCategory = cat;
      _fromUnit = result.unit;
      _toUnit = cat.units.firstWhere((u) => u.id != result.unit.id, orElse: () => cat.defaultToUnit);
      _isSearching = false;
      _globalSearchController.clear();
      _searchResults.clear();
      _recompute();
    });
  }

  @override
  Widget build(BuildContext context) {
    final skin = widget.prefs.currentSkin;

    return Scaffold(
      backgroundColor: skin.backgroundColor,
      body: NoiseGrainOverlay(
        opacity: 0.012,
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar: Back button, Title & Global Search
              _buildTopBar(skin.settingsIconColor),

              // Horizontal Category Tabs
              if (!_isSearching) _buildCategoryTabs(),

              // Content Area: Search results or FROM/TO Panels + Keypad
              Expanded(
                child: _isSearching
                    ? _buildSearchResultsList()
                    : _buildConversionBody(skin.settingsIconColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20.0),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 4.0),
              Text(
                'UNIT CONVERTER',
                style: TextStyle(
                  fontFamily: 'BarlowCondensed',
                  fontSize: 22.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: textColor,
                ),
              ),
              const Spacer(),
              if (_selectedCategory.id == 'currency')
                IconButton(
                  icon: const Icon(Icons.refresh_rounded, color: Color(0xFFC88208)),
                  tooltip: 'Update live rates',
                  onPressed: () async {
                    AudioService.vibrateLight();
                    final success = await ExchangeRateService.instance.fetchRates();
                    if (mounted) {
                      setState(_recompute);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(success ? 'Exchange rates updated' : 'Using cached rates'),
                          duration: const Duration(seconds: 2),
                          backgroundColor: const Color(0xFF282522),
                        ),
                      );
                    }
                  },
                ),
            ],
          ),

          // Search all units field
          Container(
            margin: const EdgeInsets.only(top: 6.0),
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            decoration: BoxDecoration(
              color: const Color(0xFF242220).withOpacity(0.85),
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: TextField(
              controller: _globalSearchController,
              onChanged: _onSearchQueryChanged,
              style: const TextStyle(
                fontFamily: 'BarlowCondensed',
                fontSize: 16.0,
                color: Color(0xFFEDE8E1),
              ),
              decoration: InputDecoration(
                icon: const Icon(Icons.search, color: Color(0xFFC88208), size: 20.0),
                hintText: 'Search all units (e.g. kg, USD, Celsius)...',
                hintStyle: TextStyle(
                  fontFamily: 'BarlowCondensed',
                  fontSize: 15.0,
                  color: Colors.white.withOpacity(0.35),
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10.0),
                suffixIcon: _globalSearchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white54, size: 18.0),
                        onPressed: () {
                          _globalSearchController.clear();
                          _onSearchQueryChanged('');
                        },
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 48.0,
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        itemCount: UnitConverter.categories.length,
        itemBuilder: (ctx, idx) {
          final cat = UnitConverter.categories[idx];
          final isSelected = cat.id == _selectedCategory.id;

          return GestureDetector(
            onTap: () => _onCategorySelected(cat),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4.0),
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFC88208) : const Color(0xFF242220).withOpacity(0.7),
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: isSelected ? const Color(0xFFE5A93C) : Colors.white.withOpacity(0.06),
                  width: 1.0,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    cat.icon,
                    size: 16.0,
                    color: isSelected ? Colors.black : const Color(0xFFEDE8E1),
                  ),
                  const SizedBox(width: 6.0),
                  Text(
                    cat.name,
                    style: TextStyle(
                      fontFamily: 'BarlowCondensed',
                      fontSize: 14.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? Colors.black : const Color(0xFFEDE8E1),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchResultsList() {
    if (_searchResults.isEmpty) {
      return Center(
        child: Text(
          'No units found matching "${_globalSearchController.text}"',
          style: TextStyle(
            fontFamily: 'BarlowCondensed',
            fontSize: 16.0,
            color: Colors.white.withOpacity(0.5),
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      itemCount: _searchResults.length,
      itemBuilder: (ctx, idx) {
        final res = _searchResults[idx];
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 4.0),
          decoration: BoxDecoration(
            color: const Color(0xFF242220).withOpacity(0.85),
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: ListTile(
            title: Text(
              res.unit.name,
              style: const TextStyle(
                fontFamily: 'BarlowCondensed',
                fontSize: 17.0,
                fontWeight: FontWeight.w600,
                color: Color(0xFFEDE8E1),
              ),
            ),
            subtitle: Text(
              '${res.categoryName} • ${res.unit.symbol}',
              style: const TextStyle(
                fontFamily: 'BarlowCondensed',
                fontSize: 14.0,
                color: Color(0xFFC88208),
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white38, size: 14.0),
            onTap: () => _selectSearchResult(res),
          ),
        );
      },
    );
  }

  Widget _buildConversionBody(Color textColor) {
    final isCurrency = _selectedCategory.id == 'currency';

    return Column(
      children: [
        // Currency timestamp notice if currency
        if (isCurrency)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 2.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rates: ${ExchangeRateService.instance.getLastUpdatedDisplay()}',
                  style: TextStyle(
                    fontFamily: 'BarlowCondensed',
                    fontSize: 13.0,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
                Text(
                  '1 USD ≈ ${ExchangeRateService.instance.convert(1, 'USD', 'INR').toStringAsFixed(2)} INR',
                  style: const TextStyle(
                    fontFamily: 'BarlowCondensed',
                    fontSize: 13.0,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFC88208),
                  ),
                ),
              ],
            ),
          ),

        // Conversion Panels: FROM and TO with Swap button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                children: [
                  // FROM Panel
                  _buildPanelCard(
                    title: 'FROM',
                    unit: _fromUnit,
                    valueText: _inputValue,
                    onTapUnit: _selectFromUnit,
                    isEditable: true,
                  ),
                  const SizedBox(height: 8.0),
                  // TO Panel
                  _buildPanelCard(
                    title: 'TO',
                    unit: _toUnit,
                    valueText: _outputValue,
                    onTapUnit: _selectToUnit,
                    isEditable: false,
                    onCopy: _copyResult,
                  ),
                ],
              ),

              // Swap Button
              Positioned(
                child: GestureDetector(
                  onTap: _swapUnits,
                  child: Container(
                    width: 44.0,
                    height: 44.0,
                    decoration: BoxDecoration(
                      color: const Color(0xFFC88208),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF1E1C1A), width: 3.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.swap_vert_rounded,
                      color: Colors.black,
                      size: 26.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const Spacer(),

        // Numeric Keypad for Conversion Screen
        _buildNumericKeypad(),
      ],
    );
  }

  Widget _buildPanelCard({
    required String title,
    required ConversionUnit unit,
    required String valueText,
    required VoidCallback onTapUnit,
    required bool isEditable,
    VoidCallback? onCopy,
  }) {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: const Color(0xFF242220).withOpacity(0.85),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: isEditable ? const Color(0xFFC88208).withOpacity(0.5) : Colors.white.withOpacity(0.08),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'BarlowCondensed',
                  fontSize: 12.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: isEditable ? const Color(0xFFC88208) : Colors.white54,
                ),
              ),
              // Unit selector chip
              GestureDetector(
                onTap: onTapUnit,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${unit.name} (${unit.symbol})',
                        style: const TextStyle(
                          fontFamily: 'BarlowCondensed',
                          fontSize: 15.0,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFEDE8E1),
                        ),
                      ),
                      const SizedBox(width: 4.0),
                      const Icon(Icons.arrow_drop_down, color: Color(0xFFC88208), size: 18.0),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Text(
                    valueText,
                    style: TextStyle(
                      fontFamily: 'BebasNeue',
                      fontSize: 36.0,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 1.5,
                      color: isEditable ? const Color(0xFFEDE8E1) : const Color(0xFFE5A93C),
                    ),
                  ),
                ),
              ),
              if (onCopy != null)
                IconButton(
                  icon: const Icon(Icons.copy_rounded, color: Colors.white54, size: 20.0),
                  onPressed: onCopy,
                  tooltip: 'Copy result',
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumericKeypad() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14.0, 4.0, 14.0, 10.0),
      child: Column(
        children: [
          Row(
            children: [
              _buildKey('7', () => _inputDigit('7')),
              _buildKey('8', () => _inputDigit('8')),
              _buildKey('9', () => _inputDigit('9')),
              _buildKey('C', _clearInput, color: const Color(0xFFB81D13)),
            ],
          ),
          Row(
            children: [
              _buildKey('4', () => _inputDigit('4')),
              _buildKey('5', () => _inputDigit('5')),
              _buildKey('6', () => _inputDigit('6')),
              _buildKey('⌫', _backspace, color: const Color(0xFFC88208)),
            ],
          ),
          Row(
            children: [
              _buildKey('1', () => _inputDigit('1')),
              _buildKey('2', () => _inputDigit('2')),
              _buildKey('3', () => _inputDigit('3')),
              _buildKey('+/-', _toggleSign, color: const Color(0xFFC88208)),
            ],
          ),
          Row(
            children: [
              _buildKey('0', () => _inputDigit('0'), flex: 2),
              _buildKey('.', _inputDecimal),
              _buildKey('DONE', () => FocusScope.of(context).unfocus(), color: const Color(0xFFC88208)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKey(String label, VoidCallback onTap, {int flex = 1, Color? color}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(3.5),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10.0),
            child: Container(
              height: 48.0,
              decoration: BoxDecoration(
                color: const Color(0xFF242220).withOpacity(0.85),
                borderRadius: BorderRadius.circular(10.0),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'BarlowCondensed',
                  fontSize: 20.0,
                  fontWeight: FontWeight.w600,
                  color: color ?? const Color(0xFFEDE8E1),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
