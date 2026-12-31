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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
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

  Widget _section(String title, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      items: items,
      onChanged: onChanged,
      decoration: const InputDecoration(border: OutlineInputBorder()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FB),
      appBar: AppBar(
        title: const Text('Dating preferences'),
        backgroundColor: Colors.white,
        foregroundColor: purple,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Who would you like to meet?',
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose the people you would like to discover. '
                  'You can change these preferences anytime.',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 20),

                _section(
                  'Interested in',
                  _dropdown(
                    value: _interestedIn,
                    items: const [
                      DropdownMenuItem(value: 'male', child: Text('Men')),
                      DropdownMenuItem(value: 'female', child: Text('Women')),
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
                  'Age range',
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Minimum: $_minAge years'),
                          Text('Maximum: $_maxAge years'),
                        ],
                      ),
                      RangeSlider(
                        values: RangeValues(
                          _minAge.toDouble(),
                          _maxAge.toDouble(),
                        ),
                        min: 18,
                        max: 100,
                        divisions: 82,
                        activeColor: purple,
                        labels: RangeLabels('$_minAge', '$_maxAge'),
                        onChanged: (values) {
                          setState(() {
                            _minAge = values.start.round();
                            _maxAge = values.end.round();
                          });
                        },
                      ),
                    ],
                  ),
                ),

                _section(
                  'Preferred height',
                  _dropdown(
                    value: _preferredHeight,
                    items: const [
                      DropdownMenuItem(value: 'any', child: Text('Any height')),
                      DropdownMenuItem(value: 'short', child: Text('Short')),
                      DropdownMenuItem(
                        value: 'average',
                        child: Text('Average'),
                      ),
                      DropdownMenuItem(value: 'tall', child: Text('Tall')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _preferredHeight = value);
                      }
                    },
                  ),
                ),

                _section(
                  'Preferred complexion',
                  Column(
                    children: complexionLabels.entries.map((entry) {
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(entry.value),
                        value: _complexions.contains(entry.key),
                        activeColor: purple,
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
                  ),
                ),

                _section(
                  'Maximum distance',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${_distance.round()} km'),
                      Slider(
                        value: _distance,
                        min: 1,
                        max: 500,
                        divisions: 499,
                        activeColor: purple,
                        onChanged: (value) {
                          setState(() => _distance = value);
                        },
                      ),
                    ],
                  ),
                ),

                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Save preferences',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
