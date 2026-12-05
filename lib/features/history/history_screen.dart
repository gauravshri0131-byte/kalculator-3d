import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/preferences_service.dart';
import '../../core/services/audio_service.dart';
import '../../core/widgets/noise_overlay.dart';
import 'models/calculation_record.dart';
import 'services/history_service.dart';

class HistoryScreen extends StatefulWidget {
  final PreferencesService prefs;
  final void Function(CalculationRecord record)? onRestoreCalculation;

  const HistoryScreen({
    super.key,
    required this.prefs,
    this.onRestoreCalculation,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    HistoryService.instance.init();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _confirmClearAll() {
    AudioService.vibrateLight();
    AudioService.playKeySound(soundEnabled: widget.prefs.soundEnabled);

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1C1A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
            side: BorderSide(color: Colors.white.withOpacity(0.1)),
          ),
          title: const Text(
            'Clear History?',
            style: TextStyle(
              fontFamily: 'BarlowCondensed',
              fontSize: 22.0,
              fontWeight: FontWeight.w700,
              color: Color(0xFFEDE8E1),
            ),
          ),
          content: Text(
            'Are you sure you want to delete all calculation history? This action cannot be undone.',
            style: TextStyle(
              fontFamily: 'BarlowCondensed',
              fontSize: 16.0,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'CANCEL',
                style: TextStyle(
                  fontFamily: 'BarlowCondensed',
                  fontSize: 16.0,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                HistoryService.instance.clearAll();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Calculation history cleared'),
                    backgroundColor: Color(0xFF282522),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text(
                'CLEAR ALL',
                style: TextStyle(
                  fontFamily: 'BarlowCondensed',
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFB81D13),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _copyResult(String result) {
    AudioService.vibrateLight();
    Clipboard.setData(ClipboardData(text: result));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied "$result" to clipboard'),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF282522),
      ),
    );
  }

  void _restoreRecord(CalculationRecord record) {
    AudioService.vibrateLight();
    AudioService.playKeySound(soundEnabled: widget.prefs.soundEnabled);
    if (widget.onRestoreCalculation != null) {
      widget.onRestoreCalculation!(record);
    }
    Navigator.pop(context, record);
  }

  @override
  Widget build(BuildContext context) {
    final skin = widget.prefs.currentSkin;

    return AnimatedBuilder(
      animation: HistoryService.instance,
      builder: (context, child) {
        final records = _isSearching
            ? HistoryService.instance.search(_searchQuery)
            : HistoryService.instance.records;

        return Scaffold(
          backgroundColor: skin.backgroundColor,
          body: NoiseGrainOverlay(
            opacity: 0.012,
            child: SafeArea(
              child: Column(
                children: [
                  // Top Bar
                  _buildTopBar(skin.settingsIconColor),

                  // Inline Search Field when active
                  if (_isSearching) _buildInlineSearchField(),

                  // Calculations List or Empty State
                  Expanded(
                    child: records.isEmpty
                        ? _buildEmptyState()
                        : _buildHistoryList(records),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor, size: 20.0),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4.0),
          Text(
            'HISTORY',
            style: TextStyle(
              fontFamily: 'BarlowCondensed',
              fontSize: 22.0,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.0,
              color: textColor,
            ),
          ),
          const Spacer(),
          // Search Icon Button
          IconButton(
            icon: Icon(
              _isSearching ? Icons.search_off_rounded : Icons.search_rounded,
              color: _isSearching ? const Color(0xFFC88208) : textColor,
              size: 22.0,
            ),
            tooltip: _isSearching ? 'Close search' : 'Search calculations',
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _searchQuery = '';
                }
              });
            },
          ),
          // Clear History Button
          IconButton(
            icon: Icon(
              Icons.delete_outline_rounded,
              color: HistoryService.instance.isEmpty ? Colors.white24 : textColor,
              size: 22.0,
            ),
            tooltip: 'Clear history',
            onPressed: HistoryService.instance.isEmpty ? null : _confirmClearAll,
          ),
        ],
      ),
    );
  }

  Widget _buildInlineSearchField() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      decoration: BoxDecoration(
        color: const Color(0xFF242220).withOpacity(0.85),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        onChanged: (val) => setState(() => _searchQuery = val),
        style: const TextStyle(
          fontFamily: 'BarlowCondensed',
          fontSize: 16.0,
          color: Color(0xFFEDE8E1),
        ),
        decoration: InputDecoration(
          icon: const Icon(Icons.search, color: Color(0xFFC88208), size: 20.0),
          hintText: 'Search expressions or results...',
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
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _isSearching ? Icons.search_off_rounded : Icons.history_rounded,
            size: 64.0,
            color: Colors.white.withOpacity(0.2),
          ),
          const SizedBox(height: 16.0),
          Text(
            _isSearching ? 'No calculations found' : 'No calculations yet',
            style: const TextStyle(
              fontFamily: 'BarlowCondensed',
              fontSize: 20.0,
              fontWeight: FontWeight.w600,
              color: Color(0xFFEDE8E1),
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            _isSearching
                ? 'Try searching with another number or operator.'
                : 'Perform calculations in Basic or Scientific mode to see them saved here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'BarlowCondensed',
              fontSize: 15.0,
              color: Colors.white.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(List<CalculationRecord> records) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
      itemCount: records.length,
      itemBuilder: (ctx, idx) {
        final record = records[idx];

        return Dismissible(
          key: Key(record.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20.0),
            decoration: BoxDecoration(
              color: const Color(0xFFB81D13).withOpacity(0.8),
              borderRadius: BorderRadius.circular(14.0),
            ),
            child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 26.0),
          ),
          onDismissed: (_) {
            HistoryService.instance.deleteRecord(record.id);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Calculation deleted'),
                duration: Duration(seconds: 1),
                backgroundColor: Color(0xFF282522),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 5.0),
            decoration: BoxDecoration(
              color: const Color(0xFF242220).withOpacity(0.85),
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14.0),
                onTap: () => _restoreRecord(record),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Timestamp & Delete / Copy icons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            record.formattedTime,
                            style: TextStyle(
                              fontFamily: 'BarlowCondensed',
                              fontSize: 12.5,
                              letterSpacing: 0.5,
                              color: Colors.white.withOpacity(0.4),
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.copy_rounded, size: 16.0),
                                color: Colors.white54,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                tooltip: 'Copy result',
                                onPressed: () => _copyResult(record.result),
                              ),
                              const SizedBox(width: 14.0),
                              IconButton(
                                icon: const Icon(Icons.close_rounded, size: 16.0),
                                color: Colors.white38,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                tooltip: 'Delete entry',
                                onPressed: () => HistoryService.instance.deleteRecord(record.id),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6.0),

                      // Expression
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Text(
                          record.expression.endsWith('=') ? record.expression : '${record.expression}=',
                          style: TextStyle(
                            fontFamily: 'BarlowCondensed',
                            fontSize: 18.0,
                            letterSpacing: 1.0,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4.0),

                      // Result (dominant 3D typography style)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              child: Text(
                                record.result,
                                style: const TextStyle(
                                  fontFamily: 'BebasNeue',
                                  fontSize: 32.0,
                                  letterSpacing: 1.5,
                                  color: Color(0xFFC88208),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                            decoration: BoxDecoration(
                              color: const Color(0xFFC88208).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6.0),
                              border: Border.all(color: const Color(0xFFC88208).withOpacity(0.3)),
                            ),
                            child: const Text(
                              'TAP TO RESTORE',
                              style: TextStyle(
                                fontFamily: 'BarlowCondensed',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: Color(0xFFC88208),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
