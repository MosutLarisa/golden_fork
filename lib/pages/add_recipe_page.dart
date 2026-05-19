import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';
import '../common/app_strings.dart';
import '../common/app_theme.dart';

class AddRecipePage extends StatefulWidget {
  const AddRecipePage({super.key});

  @override
  State<AddRecipePage> createState() => _AddRecipePageState();
}

class _AddRecipePageState extends State<AddRecipePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _durationController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();

  String _difficulty = AppStrings.difficultyEasy;
  String _selectedCategoryId = 'c3';
  File? _selectedImage;

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text(AppStrings.cameraOption),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text(AppStrings.galleryOption),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveForm() async {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      try {
        final ingredients = _ingredientsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final steps = _stepsController.text
            .split('.')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        String imagePath = _selectedImage != null
            ? _selectedImage!.path
            : 'assets/images/carbonara.jpg';

        await FirebaseFirestore.instance.collection('recipes').add({
          'title': _titleController.text.trim(),
          'image': imagePath,
          'duration': _durationController.text.trim(),
          'difficulty': _difficulty,
          'categoryId': _selectedCategoryId,
          'ingredients': ingredients,
          'steps': steps,
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          Navigator.pop(context);
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Eroare: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableCategories = AppCategories.list
        .where((cat) => cat.id != 'c1')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppStrings.addRecipeTitle,
          style: TextStyle(color: AppTheme.textDark),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _ImagePickerBox(
                selectedImage: _selectedImage,
                onTap: _showImageSourceDialog,
              ),
              const SizedBox(height: 25),

              _CustomInputField(
                controller: _titleController,
                label: AppStrings.recipeNameLabel,
              ),

              _DropdownSelector<String>(
                value: _selectedCategoryId,
                items: availableCategories.map((cat) {
                  return DropdownMenuItem(
                    value: cat.id,
                    child: Row(
                      children: [
                        Icon(cat.icon, color: cat.color),
                        const SizedBox(width: 10),
                        Text(cat.title),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedCategoryId = v!),
              ),

              _DropdownSelector<String>(
                value: _difficulty,
                items:
                    [
                          AppStrings.difficultyEasy,
                          AppStrings.difficultyMedium,
                          AppStrings.difficultyHard,
                        ]
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                onChanged: (v) => setState(() => _difficulty = v!),
              ),

              _CustomInputField(
                controller: _durationController,
                label: AppStrings.timeLabel,
              ),
              _CustomInputField(
                controller: _ingredientsController,
                label: AppStrings.ingredientsLabel,
                lines: 3,
              ),
              _CustomInputField(
                controller: _stepsController,
                label: AppStrings.stepsLabel,
                lines: 4,
              ),

              const SizedBox(height: 30),

              _SaveButton(onPressed: _saveForm),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// WIDGET-URI EXTRASE CA CLASE PRIVATE
// ============================================================================

class _ImagePickerBox extends StatelessWidget {
  final File? selectedImage;
  final VoidCallback onTap;

  const _ImagePickerBox({required this.selectedImage, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          // ignore: deprecated_member_use
          border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
        ),
        child: selectedImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.file(selectedImage!, fit: BoxFit.cover),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo, size: 40, color: AppTheme.primary),
                  SizedBox(height: 8),
                  Text(AppStrings.addPhotoText),
                ],
              ),
      ),
    );
  }
}

class _DropdownSelector<T> extends StatelessWidget {
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _DropdownSelector({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _CustomInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final int lines;

  const _CustomInputField({
    required this.controller,
    required this.label,
    this.lines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: lines,
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
        validator: (v) => v!.isEmpty ? AppStrings.fieldRequired : null,
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _SaveButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: const Text(
          AppStrings.saveToCloudBtn,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
