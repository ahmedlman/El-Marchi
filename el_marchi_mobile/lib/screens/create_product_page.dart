import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api_config.dart';
import '../l10n/app_localizations.dart';
import '../models/product.dart';
import '../services/api_service.dart';

Future<void> saveProductWithOptionalImage({
  required File? image,
  required Future<String> Function(File) uploadImage,
  required Future<void> Function(String? imageUrl) saveProduct,
}) async {
  final imageUrl = image == null ? null : await uploadImage(image);
  await saveProduct(imageUrl);
}

class CreateProductPage extends StatefulWidget {
  final Product? product;

  const CreateProductPage({super.key, this.product});

  @override
  State<CreateProductPage> createState() => _CreateProductPageState();
}

class _CreateProductPageState extends State<CreateProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();

  String _category = 'vegetables';
  String _unit = 'kg';
  File? _image;
  bool _isSaving = false;
  String? _errorMessage;
  String? _imageRequiredError;

  AppLocalizations get l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    if (product == null) return;

    _nameController.text = product.nameFr;
    _descriptionController.text = product.description;
    _cityController.text = product.city;
    _priceController.text = product.price.toStringAsFixed(3);
    _quantityController.text = product.availableQuantity.toString();
    _category = product.category;
    _unit = product.unit;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        final file = File(image.path);
        await ApiService.validateProductImage(file); // throws if invalid
        if (!mounted) return;
        setState(() {
          _image = file;
          _imageRequiredError = null;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = l10n.selectImageError(
          e.toString().replaceFirst('Exception: ', ''),
        );
      });
    }
  }

  String? _validateRequiredText(String? value, String label) {
    if ((value ?? '').trim().length < 2) {
      return l10n.minTwoChars(label);
    }
    return null;
  }

  String? _validateNumber(String? value, {required bool mustBePositive}) {
    final number = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    if (number == null || !number.isFinite) {
      return l10n.invalidNumber;
    }
    if (mustBePositive && number <= 0) {
      return l10n.greaterThanZero;
    }
    if (!mustBePositive && number < 0) {
      return l10n.nonNegative;
    }
    return null;
  }

  Future<void> _saveProduct() async {
    final formIsValid = _formKey.currentState!.validate();
    final imageIsMissing = widget.product == null && _image == null;
    if (imageIsMissing) {
      setState(() {
        _imageRequiredError = l10n.productImageRequired;
      });
    }
    if (!formIsValid || imageIsMissing) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final product = widget.product;
      final name = _nameController.text.trim();
      final pricePerUnit = double.parse(
        _priceController.text.trim().replaceAll(',', '.'),
      );
      final availableQuantity = double.parse(
        _quantityController.text.trim().replaceAll(',', '.'),
      );
      final city = _cityController.text.trim();
      final description = _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim();

      await saveProductWithOptionalImage(
        image: _image,
        uploadImage: ApiService.uploadProductImage,
        saveProduct: (imageUrl) async {
          if (product == null) {
            await ApiService.createProduct(
              name: name,
              category: _category,
              unit: _unit,
              pricePerUnit: pricePerUnit,
              availableQuantity: availableQuantity,
              city: city,
              description: description,
              imageUrl: imageUrl,
            );
          } else {
            await ApiService.updateProduct(
              productId: product.id,
              name: name,
              category: _category,
              unit: _unit,
              pricePerUnit: pricePerUnit,
              availableQuantity: availableQuantity,
              city: city,
              description: description,
              imageUrl: imageUrl,
            );
          }
        },
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e is ProductImageUploadException
            ? '${l10n.productImageUploadFailed(e.statusCode)}'
                  '${e.detail == null ? '' : '\n${e.detail}'}'
            : e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product == null ? strings.addProduct : strings.editProduct,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildImagePicker(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: strings.productName,
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  _validateRequiredText(value, strings.productName),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: InputDecoration(
                labelText: strings.category,
                border: OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: 'vegetables',
                  child: Text(strings.vegetables),
                ),
                DropdownMenuItem(value: 'fruits', child: Text(strings.fruits)),
                DropdownMenuItem(value: 'food', child: Text(strings.food)),
                DropdownMenuItem(value: 'other', child: Text(strings.other)),
              ],
              onChanged: _isSaving
                  ? null
                  : (value) {
                      if (value != null) setState(() => _category = value);
                    },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 4,
              maxLength: 2000,
              decoration: InputDecoration(
                labelText: strings.descriptionOptional,
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _unit,
              decoration: InputDecoration(
                labelText: strings.saleUnit,
                border: OutlineInputBorder(),
              ),
              items: [
                if (!{'kg', 'g', 'pièce', 'L', 'paquet'}.contains(_unit))
                  DropdownMenuItem(value: _unit, child: Text(_unit)),
                DropdownMenuItem(value: 'kg', child: Text(strings.kilogram)),
                DropdownMenuItem(value: 'g', child: Text(strings.gram)),
                DropdownMenuItem(value: 'pièce', child: Text(strings.piece)),
                DropdownMenuItem(value: 'L', child: Text(strings.liter)),
                DropdownMenuItem(
                  value: 'paquet',
                  child: Text(strings.packageUnit),
                ),
              ],
              onChanged: _isSaving
                  ? null
                  : (value) {
                      if (value != null) setState(() => _unit = value);
                    },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: strings.pricePerUnit,
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  _validateNumber(value, mustBePositive: true),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _quantityController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: strings.availableQuantity,
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  _validateNumber(value, mustBePositive: false),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _cityController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: strings.city,
                border: OutlineInputBorder(),
              ),
              validator: (value) => _validateRequiredText(value, strings.city),
            ),
            if (_imageRequiredError != null) ...[
              const SizedBox(height: 14),
              Text(
                _imageRequiredError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 14),
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveProduct,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_isSaving ? strings.saving : strings.save),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    final strings = l10n;
    final existingImageUrl = widget.product?.imageUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(_image!, height: 190, fit: BoxFit.cover),
          ),
        if (_image == null &&
            existingImageUrl != null &&
            existingImageUrl.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              ApiConfig.resolveServerUrl(existingImageUrl),
              height: 190,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox(
                height: 190,
                child: Center(child: Icon(Icons.image_not_supported)),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: _isSaving ? null : _pickImage,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(
            _image == null ? strings.selectPhoto : strings.changePhoto,
          ),
        ),
      ],
    );
  }
}
