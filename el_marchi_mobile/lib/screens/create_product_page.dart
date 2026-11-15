import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../api_config.dart';
import '../models/product.dart';
import '../services/api_service.dart';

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
        setState(() => _image = File(image.path));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Impossible de sélectionner l’image : $e';
      });
    }
  }

  String? _validateRequiredText(String? value, String label) {
    if ((value ?? '').trim().length < 2) {
      return '$label doit contenir au moins 2 caractères';
    }
    return null;
  }

  String? _validateNumber(String? value, {required bool mustBePositive}) {
    final number = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    if (number == null || !number.isFinite) {
      return 'Saisissez un nombre valide';
    }
    if (mustBePositive && number <= 0) {
      return 'La valeur doit être supérieure à zéro';
    }
    if (!mustBePositive && number < 0) {
      return 'La quantité ne peut pas être négative';
    }
    return null;
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final imageUrl = _image == null
          ? null
          : await ApiService.uploadProductImage(_image!);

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

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product == null ? 'Ajouter un produit' : 'Modifier le produit',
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
              decoration: const InputDecoration(
                labelText: 'Nom du produit',
                border: OutlineInputBorder(),
              ),
              validator: (value) => _validateRequiredText(value, 'Le nom'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Catégorie',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'vegetables', child: Text('Légumes')),
                DropdownMenuItem(value: 'fruits', child: Text('Fruits')),
                DropdownMenuItem(value: 'food', child: Text('Épicerie')),
                DropdownMenuItem(value: 'other', child: Text('Autre')),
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
              decoration: const InputDecoration(
                labelText: 'Description (facultative)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _unit,
              decoration: const InputDecoration(
                labelText: 'Unité de vente',
                border: OutlineInputBorder(),
              ),
              items: [
                if (!{'kg', 'g', 'pièce', 'L', 'paquet'}.contains(_unit))
                  DropdownMenuItem(value: _unit, child: Text(_unit)),
                const DropdownMenuItem(
                  value: 'kg',
                  child: Text('Kilogramme (kg)'),
                ),
                const DropdownMenuItem(value: 'g', child: Text('Gramme (g)')),
                const DropdownMenuItem(value: 'pièce', child: Text('Pièce')),
                const DropdownMenuItem(value: 'L', child: Text('Litre (L)')),
                const DropdownMenuItem(value: 'paquet', child: Text('Paquet')),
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
              decoration: const InputDecoration(
                labelText: 'Prix par unité (DT)',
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
              decoration: const InputDecoration(
                labelText: 'Quantité disponible',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  _validateNumber(value, mustBePositive: false),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _cityController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Ville',
                border: OutlineInputBorder(),
              ),
              validator: (value) => _validateRequiredText(value, 'La ville'),
            ),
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
              label: Text(_isSaving ? 'Enregistrement...' : 'Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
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
            _image == null ? 'Choisir une photo' : 'Changer la photo',
          ),
        ),
      ],
    );
  }
}
