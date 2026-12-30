import 'package:flutter/material.dart';
import 'package:senova_front/services/profile_service.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;

  const EditProfileScreen({super.key, this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKeys = List.generate(3, (_) => GlobalKey<FormState>());

  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _nationalityController;
  late final TextEditingController _stateController;
  late final TextEditingController _cityController;
  late final TextEditingController _occupationController;
  late final TextEditingController _educationController;
  late final TextEditingController _heightController;

  String? _gender;
  String? _relationshipGoal;
  String? _complexion;

  bool _saving = false;
  int _currentStep = 0;

  static const purple = Color(0xFF5426A8);

  @override
  void initState() {
    super.initState();

    final profile = widget.profile ?? {};

    _nameController = TextEditingController(
      text: profile['display_name']?.toString() ?? '',
    );
    _bioController = TextEditingController(
      text: profile['bio']?.toString() ?? '',
    );
    _nationalityController = TextEditingController(
      text: profile['nationality']?.toString() ?? '',
    );
    _stateController = TextEditingController(
      text: profile['state']?.toString() ?? '',
    );
    _cityController = TextEditingController(
      text: profile['city']?.toString() ?? '',
    );
    _occupationController = TextEditingController(
      text: profile['occupation']?.toString() ?? '',
    );
    _educationController = TextEditingController(
      text: profile['education']?.toString() ?? '',
    );
    _heightController = TextEditingController(
      text: profile['height_cm']?.toString() ?? '',
    );

    _gender = profile['gender']?.toString();
    _relationshipGoal = profile['relationship_goal']?.toString();
    _complexion = profile['complexion']?.toString();

    if (_gender?.isEmpty == true) _gender = null;
    if (_relationshipGoal?.isEmpty == true) _relationshipGoal = null;
    if (_complexion?.isEmpty == true) _complexion = null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _nationalityController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _occupationController.dispose();
    _educationController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: purple, width: 1.5),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    bool heightField = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        maxLength: maxLength,
        keyboardType: keyboardType,
        decoration: _decoration(label),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label is required';
          }

          if (heightField) {
            final height = int.tryParse(value.trim());

            if (height == null || height < 50 || height > 250) {
              return 'Height must be between 50 and 250 cm';
            }
          }

          return null;
        },
      ),
    );
  }

  Widget _dropdown(
    String label,
    String? value,
    List<DropdownMenuItem<String>> items,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: _decoration(label),
        items: items,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '$label is required';
          }
          return null;
        },
        onChanged: onChanged,
      ),
    );
  }

  void _nextStep() {
    if (!_formKeys[_currentStep].currentState!.validate()) {
      return;
    }

    setState(() {
      _currentStep++;
    });
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  Future<void> _save() async {
    // Validate every field in all three steps before saving.
    for (final key in _formKeys) {
      if (!key.currentState!.validate()) {
        return;
      }
    }

    final heightText = _heightController.text.trim();
    final height = int.tryParse(heightText);

    if (height == null || height < 50 || height > 250) {
      _message('Height must be between 50 and 250 cm.');
      return;
    }

    setState(() => _saving = true);

    try {
      final data = <String, dynamic>{
        'display_name': _nameController.text.trim(),
        'bio': _bioController.text.trim(),
        'gender': _gender,
        'nationality': _nationalityController.text.trim(),
        'state': _stateController.text.trim(),
        'city': _cityController.text.trim(),
        'complexion': _complexion,
        'occupation': _occupationController.text.trim(),
        'education': _educationController.text.trim(),
        'height_cm': height,
      };

      if (_relationshipGoal != null) {
        data['relationship_goal'] = _relationshipGoal;
      }

      await ProfileService.updateProfile(data);

      if (!mounted) return;

      _message('Profile saved successfully.');
      Navigator.pop(context, true);
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _stepIndicator() {
    return Row(
      children: List.generate(3, (index) {
        return Expanded(
          child: Container(
            height: 5,
            margin: EdgeInsets.only(right: index == 2 ? 0 : 7),
            decoration: BoxDecoration(
              color: index <= _currentStep ? purple : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStep(int index, List<Widget> fields) {
    return Form(
      key: _formKeys[index],
      child: ListView(padding: const EdgeInsets.all(20), children: fields),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      _buildStep(0, [
        const Text(
          'Tell people about yourself',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Complete all your basic profile information.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 24),
        _field(_nameController, 'Display name'),
        _field(_bioController, 'About me', maxLines: 4, maxLength: 1000),
        _dropdown('Gender', _gender, const [
          DropdownMenuItem(value: 'male', child: Text('Male')),
          DropdownMenuItem(value: 'female', child: Text('Female')),
        ], (value) => setState(() => _gender = value)),
        _dropdown('Relationship goal', _relationshipGoal, const [
          DropdownMenuItem(
            value: 'long_term',
            child: Text('Long-term relationship'),
          ),
          DropdownMenuItem(value: 'casual', child: Text('Casual dating')),
          DropdownMenuItem(value: 'friendship', child: Text('Friendship')),
          DropdownMenuItem(value: 'marriage', child: Text('Marriage')),
          DropdownMenuItem(value: 'not_sure', child: Text('Not sure yet')),
        ], (value) => setState(() => _relationshipGoal = value)),
      ]),
      _buildStep(1, [
        const Text(
          'Your location',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Complete all your location details.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 24),
        _field(_nationalityController, 'Nationality'),
        _field(_stateController, 'State'),
        _field(_cityController, 'City'),
        _dropdown('Complexion', _complexion, const [
          DropdownMenuItem(value: 'fair', child: Text('Fair')),
          DropdownMenuItem(value: 'light', child: Text('Light')),
          DropdownMenuItem(value: 'brown', child: Text('Brown')),
          DropdownMenuItem(value: 'dark', child: Text('Dark')),
        ], (value) => setState(() => _complexion = value)),
      ]),
      _buildStep(2, [
        const Text(
          'More about you',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Complete all your remaining profile details.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 24),
        _field(_occupationController, 'Occupation'),
        _field(_educationController, 'Education'),
        _field(
          _heightController,
          'Height in cm',
          keyboardType: TextInputType.number,
          heightField: true,
        ),
      ]),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFCFAFF),
      appBar: AppBar(
        title: const Text('Edit profile'),
        foregroundColor: purple,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'STEP ${_currentStep + 1} OF 3',
                        style: const TextStyle(
                          color: purple,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${((_currentStep + 1) / 3 * 100).round()}%',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _stepIndicator(),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(index: _currentStep, children: steps),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saving ? null : _previousStep,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: purple,
                          minimumSize: const Size(0, 52),
                          side: const BorderSide(color: purple),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Back'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _saving
                          ? null
                          : _currentStep == 2
                          ? _save
                          : _nextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 52),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                          : Text(
                              _currentStep == 2 ? 'Save profile' : 'Continue',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
