import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  final List<String> _availableSubjects = [
    'Physics',
    'Computer Science',
    'English',
    'Biology',
    'Mathematics'
  ];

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
        try {
          loadedQuestions.add(
            QuizQuestion.fromFirestore(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          );
        } catch (e) {
          print('Error parsing document ${doc.id}: $e');
        }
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
        final subject = data['subject'];
        if (subject != null && subject is String && subject.isNotEmpty) {
          uniqueSubjects.add(subject);
        }
      }

      final subjectsList = uniqueSubjects.toList();

      setState(() {
        _subjects = subjectsList;
        if (!_subjects.contains(_selectedSubject)) {
          _selectedSubject = 'All';
        }
      });
    } catch (e) {
      print('Error loading subjects: $e');
      setState(() {
        _subjects = ['All'];
        _selectedSubject = 'All';
      });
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
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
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
      backgroundColor: const Color(0xFFF7F3FF),
      body: Column(
        children: [
          // HEADER
          // HEADER (FIXED)
          SafeArea(
            bottom: false, // protect top only
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4F6CFF), Color(0xFF9C4DFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: widget.onBack,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      const Expanded(
                        child: Text(
                          'Question Bank',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'Manage and organize your quiz questions',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 5,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: 'Search questions...',
                              prefixIcon: Container(
                                margin: const EdgeInsets.only(left: 4),
                                child: Icon(Icons.search_rounded,
                                    color: Colors.grey[600], size: 22),
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 16,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                icon: Icon(Icons.clear_rounded,
                                    color: Colors.grey[600]),
                                onPressed: () {
                                  setState(() {
                                    _searchController.clear();
                                  });
                                },
                              )
                                  : null,
                            ),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey[300]!,
                                    width: 1,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedSubject,
                                    isExpanded: true,
                                    items: _buildSubjectDropdownItems(),
                                    onChanged: (value) {
                                      if (value != null) {
                                        setState(() {
                                          _selectedSubject = value;
                                        });
                                      }
                                    },
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 14,
                                    ),
                                    icon: Icon(Icons.arrow_drop_down,
                                        color: Colors.grey[600]),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey[300]!,
                                    width: 1,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedDifficulty,
                                    isExpanded: true,
                                    items: _buildDifficultyDropdownItems(),
                                    onChanged: (value) {
                                      if (value != null) {
                                        setState(() {
                                          _selectedDifficulty = value;
                                        });
                                      }
                                    },
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 14,
                                    ),
                                    icon: Icon(Icons.arrow_drop_down,
                                        color: Colors.grey[600]),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_filteredQuestions.length} Questions',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[900],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Filtered by ${_selectedSubject != 'All' ? _selectedSubject : 'All Subjects'} • ${_selectedDifficulty != 'All' ? _selectedDifficulty : 'All Difficulties'}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => _showAddEditQuestionDialog(),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF2563EB).withOpacity(0.3),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(12),
                            child: const Row(
                              children: [
                                Icon(Icons.add, color: Colors.white, size: 20),
                                SizedBox(width: 6),
                                Text(
                                  'Add Question',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _filteredQuestions.isEmpty
                        ? Center(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 5,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.quiz, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              _searchController.text.isNotEmpty
                                  ? 'No questions found for "${_searchController.text}"'
                                  : 'No questions found',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _searchController.text.isNotEmpty
                                  ? 'Try a different search term'
                                  : 'Tap "Add Question" to create your first question',
                              style: TextStyle(color: Colors.grey[500], fontSize: 12),
                            ),
                          ],
                        ),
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
            ),
          ),
        ],
      ),
    );
  }

  List<DropdownMenuItem<String>> _buildSubjectDropdownItems() {
    Set<String> allSubjects = {'All'};

    for (final subject in _subjects) {
      if (subject != 'All' && subject.isNotEmpty) {
        allSubjects.add(subject);
      }
    }

    for (final subject in _availableSubjects) {
      allSubjects.add(subject);
    }

    final items = <DropdownMenuItem<String>>[];

    for (final subject in allSubjects.toList()..sort()) {
      if (subject.isNotEmpty) {
        items.add(
          DropdownMenuItem(
            value: subject,
            child: Text(
              subject,
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: 14,
              ),
            ),
          ),
        );
      }
    }

    return items;
  }

  List<DropdownMenuItem<String>> _buildDifficultyDropdownItems() {
    const difficulties = ['All', 'Easy', 'Medium', 'Hard'];
    return difficulties.map((diff) {
      return DropdownMenuItem(
        value: diff,
        child: Text(
          diff,
          style: TextStyle(
            color: Colors.grey[800],
            fontSize: 14,
          ),
        ),
      );
    }).toList();
  }

  Widget _buildQuestionCard(QuizQuestion question) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(20),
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
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[900],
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
                      icon: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.more_vert, size: 20, color: Colors.grey[600]),
                      ),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 20, color: Colors.blue),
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
                                String.fromCharCode(65 + idx),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: idx == question.correctAnswer
                                      ? Colors.green
                                      : Colors.grey[600],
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        question.subject,
                        style: TextStyle(
                          color: Colors.blue[800],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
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

    List<String> availableSubjects = List.from(_availableSubjects)..sort();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(isEditing ? 'Edit Question' : 'Add New Question'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
                          items: _buildDifficultyDialogItems(),
                          onChanged: (value) {
                            setState(() => selectedDifficulty = value!);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextField(
                        controller: questionController,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: const InputDecoration(
                          hintText: 'Enter your question here...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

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
                              child: Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: TextField(
                                  controller: optionControllers[index],
                                  maxLines: null,
                                  expands: true,
                                  textAlignVertical: TextAlignVertical.top,
                                  decoration: InputDecoration(
                                    hintText: 'Option ${String.fromCharCode(65 + index)}',
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.all(12),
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

                    if (selectedCorrectAnswer == null) {
                      _showError('Please select the correct answer');
                      return;
                    }

                    final correctAnswer = selectedCorrectAnswer!;
                    if (correctAnswer < 0 || correctAnswer >= optionControllers.length) {
                      _showError('Invalid correct answer selection');
                      return;
                    }

                    if (optionControllers[correctAnswer].text.isEmpty) {
                      _showError('The correct answer option cannot be empty');
                      return;
                    }

                    if (!_availableSubjects.contains(selectedSubject)) {
                      _showError('Please select a valid subject from the list');
                      return;
                    }

                    try {
                      final questionData = {
                        'question': questionController.text,
                        'options': optionControllers.map((c) => c.text).toList(),
                        'correctAnswer': correctAnswer,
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
                      _loadQuestions();
                      _loadSubjects();

                      if (mounted) {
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
                      }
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

  List<DropdownMenuItem<String>> _buildDifficultyDialogItems() {
    const difficulties = ['Easy', 'Medium', 'Hard'];
    return difficulties.map((diff) {
      return DropdownMenuItem(
        value: diff,
        child: Text(diff),
      );
    }).toList();
  }
}