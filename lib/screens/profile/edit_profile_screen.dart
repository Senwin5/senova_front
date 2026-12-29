
import 'package:flutter/material.dart';
import 'package:senova_front/services/profile_service.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;

  const EditProfileScreen({super.key, this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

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

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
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
    bool required = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        maxLength: maxLength,
        keyboardType: keyboardType,
        decoration: _decoration(label),
        validator: required
            ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'This field is required';
                }
                return null;
              }
            : null,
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
        decoration: _decoration(label),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_gender == null) {
      _message('Please select your gender.');
      return;
    }

    if (_complexion == null) {
      _message('Please select your complexion.');
      return;
    }

    final heightText = _heightController.text.trim();
    int? height;

    if (heightText.isNotEmpty) {
      height = int.tryParse(heightText);

      if (height == null || height < 50 || height > 250) {
        _message('Height must be between 50 and 250 cm.');
        return;
      }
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit profile'),
        foregroundColor: purple,
        backgroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Tell people about yourself',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Complete your details to help others get to know you.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),

            _field(_nameController, 'Display name', required: true),
            _field(
              _bioController,
              'About me',
              maxLines: 4,
              maxLength: 1000,
            ),

            _dropdown(
              'Gender',
              _gender,
              const [
                DropdownMenuItem(value: 'male', child: Text('Male')),
                DropdownMenuItem(value: 'female', child: Text('Female')),
              ],
              (value) => setState(() => _gender = value),
            ),

            _dropdown(
              'Relationship goal',
              _relationshipGoal,
              const [
                DropdownMenuItem(
                  value: 'long_term',
                  child: Text('Long-term relationship'),
                ),
                DropdownMenuItem(
                  value: 'casual',
                  child: Text('Casual dating'),
                ),
                DropdownMenuItem(
                  value: 'friendship',
                  child: Text('Friendship'),
                ),
                DropdownMenuItem(
                  value: 'marriage',
                  child: Text('Marriage'),
                ),
                DropdownMenuItem(
                  value: 'not_sure',
                  child: Text('Not sure yet'),
                ),
              ],
              (value) => setState(() => _relationshipGoal = value),
            ),

            _field(_nationalityController, 'Nationality', required: true),
            _field(_stateController, 'State', required: true),
            _field(_cityController, 'City', required: true),

            _dropdown(
              'Complexion',
              _complexion,
              const [
                DropdownMenuItem(value: 'fair', child: Text('Fair')),
                DropdownMenuItem(value: 'light', child: Text('Light')),
                DropdownMenuItem(value: 'brown', child: Text('Brown')),
                DropdownMenuItem(value: 'dark', child: Text('Dark')),
              ],
              (value) => setState(() => _complexion = value),
            ),

            _field(_occupationController, 'Occupation'),
            _field(_educationController, 'Education'),
            _field(
              _heightController,
              'Height in cm',
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 10),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save profile',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
