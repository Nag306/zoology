

import 'package:flutter/material.dart';
import 'package:sundaymath/globleList.dart';
import 'package:sundaymath/google_sheet_API.dart';
import 'package:sundaymath/model/question_model.dart';


class MathTeacherPage extends StatefulWidget {
  const MathTeacherPage({super.key});

  @override
  State<MathTeacherPage> createState() => _TeacherPageState();
}

class _TeacherPageState extends State<MathTeacherPage> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _questionImageController = TextEditingController();
  final List<TextEditingController> _optionControllers =
      List.generate(4, (_) => TextEditingController());
  int _correctAnswerIndex = 0;

  void _addQuestion() async {
    if (_formKey.currentState!.validate()) {
      final question = Question(
        questionLatex: convertToLatexMathOnly(_questionController.text),
        optionsLatex:
            _optionControllers.map((c) => convertToLatexMathOnly(c.text)).toList(),
        correctIndex: _correctAnswerIndex,
        imageAsset: _questionImageController.text.isNotEmpty
            ? _questionImageController.text
            : null,
      );

      await insertQuestionToSheet(question); // <-- make sure this exists in your Google API

      setState(() {
        questionBank.add(question);
        _questionController.clear();
        _questionImageController.clear();
        for (var c in _optionControllers) {
          c.clear();
        }
        _correctAnswerIndex = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Question Added!")),
      );
    }
  }

  String convertToLatexMathOnly(String input) {
    input = input.replaceAll('\$', '');

    input = input
        .replaceAll('⋅', '*')
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('π', 'pi')
        .replaceAll('−', '-')
        .replaceAll('⁄', '/')
        .replaceAll('->', r'\rightarrow')
        .replaceAll('<-', r'\leftarrow')
        .replaceAll('=>', r'\Rightarrow')
        .replaceAll('<=', r'\Leftarrow')
        .replaceAll('⁰', '0')
        .replaceAll('¹', '1')
        .replaceAll('²', '^2')
        .replaceAll('³', '^3')
        .replaceAll('⁴', '^4')
        .replaceAll('⁵', '^5')
        .replaceAll('⁶', '^6')
        .replaceAll('⁷', '^7')
        .replaceAll('⁸', '^8')
        .replaceAll('⁹', '^9');

    final replacements = {
      'pi': r'\pi',
      'theta': r'\theta',
      'infty': r'\infty',
      'sqrt': r'\sqrt',
      'sin': r'\sin',
      'cos': r'\cos',
      'tan': r'\tan',
      'log': r'\log',
      'ln': r'\ln',
    };

    replacements.forEach((key, value) {
      input = input.replaceAllMapped(RegExp(r'\b' + key + r'\b'), (_) => value);
    });

    input = input.replaceAllMapped(RegExp(r'([a-zA-Z])(\d+)'), (m) => '${m[1]}_{${m[2]}}');
    input = input.replaceAllMapped(RegExp(r'\^\((.*?)\)'), (m) => '^{' + m[1]! + '}');
    input = input.replaceAllMapped(RegExp(r'\^([a-zA-Z0-9])'), (m) => '^{' + m[1]! + '}');
    input = input.replaceAllMapped(
      RegExp(r'\(([^()]+)\)\s*/\s*\(([^()]+)\)'),
      (m) => r'\frac{' + m[1]! + '}{' + m[2]! + '}',
    );
    input = input.replaceAllMapped(
      RegExp(r'([a-zA-Z0-9\^\{\}\\\.]+)\s*/\s*([a-zA-Z0-9\^\{\}\\\.]+)'),
      (m) => r'\frac{' + m[1]! + '}{' + m[2]! + '}',
    );
    input = input.replaceAllMapped(RegExp(r'\\sqrt\((.*?)\)'), (m) => r'\sqrt{' + m[1]! + '}');
    input = input.replaceAllMapped(RegExp(r'(\d)([a-zA-Z\\])'), (m) => '${m[1]}\\cdot ${m[2]}');
    input = input.replaceAll('*', r'\cdot ');

    return input.trim();
  }

  Widget previewImage(String path, double height) {
    if (path.isEmpty) return const SizedBox();
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        height: height,
        errorBuilder: (_, __, ___) =>
            const Text("⚠ Invalid image URL", style: TextStyle(color: Colors.red)),
      );
    } else {
      return Image.asset(
        path,
        height: height,
        errorBuilder: (_, __, ___) =>
            const Text("⚠ Invalid asset path", style: TextStyle(color: Colors.red)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFEFEF),
      appBar: AppBar(
        title: const Text(
          "Teacher Mode",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: SingleChildScrollView(
  child: Center(
    child: Container(
      width: MediaQuery.of(context).size.width > 520 ? 500 : double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF2FF), Color(0xFFD0D7EC)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Question:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _questionController,
              decoration: const InputDecoration(
                labelText: "Enter question",
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              validator: (value) =>
                  value!.isEmpty ? "Enter question" : null,
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _questionImageController,
              decoration: const InputDecoration(
                labelText: "Image for Question (optional)",
                hintText: "e.g. https://... or assets/images/q1.png",
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            previewImage(_questionImageController.text, 100),
            const Divider(height: 30),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Options:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(4, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextFormField(
                  controller: _optionControllers[index],
                  decoration: InputDecoration(
                    labelText: "Option ${index+1}",
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              value: _correctAnswerIndex,
              decoration: const InputDecoration(
                labelText: "Select Correct Answer",
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              items: List.generate(
                4,
                (index) => DropdownMenuItem(
                  value: index,
                  child: Text("Correct: Option ${index + 1}"),
                ),
              ),
              onChanged: (val) =>
                  setState(() => _correctAnswerIndex = val!),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _addQuestion,
              icon: const Icon(Icons.add),
              label: const Text("Add Question"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
),

    );
  }
}

