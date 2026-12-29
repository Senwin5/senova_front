
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:senova_front/services/profile_service.dart';

class DatingPreferencesScreen extends StatefulWidget {
  const DatingPreferencesScreen({super.key});

  @override
  State<DatingPreferencesScreen> createState() =>
      _DatingPreferencesScreenState();
}

class _DatingPreferencesScreenState
    extends State<DatingPreferencesScreen> {
  static const purple = Color(0xFF5426A8);

  String _interestedIn = 'everyone';
  String _preferredHeight = 'any';
  int _minAge = 18;
  int _maxAge = 35;
  double _distance = 50;
  List<String> _complexions = [];

  bool _loading = true;
  bool _saving = false;

  final Map<String, String> _complexionLabels = {
    'fair': 'Fair',
    'light': 'Light',
    'brown': 'Brown',
    'dark': 'Dark',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ProfileService.getPreferences();

      if (!mounted) return;

      setState(() {
        _interestedIn = data['interested_in']?.toString() ?? 'everyone';
        _preferredHeight =
            data['preferred_height']?.toString() ?? 'any';

        _minAge = _toInt(data['min_age'], 18);
        _maxAge = _toInt(data['max_age'], 35);
        _distance = _toInt(data['max_distance_km'], 50).toDouble();

        final values = data['preferred_complexions'];

        _complexions = values is List
            ? values.map((e) => e.toString()).toList()
            : [];

        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _message(e.toString());
    }
  }

  int _toInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Future<void> _save() async {
    if (_minAge > _maxAge) {
      _message('Minimum age cannot be greater than maximum age.');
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

      _message('Dating preferences saved.');
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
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
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose what matters to you. You can change these '
                  'preferences later.',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 20),

                _section(
                  'Interested in',
                  DropdownButtonFormField<String>(
                    initialValue: _interestedIn,
                    isExpanded: true,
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
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),

                _section(
                  'Age range',
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Minimum: $_minAge'),
                          Text('Maximum: $_maxAge'),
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
                        labels: RangeLabels(
                          '$_minAge',
                          '$_maxAge',
                        ),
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
                  DropdownButtonFormField<String>(
                    value: _preferredHeight,
                    isExpanded: true,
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
                        setState(() => _preferredHeight = value);
                      }
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),

                _section(
                  'Preferred complexion',
                  Column(
                    children: _complexionLabels.entries.map((entry) {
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
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text('Save preferences'),
                  ),
                ),
              ],
            ),
    );
  }
}
