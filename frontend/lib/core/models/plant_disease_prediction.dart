class PlantDiseasePrediction {
  const PlantDiseasePrediction({
    required this.disease,
    required this.confidence,
    required this.classIndex,
  });

  final String disease;
  final double confidence;
  final int classIndex;

  factory PlantDiseasePrediction.fromJson(Map<String, dynamic> json) {
    final disease = json['disease'];
    final confidence = json['confidence'];
    final classIndex = json['class_index'];

    if (json['success'] != true ||
        disease is! String ||
        disease.trim().isEmpty ||
        confidence is! num ||
        !confidence.isFinite ||
        confidence < 0 ||
        confidence > 100 ||
        classIndex is! int ||
        classIndex < 0) {
      throw const FormatException('The classifier returned an invalid result.');
    }

    return PlantDiseasePrediction(
      disease: disease,
      confidence: confidence.toDouble(),
      classIndex: classIndex,
    );
  }
}
