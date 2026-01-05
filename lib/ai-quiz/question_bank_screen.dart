// question_bank_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Add this import for Clipboard
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:se_lab_project/learning_materials/models.dart';
import 'package:se_lab_project/ai-quiz/quiz_question_model.dart';

class QuestionBankScreen extends StatefulWidget {
  final AppUser user;
  final VoidCallback onBack;

  const QuestionBankScreen({
    super.key,
    required this.user,
    required this.onBack,
  });

  @override
  State<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends State<QuestionBankScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<QuizQuestion> _questions = [];
  bool _isLoading = true;
  String _selectedSubject = 'All';
  String _selectedDifficulty = 'All';
  List<String> _subjects = ['All'];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
    _loadSubjects();
  }

  Future<void> _loadQuestions() async {
    try {
      setState(() => _isLoading = true);
      QuerySnapshot querySnapshot = await _firestore
          .collection('quiz_questions')
          .where('lecturerId', isEqualTo: widget.user.uid)
          .get();

      List<QuizQuestion> loadedQuestions = [];
      for (var doc in querySnapshot.docs) {
        loadedQuestions.add(
          QuizQuestion.fromFirestore(
            doc.data() as Map<String, dynamic>,
            doc.id,
          ),
        );
      }

      setState(() {
        _questions = loadedQuestions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to load questions: $e');
    }
  }

  Future<void> _loadSubjects() async {
    try {
      QuerySnapshot querySnapshot = await _firestore
          .collection('quiz_questions')
          .where('lecturerId', isEqualTo: widget.user.uid)
          .get();

      Set<String> uniqueSubjects = {'All'};
      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        uniqueSubjects.add(data['subject'] as String);
      }

      setState(() {
        _subjects = uniqueSubjects.toList();
      });
    } catch (e) {
      print('Error loading subjects: $e');
    }
  }

  Future<void> _deleteQuestion(String questionId) async {
    try {
      await _firestore.collection('quiz_questions').doc(questionId).delete();

      setState(() {
        _questions.removeWhere((q) => q.id == questionId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Question deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _showError('Failed to delete question: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showDeleteDialog(String questionId, String questionText) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Question'),
        content: Text('Are you sure you want to delete:\n"$questionText"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteQuestion(questionId);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  List<QuizQuestion> get _filteredQuestions {
    return _questions.where((question) {
      bool matchesSubject = _selectedSubject == 'All' ||
          question.subject == _selectedSubject;
      bool matchesDifficulty = _selectedDifficulty == 'All' ||
          question.difficulty == _selectedDifficulty;
      bool matchesSearch = _searchController.text.isEmpty ||
          question.question.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          question.subject.toLowerCase().contains(_searchController.text.toLowerCase());

      return matchesSubject && matchesDifficulty && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
        title: const Text('Question Bank'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // Filters and Search Section
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search questions...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Filters Row
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSubject,
                            items: _subjects.map((subject) {
                              return DropdownMenuItem(
                                value: subject,
                                child: Text(subject),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedSubject = value!;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedDifficulty,
                            items: ['All', 'Easy', 'Medium', 'Hard'].map((diff) {
                              return DropdownMenuItem(
                                value: diff,
                                child: Text(diff),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedDifficulty = value!;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Questions Count
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_filteredQuestions.length} Questions',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => _showAddEditQuestionDialog(),
                  icon: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // Questions List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredQuestions.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.quiz, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No questions found',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap + to add your first question',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: _filteredQuestions.length,
              itemBuilder: (context, index) {
                final question = _filteredQuestions[index];
                return _buildQuestionCard(question);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(QuizQuestion question) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    question.question,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showAddEditQuestionDialog(question: question);
                    } else if (value == 'delete') {
                      _showDeleteDialog(question.id, question.question);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Options
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: question.options.asMap().entries.map((entry) {
                int idx = entry.key;
                String option = entry.value;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: idx == question.correctAnswer
                              ? Colors.green.withOpacity(0.2)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: idx == question.correctAnswer
                                ? Colors.green
                                : Colors.grey.withOpacity(0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            String.fromCharCode(65 + idx), // A, B, C, D
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: idx == question.correctAnswer
                                  ? Colors.green
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          option,
                          style: TextStyle(
                            color: idx == question.correctAnswer
                                ? Colors.green
                                : Colors.grey[700],
                            fontWeight: idx == question.correctAnswer
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            // Tags
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getDifficultyColor(question.difficulty),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    question.difficulty,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    question.subject,
                    style: TextStyle(
                      color: Colors.blue[800],
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'hard':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Smart parser for copy-pasted questions
  Map<String, dynamic> _parsePastedQuestion(String text) {
    Map<String, dynamic> result = {
      'question': text.trim(),
      'options': ['', '', '', ''],
      'correctAnswer': null,
      'subject': 'Physics',
      'difficulty': 'Medium',
    };

    try {
      // Format 1: Question with [Correct: ...]
      if (text.contains('[Correct:')) {
        final questionEnd = text.indexOf('[Correct:');
        result['question'] = text.substring(0, questionEnd).trim();
        final correctStart = text.indexOf('[Correct:') + 9;
        final correctEnd = text.indexOf(']', correctStart);
        if (correctEnd != -1) {
          final correctText = text.substring(correctStart, correctEnd).trim();
          result['correctAnswer'] = _parseCorrectAnswer(correctText);
        }
      }

      // Format 2: Question with (Answer: ...)
      else if (text.contains('(Answer:')) {
        final questionEnd = text.indexOf('(Answer:');
        result['question'] = text.substring(0, questionEnd).trim();
        final answerStart = text.indexOf('(Answer:') + 8;
        final answerEnd = text.indexOf(')', answerStart);
        if (answerEnd != -1) {
          final answerText = text.substring(answerStart, answerEnd).trim();
          result['correctAnswer'] = _parseCorrectAnswer(answerText);
        }
      }

      // Format 3: Question with \nCorrect: ...
      else if (text.contains('\nCorrect:')) {
        final parts = text.split('\n');
        result['question'] = parts[0].trim();
        for (int i = 1; i < parts.length; i++) {
          if (parts[i].startsWith('Correct:')) {
            final answerText = parts[i].substring(8).trim();
            result['correctAnswer'] = _parseCorrectAnswer(answerText);
          }
        }
      }

      // Format 4: Multiple Choice with A), B), C), D)
      final optionRegex = RegExp(r'([A-D])\)\s*(.+?)(?=\s+[A-D]\)|$)', caseSensitive: false);
      final matches = optionRegex.allMatches(text);
      if (matches.length >= 2) {
        final options = List<String>.filled(4, '');
        for (final match in matches) {
          final optionLetter = match.group(1)?.toUpperCase() ?? '';
          final optionText = match.group(2)?.trim() ?? '';
          if (optionLetter.isNotEmpty) {
            final index = optionLetter.codeUnitAt(0) - 65; // A=0, B=1, C=2, D=3
            if (index >= 0 && index < 4) {
              options[index] = optionText;
            }
          }
        }
        result['options'] = options;

        // Try to extract correct answer if marked with *
        for (int i = 0; i < matches.length; i++) {
          final match = matches.elementAt(i);
          final optionText = match.group(2) ?? '';
          if (optionText.contains('*') || optionText.contains('✓') || optionText.contains('[Correct]')) {
            final optionLetter = match.group(1)?.toUpperCase() ?? '';
            if (optionLetter.isNotEmpty) {
              result['correctAnswer'] = optionLetter.codeUnitAt(0) - 65;
              // Clean the option text
              result['options'][optionLetter.codeUnitAt(0) - 65] =
                  optionText.replaceAll('*', '').replaceAll('✓', '').replaceAll('[Correct]', '').trim();
            }
          }
        }
      }

      // Format 5: JSON-like format
      else if (text.contains('"question"') && text.contains('"options"')) {
        try {
          // Simple parsing for common JSON-like formats
          if (text.contains('"question":')) {
            final qStart = text.indexOf('"question":') + 11;
            final qEnd = text.indexOf('",', qStart);
            if (qEnd != -1) {
              result['question'] = text.substring(qStart, qEnd).replaceAll('"', '').trim();
            }
          }

          if (text.contains('"options":')) {
            final optionsStart = text.indexOf('"options":') + 10;
            final optionsEnd = text.indexOf(']', optionsStart);
            if (optionsEnd != -1) {
              final optionsText = text.substring(optionsStart, optionsEnd + 1);
              // Simple array parsing
              final optionMatches = RegExp(r'"([^"]+)"').allMatches(optionsText);
              final options = <String>[];
              for (final match in optionMatches) {
                options.add(match.group(1)!);
              }
              for (int i = 0; i < options.length && i < 4; i++) {
                result['options'][i] = options[i];
              }
            }
          }

          if (text.contains('"correctAnswer":')) {
            final aStart = text.indexOf('"correctAnswer":') + 16;
            final aEnd = text.indexOf(RegExp(r'[,\}]'), aStart);
            if (aEnd != -1) {
              final answerText = text.substring(aStart, aEnd).replaceAll('"', '').trim();
              result['correctAnswer'] = _parseCorrectAnswer(answerText);
            }
          }
        } catch (e) {
          // If JSON parsing fails, continue with other formats
        }
      }

      // Try to detect subject from question text
      if (text.toLowerCase().contains('calculate') ||
          text.toLowerCase().contains('equation') ||
          text.toLowerCase().contains('integral') ||
          text.toLowerCase().contains('derivative')) {
        result['subject'] = 'Mathematics';
      } else if (text.toLowerCase().contains('physics') ||
          text.toLowerCase().contains('force') ||
          text.toLowerCase().contains('energy') ||
          text.toLowerCase().contains('velocity')) {
        result['subject'] = 'Physics';
      } else if (text.toLowerCase().contains('chemistry') ||
          text.toLowerCase().contains('molecule') ||
          text.toLowerCase().contains('reaction') ||
          text.toLowerCase().contains('element')) {
        result['subject'] = 'Chemistry';
      } else if (text.toLowerCase().contains('biology') ||
          text.toLowerCase().contains('cell') ||
          text.toLowerCase().contains('dna') ||
          text.toLowerCase().contains('organism')) {
        result['subject'] = 'Biology';
      }

    } catch (e) {
      print('Parsing error: $e');
    }

    return result;
  }

  int? _parseCorrectAnswer(String text) {
    // Try to parse as letter (A, B, C, D)
    if (text.length == 1) {
      final letter = text.toUpperCase();
      if (letter.codeUnitAt(0) >= 65 && letter.codeUnitAt(0) <= 68) {
        return letter.codeUnitAt(0) - 65; // A=0, B=1, C=2, D=3
      }
    }

    // Try to parse as number (0, 1, 2, 3)
    final num = int.tryParse(text);
    if (num != null && num >= 0 && num <= 3) {
      return num;
    }

    // Try to parse common answer formats
    final lowerText = text.toLowerCase();
    if (lowerText == 'a' || lowerText == 'option a') return 0;
    if (lowerText == 'b' || lowerText == 'option b') return 1;
    if (lowerText == 'c' || lowerText == 'option c') return 2;
    if (lowerText == 'd' || lowerText == 'option d') return 3;

    return null;
  }

  void _showAddEditQuestionDialog({QuizQuestion? question}) {
    final isEditing = question != null;

    TextEditingController questionController = TextEditingController(
      text: isEditing ? question!.question : '',
    );

    List<TextEditingController> optionControllers = [
      TextEditingController(text: isEditing && question!.options.length > 0 ? question.options[0] : ''),
      TextEditingController(text: isEditing && question!.options.length > 1 ? question.options[1] : ''),
      TextEditingController(text: isEditing && question!.options.length > 2 ? question.options[2] : ''),
      TextEditingController(text: isEditing && question!.options.length > 3 ? question.options[3] : ''),
    ];

    int? selectedCorrectAnswer = isEditing ? question!.correctAnswer : null;
    String selectedSubject = isEditing ? question!.subject : 'Physics';
    String selectedDifficulty = isEditing ? question!.difficulty : 'Medium';

    List<String> availableSubjects = _subjects.where((s) => s != 'All').toList();
    if (availableSubjects.isEmpty) {
      availableSubjects = ['Physics', 'Mathematics', 'Chemistry', 'Biology', 'Computer Science', 'English'];
    }

    // Add paste button functionality
    bool showPasteHelper = false;
    String pasteHelperText = '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  Text(isEditing ? 'Edit Question' : 'Add New Question'),
                  const Spacer(),
                  Tooltip(
                    message: 'Paste question in any format',
                    child: IconButton(
                      icon: const Icon(Icons.paste),
                      onPressed: () async {
                        final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
                        if (clipboardData?.text != null && clipboardData!.text!.isNotEmpty) {
                          final parsed = _parsePastedQuestion(clipboardData.text!);

                          // Update the form with parsed data
                          questionController.text = parsed['question'] as String;
                          selectedSubject = parsed['subject'] as String;

                          final parsedOptions = parsed['options'] as List<String>;
                          for (int i = 0; i < parsedOptions.length; i++) {
                            optionControllers[i].text = parsedOptions[i];
                          }

                          final parsedCorrectAnswer = parsed['correctAnswer'] as int?;
                          if (parsedCorrectAnswer != null) {
                            selectedCorrectAnswer = parsedCorrectAnswer;
                          }

                          // Show helper text
                          pasteHelperText = 'Question parsed successfully!';
                          showPasteHelper = true;

                          setState(() {});

                          // Hide helper after 3 seconds
                          Future.delayed(const Duration(seconds: 3), () {
                            if (mounted && showPasteHelper) {
                              setState(() {
                                showPasteHelper = false;
                              });
                            }
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Paste Helper
                    if (showPasteHelper)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                pasteHelperText,
                                style: const TextStyle(color: Colors.green),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () {
                                setState(() => showPasteHelper = false);
                              },
                            ),
                          ],
                        ),
                      ),

                    if (showPasteHelper) const SizedBox(height: 12),

                    // Paste Instructions
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.info, size: 16, color: Colors.blue),
                              SizedBox(width: 8),
                              Text(
                                'Paste Formats Supported:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '• What is 2+2? [Correct: 4]\n'
                                '• Capital of France? (Answer: Paris)\n'
                                '• A) Option A B) Option B*\n'
                                '• JSON: {"question": "...", "options": [...]}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Subject Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedSubject,
                          isExpanded: true,
                          items: availableSubjects.map((subject) {
                            return DropdownMenuItem(
                              value: subject,
                              child: Text(subject),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => selectedSubject = value!);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Difficulty Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedDifficulty,
                          isExpanded: true,
                          items: ['Easy', 'Medium', 'Hard'].map((diff) {
                            return DropdownMenuItem(
                              value: diff,
                              child: Text(diff),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => selectedDifficulty = value!);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Question TextField with paste button
                    TextField(
                      controller: questionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Question',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.paste),
                          onPressed: () async {
                            final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
                            if (clipboardData?.text != null && clipboardData!.text!.isNotEmpty) {
                              final text = clipboardData.text!;
                              questionController.text = text;
                              final parsed = _parsePastedQuestion(text);
                              if (parsed['question'] != text) {
                                questionController.text = parsed['question'] as String;
                                // Auto-fill options if detected
                                final parsedOptions = parsed['options'] as List<String>;
                                bool hasOptions = parsedOptions.any((opt) => opt.isNotEmpty);
                                if (hasOptions) {
                                  for (int i = 0; i < parsedOptions.length; i++) {
                                    optionControllers[i].text = parsedOptions[i];
                                  }
                                }
                                if (parsed['correctAnswer'] != null) {
                                  selectedCorrectAnswer = parsed['correctAnswer'] as int?;
                                }
                                selectedSubject = parsed['subject'] as String;
                                setState(() {});
                              }
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Options with Radio buttons
                    const Text('Options (Select the correct one):'),
                    const SizedBox(height: 12),
                    ...List.generate(4, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Radio<int?>(
                              value: index,
                              groupValue: selectedCorrectAnswer,
                              onChanged: (value) {
                                setState(() => selectedCorrectAnswer = value);
                              },
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: optionControllers[index],
                                decoration: InputDecoration(
                                  hintText: 'Option ${String.fromCharCode(65 + index)}',
                                  border: const OutlineInputBorder(),
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      optionControllers[index].clear();
                                      setState(() {});
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // Validate
                    if (questionController.text.isEmpty) {
                      _showError('Please enter a question');
                      return;
                    }

                    int filledOptions = 0;
                    for (int i = 0; i < optionControllers.length; i++) {
                      if (optionControllers[i].text.isNotEmpty) {
                        filledOptions++;
                      }
                    }

                    if (filledOptions < 2) {
                      _showError('Please fill at least 2 options');
                      return;
                    }

                    // FIXED: Check for null using != null instead of operators
                    if (selectedCorrectAnswer == null) {
                      _showError('Please select the correct answer');
                      return;
                    }

                    // FIXED: Check bounds after confirming it's not null
                    final correctAnswer = selectedCorrectAnswer!;
                    if (correctAnswer < 0 || correctAnswer >= optionControllers.length) {
                      _showError('Invalid correct answer selection');
                      return;
                    }

                    if (optionControllers[correctAnswer].text.isEmpty) {
                      _showError('The correct answer option cannot be empty');
                      return;
                    }

                    try {
                      final questionData = {
                        'question': questionController.text,
                        'options': optionControllers.map((c) => c.text).toList(),
                        'correctAnswer': correctAnswer, // Use the non-null value
                        'subject': selectedSubject,
                        'difficulty': selectedDifficulty,
                        'lecturerId': widget.user.uid,
                        'createdAt': FieldValue.serverTimestamp(),
                      };

                      if (isEditing) {
                        await _firestore
                            .collection('quiz_questions')
                            .doc(question!.id)
                            .update(questionData);
                      } else {
                        await _firestore
                            .collection('quiz_questions')
                            .add(questionData);
                      }

                      Navigator.pop(context);
                      _loadQuestions(); // Refresh the list

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEditing
                                ? 'Question updated successfully'
                                : 'Question added successfully',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      _showError('Failed to save question: $e');
                    }
                  },
                  child: Text(isEditing ? 'Update' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}