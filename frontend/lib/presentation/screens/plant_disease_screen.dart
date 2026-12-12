import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constant/app_colors.dart';
import '../../core/models/plant_disease_prediction.dart';
import '../../core/services/plant_disease_service.dart';
import '../../widgets/responsive_content.dart';

class PlantDiseaseScreen extends StatefulWidget {
  const PlantDiseaseScreen({super.key});

  @override
  State<PlantDiseaseScreen> createState() => _PlantDiseaseScreenState();
}

class _PlantDiseaseScreenState extends State<PlantDiseaseScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final PlantDiseaseService _service = PlantDiseaseService();
  XFile? _selectedImage;
  Uint8List? _imageBytes;
  PlantDiseasePrediction? _prediction;
  String? _errorMessage;
  bool _isLoading = false;

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      appBar: AppBar(
        title: const Text('Plant Disease Checker'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 900,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Check a plant leaf',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryTextColor,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose a clear leaf photo to get a prediction from the plant '
                'disease classifier.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              Container(
                height: 260,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                clipBehavior: Clip.antiAlias,
                child: _imageBytes == null
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.eco_outlined,
                              size: 52,
                              color: AppColors.primaryAppColor,
                            ),
                            SizedBox(height: 8),
                            Text('Your leaf photo will appear here'),
                          ],
                        ),
                      )
                    : Image.memory(_imageBytes!, fit: BoxFit.contain),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _chooseImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  _selectedImage == null
                      ? 'Choose a leaf photo'
                      : 'Change photo',
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _isLoading || _selectedImage == null
                    ? null
                    : _classifyImage,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.search),
                label: Text(_isLoading ? 'Analyzing...' : 'Check for disease'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryAppColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                _buildError(_errorMessage!),
              ],
              if (_prediction != null) ...[
                const SizedBox(height: 16),
                _buildPrediction(_prediction!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _chooseImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (image == null || !mounted) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selectedImage = image;
        _imageBytes = bytes;
        _prediction = null;
        _errorMessage = null;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'Could not open photo: $error');
      }
    }
  }

  Future<void> _classifyImage() async {
    final image = _selectedImage;
    if (image == null || _isLoading) return;

    setState(() {
      _isLoading = true;
      _prediction = null;
      _errorMessage = null;
    });

    try {
      final result = await _service.predict(image);
      if (mounted) setState(() => _prediction = result);
    } catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildPrediction(PlantDiseasePrediction prediction) {
    final isHealthy = prediction.disease.toLowerCase().contains('healthy');
    final color = isHealthy ? AppColors.primaryAppColor : Colors.deepOrange;
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isHealthy ? Icons.check_circle_outline : Icons.info_outline,
                  color: color,
                ),
                const SizedBox(width: 8),
                Text(
                  isHealthy ? 'Healthy prediction' : 'Prediction',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              prediction.disease.replaceAll('_', ' '),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryTextColor,
              ),
            ),
            const SizedBox(height: 4),
            Text('Confidence: ${prediction.confidence.toStringAsFixed(2)}%'),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
