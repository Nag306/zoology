class Question {
  final String questionLatex;
  final List<String>? optionsLatex;
  //  final List<String>? optionImages;
  final int correctIndex;
  final String? imageAsset;

  Question({
    required this.questionLatex,
    this.optionsLatex,
    // this.optionImages,
    required this.correctIndex,
    this.imageAsset,
  });
}
