
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:sundaymath/globleList.dart';
import 'package:sundaymath/pages/resultPage.dart';

class QuizPage extends StatefulWidget {
  @override
  _QuizPageState createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int currentQuestion = 0;
  int score = 0;
  int? selectedAnswer;
  bool answered = false;

  void checkAnswer(int index) {
    if (!answered) {
      setState(() {
        selectedAnswer = index;
        answered = true;
        if (index == questionBank[currentQuestion].correctIndex) {
          score++;
        }
      });
    }
  }

  void nextQuestion() {
    if (currentQuestion < questionBank.length - 1) {
      setState(() {
        currentQuestion++;
        selectedAnswer = null;
        answered = false;
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultPage(
            score: score,
            total: questionBank.length,
          ),
        ),
      );
    }
  }

  Widget buildImage(String path) {
    if (path.startsWith("http")) {
      return Image.network(
        path,
        height: 150,
        errorBuilder: (_, __, ___) => const Text("Image not found"),
      );
    } else {
      return Image.asset(
        path,
        height: 150,
        errorBuilder: (_, __, ___) => const Text("Asset not found"),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (questionBank.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("No questions available.")),
      );
    }

    final question = questionBank[currentQuestion];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Zoology Quiz"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Expanded(
                // child:
                Text(
                  "Question ${currentQuestion + 1} of ${questionBank.length}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                
                const SizedBox(height: 12),

                /// ✅ Responsive Question LaTeX Display
                Container(
                    width: double.infinity,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Math.tex(
                        question.questionLatex,
                        //mathStyle: MathStyle.text,
                        textStyle: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),


                const SizedBox(height: 16),

                /// ✅ Optional Image
                if (question.imageAsset != null &&
                    question.imageAsset!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: buildImage(question.imageAsset!),
                  ),

                /// ✅ Options
                ...List.generate(4, (index) {
                  final isSelected = selectedAnswer == index;
                  final isCorrect = question.correctIndex == index;
                  Color color = Colors.grey[200]!;

                  if (answered) {
                    if (isSelected) {
                      color = isCorrect ? Colors.green : Colors.red;
                    } else if (isCorrect) {
                      color = Colors.green;
                    }
                  } else if (isSelected) {
                    color = Colors.deepPurple.withOpacity(0.2);
                  }

                  return GestureDetector(
                    onTap: () => checkAnswer(index),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.deepPurple
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            String.fromCharCode(65 + index) + '.  ',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Math.tex(
                                question.optionsLatex![index],
                                textStyle: const TextStyle(fontSize: 18),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 16),

                /// ✅ Next/Submit Button
                if (answered)
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: nextQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        currentQuestion == questionBank.length - 1
                            ? 'Submit'
                            : 'Next',
                        style: const TextStyle(fontSize: 16),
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
