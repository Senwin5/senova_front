// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:senova_front/services/profile_service.dart';

class DatingPreferencesScreen extends StatefulWidget {
  final bool requiredForOnboarding;
  final VoidCallback? onCompleted;

  const DatingPreferencesScreen({
    super.key,
    this.requiredForOnboarding = false,
    this.onCompleted,
  });

  @override
  State<DatingPreferencesScreen> createState() =>
      _DatingPreferencesScreenState();
}

class _DatingPreferencesScreenState extends State<DatingPreferencesScreen> {
  static const purple = Color(0xFF5426A8);
  static const deepPurple = Color(0xFF32105F);
  static const lavender = Color(0xFFF1EBF8);
  static const background = Color(0xFFFAF8FD);

  static const Map<String, String> complexionLabels = {
    'fair': 'Fair',
    'light': 'Light',
    'brown': 'Brown',
    'dark': 'Dark',
  };

  String _interestedIn = 'everyone';
  String _preferredHeight = 'any';

  int _minAge = 18;
  int _maxAge = 35;

  double _distance = 50;

  List<String> _complexions = [];

  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  int _toInt(dynamic value, int fallback) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  String _validChoice(dynamic value, List<String> allowed, String fallback) {
    final result = value?.toString().trim().toLowerCase() ?? '';
    return allowed.contains(result) ? result : fallback;
  }

