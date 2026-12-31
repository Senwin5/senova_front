// ignore_for_file: deprecated_member_use

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:senova_front/services/blueprint_service.dart';

class BlueprintScreen extends StatefulWidget {
  final bool requiredForOnboarding;
  final VoidCallback? onCompleted;

  const BlueprintScreen({
    super.key,
    this.requiredForOnboarding = false,
    this.onCompleted,
  });

  @override
  State<BlueprintScreen> createState() => _BlueprintScreenState();
}

class _BlueprintScreenState extends State<BlueprintScreen> {
  // SENOVA COLORS
  static const Color primaryColor = Color(0xFF8E44AD);
  static const Color backgroundColor = Color(0xFFFFF9FC);
  static const Color textColor = Color(0xFF292333);

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  List<Map<String, dynamic>> _questions = [];

  // Question ID -> Answer
  final Map<String, dynamic> _answers = {};

  @override
  void initState() {
    super.initState();
    _loadBlueprint();
  }

  // ==========================================
  // LOAD QUESTIONS AND SAVED ANSWERS
  // ==========================================

  Future<void> _loadBlueprint() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        BlueprintService.getQuestions(),
        BlueprintService.getMyBlueprint(),
      ]);

      final questionsResponse = results[0];
      final blueprintResponse = results[1];
      if (kDebugMode) {
        print('====================================');
      }
      if (kDebugMode) {
        print('BLUEPRINT QUESTIONS API RESPONSE');
      }
      if (kDebugMode) {
        print('TYPE: ${questionsResponse.runtimeType}');
      }
      if (kDebugMode) {
        print('DATA: $questionsResponse');
      }
      if (kDebugMode) {
        print('====================================');
      }

      if (kDebugMode) {
        print('====================================');
      }
      if (kDebugMode) {
        print('MY BLUEPRINT API RESPONSE');
      }
      if (kDebugMode) {
        print('DATA: $blueprintResponse');
      }
      if (kDebugMode) {
        print('====================================');
      }

      final List<dynamic> questionList;

      if (questionsResponse is List) {
        questionList = questionsResponse;
      } else if (questionsResponse is Map) {
        final data =
            questionsResponse['results'] ??
            questionsResponse['questions'] ??
            questionsResponse['data'];

        if (data is! List) {
          throw Exception('Invalid questions response from server.');
        }

        questionList = data;
      } else {
        throw Exception('Invalid questions response.');
      }

      final loadedQuestions = questionList
          .whereType<Map>()
          .map((question) => Map<String, dynamic>.from(question))
          .toList();

      // Sort questions by display order.
      loadedQuestions.sort((a, b) {
        final orderA = a['display_order'] is num
            ? (a['display_order'] as num).toInt()
            : 0;

        final orderB = b['display_order'] is num
            ? (b['display_order'] as num).toInt()
            : 0;

        return orderA.compareTo(orderB);
      });

      final savedAnswers = <String, dynamic>{};

      Map<String, dynamic> blueprint = {};

      if (blueprintResponse is Map) {
        blueprint = Map<String, dynamic>.from(blueprintResponse);

        final savedList = blueprint['answers'];

        if (savedList is List) {
          for (final item in savedList) {
            if (item is! Map) continue;

            final question = item['question'];

            if (question is! Map) continue;

            final questionId = question['id']?.toString();

            if (questionId == null) continue;

            savedAnswers[questionId] = item['answer'];
          }
        }
      }

      final alreadyCompleted = blueprint['is_completed'] == true;

      if (!mounted) return;

      setState(() {
        _questions = loadedQuestions;

        _answers
          ..clear()
          ..addAll(savedAnswers);

        _isLoading = false;
      });

      // If the user already completed the Blueprint,
      // automatically continue to the next onboarding screen.
      if (alreadyCompleted && widget.requiredForOnboarding) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            widget.onCompleted?.call();
          }
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');

        _isLoading = false;
      });
    }
  }

  // ==========================================
  // QUESTION CATEGORIES
  // ==========================================

  Map<String, List<Map<String, dynamic>>> get _groupedQuestions {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (final question in _questions) {
      final category = question['category']?.toString().trim();

      final categoryName = category == null || category.isEmpty
          ? 'General'
          : category;

      grouped.putIfAbsent(categoryName, () => []);

      grouped[categoryName]!.add(question);
    }

    return grouped;
  }

  // ==========================================
  // ANSWER HELPERS
  // ==========================================

  String _questionId(Map<String, dynamic> question) {
    return question['id'].toString();
  }

  String _answerType(Map<String, dynamic> question) {
    return question['answer_type']?.toString().toLowerCase() ?? 'single';
  }

  List<dynamic> _options(Map<String, dynamic> question) {
    final options = question['options'];

    return options is List ? options : [];
  }

  String _optionValue(dynamic option) {
    if (option is String) return option;

    if (option is Map) {
      return option['value']?.toString() ?? '';
    }

    return '';
  }

  String _optionLabel(dynamic option) {
    if (option is String) return option;

    if (option is Map) {
      return option['label']?.toString() ??
          option['name']?.toString() ??
          option['value']?.toString() ??
          '';
    }

    return '';
  }

  bool _isAnswered(Map<String, dynamic> question) {
    final answer = _answers[_questionId(question)];

    if (answer == null) return false;

    if (answer is String) {
      return answer.trim().isNotEmpty;
    }

    if (answer is List) {
      return answer.isNotEmpty;
    }

    return false;
  }

  int get _requiredTotal {
    return _questions.where((q) {
      return q['is_required'] == true;
    }).length;
  }

  int get _requiredAnswered {
    return _questions.where((q) {
      return q['is_required'] == true && _isAnswered(q);
    }).length;
  }

  double get _progress {
    if (_requiredTotal == 0) return 0;

    return _requiredAnswered / _requiredTotal;
  }

  // ==========================================
  // UPDATE SINGLE ANSWER
  // ==========================================

  void _selectSingleAnswer(String questionId, String answer) {
    setState(() {
      _answers[questionId] = answer;
    });
  }

  // ==========================================
  // UPDATE MULTIPLE ANSWERS
  // ==========================================

  void _toggleMultipleAnswer(String questionId, String option, bool selected) {
    setState(() {
      final current = _answers[questionId];

      final List<String> selectedOptions = current is List
          ? current.map((e) => e.toString()).toList()
          : [];

      if (selected) {
        if (!selectedOptions.contains(option)) {
          selectedOptions.add(option);
        }
      } else {
        selectedOptions.remove(option);
      }

      _answers[questionId] = selectedOptions;
    });
  }

  // ==========================================
  // UPDATE TEXT ANSWER
  // ==========================================

  void _updateTextAnswer(String questionId, String answer) {
    _answers[questionId] = answer;
  }

  // ==========================================
  // SAVE ANSWERS TO DJANGO
  // ==========================================

  Future<void> _saveBlueprint() async {
    if (_isSaving) return;

    // Check that every required question has been answered.
    final unansweredQuestions = _questions.where((question) {
      return question['is_required'] == true && !_isAnswered(question);
    }).toList();

    if (unansweredQuestions.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please answer all required questions. '
            '${unansweredQuestions.length} remaining.',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    final List<Map<String, dynamic>> answersToSave = [];

    for (final question in _questions) {
      final questionId = _questionId(question);

      if (!_answers.containsKey(questionId)) continue;

      final answer = _answers[questionId];

      if (answer == null) continue;

      if (answer is String && answer.trim().isEmpty) {
        continue;
      }

      if (answer is List && answer.isEmpty) {
        continue;
      }

      answersToSave.add({
        'question_id': questionId,
        'answer': answer is String ? answer.trim() : answer,
      });
    }

    if (answersToSave.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please answer the required questions.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await BlueprintService.saveAnswers(answers: answersToSave);

      // Fetch the latest saved Blueprint from the backend.
      final latestBlueprint = await BlueprintService.getMyBlueprint();

      if (!mounted) return;

      final latestData = latestBlueprint is Map
          ? Map<String, dynamic>.from(latestBlueprint)
          : <String, dynamic>{};

      setState(() {});

      final isCompleted = latestData['is_completed'] == true;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isCompleted
                ? 'Congratulations! Your Connection Blueprint is complete!'
                : 'Your Blueprint answers have been saved successfully.',
          ),
          backgroundColor: primaryColor,
          duration: const Duration(seconds: 3),
        ),
      );

      if (isCompleted && widget.requiredForOnboarding) {
        widget.onCompleted?.call();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==========================================
  // INTRODUCTION
  // ==========================================

  Widget _buildIntroduction() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8E44AD), Color(0xFFBE75C9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.favorite_rounded, color: Colors.white, size: 34),

          const SizedBox(height: 14),

          const Text(
            'Discover Your Connection Style',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Your answers help Senova understand your personality, '
            'values and relationship preferences so you can '
            'connect with people who truly understand you.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.95),
              fontSize: 14,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 16),

          const Row(
            children: [
              Icon(Icons.lock_outline, color: Colors.white, size: 16),
              SizedBox(width: 7),
              Text(
                'Your answers are private and personal.',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PROGRESS SECTION
  // ==========================================

  Widget _buildProgress() {
    final percentage = (_progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your progress',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),

              Text(
                '$percentage%',
                style: const TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percentage.clamp(0, 100) / 100,
              minHeight: 9,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(primaryColor),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            '$_requiredAnswered of $_requiredTotal required questions answered',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // QUESTION CARD
  // ==========================================

  Widget _buildQuestionCard(Map<String, dynamic> question, int index) {
    final questionId = _questionId(question);

    final questionText =
        question['question']?.toString() ?? 'Untitled question';

    final answerType = _answerType(question);

    final isRequired = question['is_required'] == true;

    final options = _options(question);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      questionText,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),

              if (isRequired) ...[
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.only(left: 42),
                  child: Text(
                    'Required',
                    style: TextStyle(
                      fontSize: 11,
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 14),

              // SINGLE CHOICE
              if (answerType == 'single')
                ...options.map((option) {
                  final value = _optionValue(option);
                  final label = _optionLabel(option);

                  if (value.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return RadioListTile<String>(
                    value: value,
                    groupValue: _answers[questionId] is String
                        ? _answers[questionId] as String
                        : null,
                    onChanged: (selected) {
                      if (selected != null) {
                        _selectSingleAnswer(questionId, selected);
                      }
                    },
                    activeColor: primaryColor,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      label,
                      style: const TextStyle(fontSize: 13, color: textColor),
                    ),
                  );
                }),

              // MULTIPLE CHOICE
              if (answerType == 'multiple')
                ...options.map((option) {
                  final value = _optionValue(option);
                  final label = _optionLabel(option);

                  if (value.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  final current = _answers[questionId];

                  final selectedOptions = current is List
                      ? current.map((e) => e.toString()).toList()
                      : <String>[];

                  return CheckboxListTile(
                    value: selectedOptions.contains(value),
                    onChanged: (selected) {
                      _toggleMultipleAnswer(
                        questionId,
                        value,
                        selected ?? false,
                      );
                    },
                    activeColor: primaryColor,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                    title: Text(
                      label,
                      style: const TextStyle(fontSize: 13, color: textColor),
                    ),
                  );
                }),

              // TEXT ANSWER
              if (answerType == 'text')
                TextFormField(
                  key: ValueKey('text_$questionId'),
                  initialValue: _answers[questionId] is String
                      ? _answers[questionId] as String
                      : '',
                  maxLines: 4,
                  maxLength: 2000,
                  onChanged: (value) {
                    _updateTextAnswer(questionId, value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Write your answer here...',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: backgroundColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: primaryColor),
                    ),
                  ),
                ),

              if (!['single', 'multiple', 'text'].contains(answerType))
                Text(
                  'Unsupported answer type: $answerType',
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // CATEGORY SECTION
  // ==========================================

  Widget _buildCategory(
    String category,
    List<Map<String, dynamic>> questions,
    int startIndex,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 14),
          child: Row(
            children: [
              Container(
                width: 5,
                height: 24,
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Text(
                '${questions.length} questions',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
              ),
            ],
          ),
        ),

        ...List.generate(
          questions.length,
          (index) => _buildQuestionCard(questions[index], startIndex + index),
        ),
      ],
    );
  }

  // ==========================================
  // SAVE BUTTON
  // ==========================================

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveBlueprint,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          disabledBackgroundColor: primaryColor.withValues(alpha: 0.5),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: _isSaving
            ? const SizedBox(
                width: 23,
                height: 23,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.save_outlined),
                  SizedBox(width: 10),
                  Text(
                    'Save My Blueprint',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
      ),
    );
  }

  // ==========================================
  // LOADING SCREEN
  // ==========================================

  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator(color: primaryColor));
  }

  // ==========================================
  // ERROR SCREEN
  // ==========================================

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 55, color: Colors.grey),

            const SizedBox(height: 15),

            const Text(
              'Unable to load your Blueprint',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              _errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _loadBlueprint,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.requiredForOnboarding,
      child: Scaffold(
        backgroundColor: backgroundColor,

        appBar: AppBar(
          backgroundColor: backgroundColor,
          elevation: 0,
          automaticallyImplyLeading: false,
          leading: widget.requiredForOnboarding
              ? null
              : IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: textColor,
                    size: 20,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
          title: const Text(
            'Connection Blueprint',
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        body: _isLoading
            ? _buildLoading()
            : _errorMessage != null
            ? _buildError()
            : _questions.isEmpty
            ? const Center(child: Text('No Blueprint questions available yet.'))
            : RefreshIndicator(
                color: primaryColor,
                onRefresh: _loadBlueprint,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
                  children: [
                    _buildIntroduction(),

                    const SizedBox(height: 20),

                    _buildProgress(),

                    ..._groupedQuestions.entries.toList().asMap().entries.map((
                      entry,
                    ) {
                      final index = entry.key;
                      final category = entry.value.key;
                      final questions = entry.value.value;

                      final startIndex = _groupedQuestions.entries
                          .take(index)
                          .fold<int>(
                            0,
                            (total, item) => total + item.value.length,
                          );

                      return _buildCategory(category, questions, startIndex);
                    }),

                    const SizedBox(height: 20),

                    _buildSaveButton(),

                    const SizedBox(height: 15),

                    Center(
                      child: Text(
                        widget.requiredForOnboarding
                            ? 'Complete all required questions to continue to Senova.'
                            : 'Your answers are saved securely to your Blueprint.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
