
import 'package:flutter/material.dart';
import 'package:senova_front/services/auth_service.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  DateTime? _dateOfBirth;
  bool _loading = false;

  static const Color senovaPurple = Color(0xFF5420A8);
  static const Color senovaLight = Color(0xFFF6F1FC);

  Future<void> _selectDateOfBirth() async {
    final today = DateTime.now();
    final maximumDate = DateTime(
      today.year - 18,
      today.month,
      today.day,
    );

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: maximumDate,
      firstDate: DateTime(1920),
      lastDate: maximumDate,
      helpText: 'Select your date of birth',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: senovaPurple,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF241B35),
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null && mounted) {
      setState(() => _dateOfBirth = selectedDate);
    }
  }

  Future<void> _saveDateOfBirth() async {
    if (_dateOfBirth == null) {
      _showMessage('Please select your date of birth.');
      return;
    }

    setState(() => _loading = true);

    try {
      final formattedDate =
          '${_dateOfBirth!.year.toString().padLeft(4, '0')}-'
          '${_dateOfBirth!.month.toString().padLeft(2, '0')}-'
          '${_dateOfBirth!.day.toString().padLeft(2, '0')}';

      await AuthService.completeProfile(
        dateOfBirth: formattedDate,
      );

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/auth',
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: senovaLight,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 65,
                  width: 65,
                  decoration: BoxDecoration(
                    color: senovaPurple,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Complete Your Profile',
                  style: TextStyle(
                    color: Color(0xFF241B35),
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Before continuing to SENOVA, please provide '
                  'your date of birth. This helps us provide '
                  'appropriate age-based discovery.',
                  style: TextStyle(
                    color: Color(0xFF777181),
                    fontSize: 14,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 35),
                const Text(
                  'Date of birth',
                  style: TextStyle(
                    color: Color(0xFF443A52),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: _loading ? null : _selectDateOfBirth,
                  borderRadius: BorderRadius.circular(15),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      hintText: 'Select your date of birth',
                      prefixIcon: const Icon(
                        Icons.calendar_month_outlined,
                        color: senovaPurple,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: Color(0xFFE8E0F0),
                        ),
                      ),
                    ),
                    child: Text(
                      _dateOfBirth == null
                          ? 'Select your date of birth'
                          : '${_dateOfBirth!.day.toString().padLeft(2, '0')}/'
                            '${_dateOfBirth!.month.toString().padLeft(2, '0')}/'
                            '${_dateOfBirth!.year}',
                      style: TextStyle(
                        color: _dateOfBirth == null
                            ? Colors.grey
                            : const Color(0xFF241B35),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'You must be at least 18 years old to use SENOVA.',
                  style: TextStyle(
                    color: Color(0xFF777181),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _saveDateOfBirth,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: senovaPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _loading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
