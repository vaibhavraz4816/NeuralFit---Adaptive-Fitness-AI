import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Premium horizontal ruler-style weight picker with unit toggle.
class WeightPicker extends StatefulWidget {
  final double initialKg;
  final ValueChanged<double> onChanged; // Always returns kg internally

  const WeightPicker({
    super.key,
    required this.initialKg,
    required this.onChanged,
  });

  @override
  State<WeightPicker> createState() => _WeightPickerState();
}

class _WeightPickerState extends State<WeightPicker>
    with SingleTickerProviderStateMixin {
  bool _isKg = true;
  late double _currentKg;
  late FixedExtentScrollController _scrollController;
  late AnimationController _unitSwitchCtrl;
  late Animation<double> _unitSwitchAnim;

  List<double> get _values => _isKg
      ? List.generate(341, (i) => 30.0 + i * 0.5)
      : List.generate(375, (i) => 66.0 + i * 1.0);

  double get _displayValue =>
      _isKg ? _currentKg : double.parse((_currentKg * 2.20462).toStringAsFixed(1));

  String get _displayString => _displayValue.toStringAsFixed(1);
  String get _unit => _isKg ? 'kg' : 'lbs';

  @override
  void initState() {
    super.initState();
    _currentKg = widget.initialKg;
    _unitSwitchCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _unitSwitchAnim = CurvedAnimation(parent: _unitSwitchCtrl, curve: Curves.easeOut);
    _unitSwitchCtrl.forward();
    _scrollController = _buildController();
  }

  FixedExtentScrollController _buildController() {
    final target = _isKg ? _currentKg : _currentKg * 2.20462;
    int idx = 0;
    double minDiff = double.infinity;
    for (int i = 0; i < _values.length; i++) {
      final d = (_values[i] - target).abs();
      if (d < minDiff) {
        minDiff = d;
        idx = i;
      }
    }
    return FixedExtentScrollController(initialItem: idx);
  }

  void _toggleUnit() {
    HapticFeedback.lightImpact();
    setState(() {
      _isKg = !_isKg;
      _scrollController.dispose();
      _scrollController = _buildController();
    });
    _unitSwitchCtrl.reset();
    _unitSwitchCtrl.forward();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _unitSwitchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _UnitToggle(
          options: const ['kg', 'lbs'],
          selected: _isKg ? 0 : 1,
          onTap: (i) {
            if ((i == 0) != _isKg) _toggleUnit();
          },
        ),
        const SizedBox(height: 24),
        FadeTransition(
          opacity: _unitSwitchAnim,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                _displayString,
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF4D8EFF), // Updated for Dark Theme
                  letterSpacing: -2,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _unit,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.white54, // Updated for Dark Theme
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _RulerPicker(
          controller: _scrollController,
          values: _values,
          onChanged: (displayVal) {
            HapticFeedback.selectionClick();
            setState(() {
              _currentKg = _isKg ? displayVal : displayVal / 2.20462;
            });
            widget.onChanged(_currentKg);
          },
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HeightPicker
// ─────────────────────────────────────────────────────────────────────────────
class HeightPicker extends StatefulWidget {
  final double initialCm;
  final ValueChanged<double> onChanged; // Always returns cm

  const HeightPicker({
    super.key,
    required this.initialCm,
    required this.onChanged,
  });

  @override
  State<HeightPicker> createState() => _HeightPickerState();
}

class _HeightPickerState extends State<HeightPicker>
    with SingleTickerProviderStateMixin {
  bool _isCm = true;
  late double _currentCm;
  late FixedExtentScrollController _scrollController;
  late AnimationController _unitSwitchCtrl;
  late Animation<double> _unitSwitchAnim;

  List<double> get _values => _isCm
      ? List.generate(151, (i) => 100.0 + i.toDouble())
      : List.generate(60, (i) => 39.0 + i.toDouble());

  String get _displayString {
    if (_isCm) return _currentCm.toStringAsFixed(0);
    final totalIn = (_currentCm / 2.54).round();
    final ft = totalIn ~/ 12;
    final inches = totalIn % 12;
    return '$ft\' $inches"';
  }

  FixedExtentScrollController _buildController() {
    final target = _isCm ? _currentCm : _currentCm / 2.54;
    int idx = 0;
    double minDiff = double.infinity;
    for (int i = 0; i < _values.length; i++) {
      final d = (_values[i] - target).abs();
      if (d < minDiff) {
        minDiff = d;
        idx = i;
      }
    }
    return FixedExtentScrollController(initialItem: idx);
  }

  void _toggleUnit() {
    HapticFeedback.lightImpact();
    setState(() {
      _isCm = !_isCm;
      _scrollController.dispose();
      _scrollController = _buildController();
    });
    _unitSwitchCtrl.reset();
    _unitSwitchCtrl.forward();
  }

  @override
  void initState() {
    super.initState();
    _currentCm = widget.initialCm;
    _unitSwitchCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _unitSwitchAnim = CurvedAnimation(parent: _unitSwitchCtrl, curve: Curves.easeOut);
    _unitSwitchCtrl.forward();
    _scrollController = _buildController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _unitSwitchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _UnitToggle(
          options: const ['cm', 'ft'],
          selected: _isCm ? 0 : 1,
          onTap: (i) {
            if ((i == 0) != _isCm) _toggleUnit();
          },
        ),
        const SizedBox(height: 24),
        FadeTransition(
          opacity: _unitSwitchAnim,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: _isCm
                ? [
                    Text(
                      _displayString,
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF4D8EFF), // Updated for Dark Theme
                        letterSpacing: -2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('cm',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: Colors.white54)), // Updated for Dark Theme
                  ]
                : [
                    Text(
                      _displayString,
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF4D8EFF), // Updated for Dark Theme
                        letterSpacing: -1,
                      ),
                    ),
                  ],
          ),
        ),
        const SizedBox(height: 16),
        _RulerPicker(
          controller: _scrollController,
          values: _values,
          onChanged: (displayVal) {
            HapticFeedback.selectionClick();
            setState(() {
              _currentCm = _isCm ? displayVal : displayVal * 2.54;
            });
            widget.onChanged(_currentCm);
          },
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared: _RulerPicker (Dark Theme Updated)
// ─────────────────────────────────────────────────────────────────────────────
class _RulerPicker extends StatelessWidget {
  final FixedExtentScrollController controller;
  final List<double> values;
  final ValueChanged<double> onChanged;

  const _RulerPicker({
    required this.controller,
    required this.values,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // The background color of the stats card in onboarding_screen.dart
    final cardColor = const Color(0xFF111827); 

    return SizedBox(
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotatedBox(
            quarterTurns: -1,
            child: ListWheelScrollView.useDelegate(
              controller: controller,
              itemExtent: 18,
              physics: const FixedExtentScrollPhysics(),
              perspective: 0.003,
              diameterRatio: 4.0,
              onSelectedItemChanged: (i) => onChanged(values[i]),
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: values.length,
                builder: (context, i) {
                  final val = values[i];
                  final isMajor = (val % 5 == 0) || (val % 10 == 0);
                  return RotatedBox(
                    quarterTurns: 1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (isMajor)
                          Text(
                            val.toInt().toString(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white54, // Updated for Dark Theme
                            ),
                          ),
                        const SizedBox(height: 3),
                        Container(
                          width: 1.5,
                          height: isMajor ? 32 : 18,
                          color: isMajor ? Colors.white38 : Colors.white12, // Updated for Dark Theme
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              width: 2.5,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF0055FF),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Left fade (Updated to match dark background)
          Positioned(
            left: 0,
            child: Container(
              width: 80,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cardColor, cardColor.withOpacity(0)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          // Right fade (Updated to match dark background)
          Positioned(
            right: 0,
            child: Container(
              width: 80,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cardColor.withOpacity(0), cardColor],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared: _UnitToggle (Dark Theme Updated)
// ─────────────────────────────────────────────────────────────────────────────
class _UnitToggle extends StatelessWidget {
  final List<String> options;
  final int selected;
  final ValueChanged<int> onTap;

  const _UnitToggle({
    required this.options,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E1A), // Dark track background
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.asMap().entries.map((e) {
          final isSelected = e.key == selected;
          return GestureDetector(
            onTap: () => onTap(e.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF1F2937) : Colors.transparent, // Dark thumb
                borderRadius: BorderRadius.circular(9),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : [],
              ),
              child: Text(
                e.value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF4D8EFF) : Colors.white38, // Text colors
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}