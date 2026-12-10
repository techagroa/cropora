import 'dart:async';
import 'dart:convert';

import 'package:cropora/app_config.dart';
import 'package:cropora/core/models/plant_disease_prediction.dart';
import 'package:cropora/core/services/local_db_service.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class PlantDiseaseService {
  PlantDiseaseService({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const _maxImageBytes = 10 * 1024 * 1024;
  static const _requestTimeout = Duration(seconds: 90);

  final http.Client _client;
  final bool _ownsClient;

  Future<PlantDiseasePrediction> predict(XFile image) async {
    final baseUrl = AppConfig.plantDiseaseApiUrl.trim();
    if (baseUrl.isEmpty) {
      throw const PlantDiseaseApiException(
        'PLANT_DISEASE_API_URL is missing from the app configuration.',
      );
    }

    final baseUri = Uri.tryParse(baseUrl);
    if (baseUri == null ||
        !baseUri.hasAuthority ||
        (baseUri.scheme != 'http' && baseUri.scheme != 'https')) {
      throw const PlantDiseaseApiException(
        'PLANT_DISEASE_API_URL must be an HTTP or HTTPS URL.',
      );
    }

    final imageBytes = await image.readAsBytes();
    if (imageBytes.isEmpty) {
      throw const PlantDiseaseApiException('The selected image is empty.');
    }
    if (imageBytes.length > _maxImageBytes) {
      throw const PlantDiseaseApiException(
        'Choose an image smaller than 10 MB.',
      );
    }

    final endpoint = baseUri.replace(
      path: '${baseUri.path.replaceFirst(RegExp(r'/$'), '')}/api/predict',
      query: null,
      fragment: null,
    );
    final request = http.MultipartRequest('POST', endpoint)
      ..files.add(
        http.MultipartFile.fromBytes('file', imageBytes, filename: image.name),
      );

    try {
      final streamedResponse = await _client
          .send(request)
          .timeout(_requestTimeout);
      final response = await http.Response.fromStream(streamedResponse)
          .timeout(_requestTimeout);
      final body = jsonDecode(response.body);

      if (body is! Map<String, dynamic>) {
        throw const FormatException('Unexpected response from classifier.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = body['detail'];
        throw PlantDiseaseApiException(
          detail is String && detail.isNotEmpty
              ? detail
              : 'Classifier request failed (${response.statusCode}).',
        );
      }

      final prediction = PlantDiseasePrediction.fromJson(body);
      await LocalDbService.instance.insertScanRecord(
        disease: prediction.disease,
        confidence: prediction.confidence,
        classIndex: prediction.classIndex,
      );
      return prediction;
    } on TimeoutException {
      throw const PlantDiseaseApiException(
        'The classifier request timed out. Check the server and try again.',
      );
    } on http.ClientException catch (error) {
      throw PlantDiseaseApiException(
        'Could not reach the classifier: ${error.message}',
      );
    } on FormatException catch (error) {
      throw PlantDiseaseApiException(
        'Could not read the classifier response: ${error.message}',
      );
    }
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}

class PlantDiseaseApiException implements Exception {
  const PlantDiseaseApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