  Future<void> _load() async {
    try {
      final data = await ProfileService.getPreferences();

      if (!mounted) return;

      final minAge = _toInt(data['min_age'], 18).clamp(18, 100);
      final maxAge = _toInt(data['max_age'], 35).clamp(18, 100);

      final values = data['preferred_complexions'];

      final complexions = values is List
          ? values
                .map((value) => value.toString().toLowerCase())
                .where((value) => complexionLabels.containsKey(value))
                .toSet()
                .toList()
          : <String>[];

      setState(() {
        _interestedIn = _validChoice(data['interested_in'], [
          'male',
          'female',
          'everyone',
        ], 'everyone');

        _preferredHeight = _validChoice(data['preferred_height'], [
          'any',
          'short',
          'average',
          'tall',
        ], 'any');

        _minAge = minAge;
        _maxAge = maxAge < minAge ? minAge : maxAge;

        _distance = _toInt(
          data['max_distance_km'],
          50,
        ).clamp(1, 500).toDouble();

        _complexions = complexions;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      _message(
        'Could not load preferences. Default preferences are being used.',
      );
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value),
        behavior: SnackBarBehavior.floating,
        backgroundColor: deepPurple,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _save() async {
    if (_minAge > _maxAge) {
      _message('Minimum age cannot exceed maximum age.');
      return;
    }

    setState(() => _saving = true);

    try {
      await ProfileService.savePreferences({
        'interested_in': _interestedIn,
        'preferred_height': _preferredHeight,
        'preferred_complexions': _complexions,
        'min_age': _minAge,
        'max_age': _maxAge,
        'max_distance_km': _distance.round(),
      });

      if (!mounted) return;

      _message('Dating preferences saved successfully.');

      if (widget.requiredForOnboarding) {
        widget.onCompleted?.call();
      }
    } catch (e) {
      if (!mounted) return;

      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  // ----------------------------------------------------------
  // SECTION CARD
  // ----------------------------------------------------------

  Widget _section({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDE7F4)),
        boxShadow: [
          BoxShadow(
            color: deepPurple.withOpacity(0.035),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: lavender,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: purple, size: 21),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: deepPurple,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // DROPDOWN
  // ----------------------------------------------------------

  Widget _dropdown({
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: purple),
      dropdownColor: Colors.white,
      borderRadius: BorderRadius.circular(14),
      items: items,
      onChanged: onChanged,
      decoration: InputDecoration(
        filled: true,
        fillColor: background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFEDE7F4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: purple, width: 1.4),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // HEADER
  // ----------------------------------------------------------

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(23, 26, 23, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF5426A8), Color(0xFF32105F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.13),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.favorite_rounded, color: Colors.white, size: 13),
                SizedBox(width: 7),
                Text(
                  'MAKE IT MEANINGFUL',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 23),
          const Text(
            'Your preferences,\nyour connections.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              height: 1.2,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Tell us who you would love to meet. '
            'We will help you discover people who match your interests.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.82),
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Icon(Icons.tune_rounded, color: Colors.white, size: 17),
              const SizedBox(width: 8),
              Text(
                'PERSONALIZE YOUR DISCOVERY',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 10,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // AGE RANGE
  // ----------------------------------------------------------

  Widget _ageSelector() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _valueBox('MINIMUM AGE', '$_minAge')),
            const SizedBox(width: 12),
            Expanded(child: _valueBox('MAXIMUM AGE', '$_maxAge')),
          ],
        ),
        const SizedBox(height: 15),
        RangeSlider(
          values: RangeValues(_minAge.toDouble(), _maxAge.toDouble()),
          min: 18,
          max: 100,
          divisions: 82,
          activeColor: purple,
          inactiveColor: lavender,
          labels: RangeLabels('$_minAge', '$_maxAge'),
          onChanged: (values) {
            setState(() {
              _minAge = values.start.round();
              _maxAge = values.end.round();
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '18 years',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
            Text(
              '100 years',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ],
        ),
      ],
    );
  }

  Widget _valueBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: lavender.withOpacity(0.65),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: purple,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: deepPurple,
              fontWeight: FontWeight.bold,
              fontSize: 21,
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // COMPLEXION
  // ----------------------------------------------------------

  Widget _complexionSelector() {
    return Column(
      children: complexionLabels.entries.map((entry) {
        final selected = _complexions.contains(entry.key);

        return CheckboxListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 3),
          title: Text(
            entry.value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              color: deepPurple,
            ),
          ),
          value: selected,
          activeColor: purple,
          checkboxShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          controlAffinity: ListTileControlAffinity.trailing,
          onChanged: (checked) {
            setState(() {
              if (checked == true) {
                _complexions.add(entry.key);
              } else {
                _complexions.remove(entry.key);
              }
            });
          },
        );
      }).toList(),
    );
  }

  // ----------------------------------------------------------
  // DISTANCE
  // ----------------------------------------------------------

  Widget _distanceSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${_distance.round()}',
              style: const TextStyle(
                fontSize: 29,
                color: deepPurple,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 5, left: 5),
              child: Text(
                'kilometres',
                style: TextStyle(
                  color: purple,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: _distance,
          min: 1,
          max: 500,
          divisions: 499,
          activeColor: purple,
          inactiveColor: lavender,
          onChanged: (value) {
            setState(() => _distance = value);
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '1 km',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            ),
            Text(
              '500 km',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // BUILD
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: purple))
          : SafeArea(
              top: false,
              child: Column(
                children: [
                  Expanded(
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(child: _header()),
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate([
                              _section(
                                title: 'Who are you interested in?',
                                subtitle: 'Choose who you want to discover',
                                icon: Icons.favorite_outline_rounded,
                                child: _dropdown(
                                  value: _interestedIn,
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'male',
                                      child: Text('Men'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'female',
                                      child: Text('Women'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'everyone',
                                      child: Text('Everyone'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _interestedIn = value);
                                    }
                                  },
                                ),
                              ),
                              _section(
                                title: 'Age range',
                                subtitle: 'Set the age range you prefer',
                                icon: Icons.calendar_month_rounded,
                                child: _ageSelector(),
                              ),
                              _section(
                                title: 'Preferred height',
                                subtitle: 'Choose your height preference',
                                icon: Icons.height_rounded,
                                child: _dropdown(
                                  value: _preferredHeight,
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'any',
                                      child: Text('Any height'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'short',
                                      child: Text('Short'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'average',
                                      child: Text('Average'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'tall',
                                      child: Text('Tall'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        _preferredHeight = value;
                                      });
                                    }
                                  },
                                ),
                              ),
                              _section(
                                title: 'Preferred complexion',
                                subtitle: 'Select one or more options',
                                icon: Icons.palette_outlined,
                                child: _complexionSelector(),
                              ),
                              _section(
                                title: 'Maximum distance',
                                subtitle: 'How far are you willing to connect?',
                                icon: Icons.location_on_outlined,
                                child: _distanceSelector(),
                              ),
                              const SizedBox(height: 5),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // FIXED SAVE BUTTON
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: deepPurple.withOpacity(0.06),
                          blurRadius: 15,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: purple,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: _saving
                            ? const SizedBox(
                                height: 23,
                                width: 23,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Save my preferences',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Icon(Icons.arrow_forward_rounded, size: 19),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
