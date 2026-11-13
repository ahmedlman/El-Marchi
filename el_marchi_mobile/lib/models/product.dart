import 'package:flutter/material.dart';

class Product {
  final int id;
  final int wholesalerId;
  final String nameAr;
  final String nameFr;
  final String emoji;
  final double price;
  final String unit;
  final Color color;
  final String category;
  final String description;
  final String city;
  final double availableQuantity;
  final bool isActive;
  final String? imageUrl;

  const Product({
    this.id = 0,
    this.wholesalerId = 0,
    required this.nameAr,
    required this.nameFr,
    required this.emoji,
    required this.price,
    required this.unit,
    required this.color,
    required this.category,
    this.description = '',
    this.city = '',
    this.availableQuantity = 0,
    this.isActive = true,
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Parse names safely
    final nameFr =
        json['name_fr']?.toString() ?? json['name']?.toString() ?? 'Produit';
    final nameAr =
        json['name_ar']?.toString() ?? (nameFr == 'Tomate' ? 'طماطم' : nameFr);

    final rawCategory = (json['category']?.toString() ?? '').toLowerCase();

    final String category;
    switch (rawCategory) {
      case 'legumes':
      case 'vegetables':
        category = 'vegetables';
        break;
      case 'fruits':
        category = 'fruits';
        break;
      case 'food':
      case 'epicerie':
        category = 'food';
        break;
      default:
        category = 'other';
    }

    // Default emoji & color based on category
    String defaultEmoji = '📦';
    Color defaultColor = Colors.green.shade100;

    switch (category) {
      case 'vegetables':
        defaultEmoji = '🥬';
        defaultColor = Colors.green.shade100;
        break;
      case 'fruits':
        defaultEmoji = '🍎';
        defaultColor = Colors.orange.shade100;
        break;
      case 'food':
        defaultEmoji = '🛍️';
        defaultColor = Colors.amber.shade100;
        break;
      default:
        defaultEmoji = '📦';
        defaultColor = Colors.grey.shade200;
    }

    return Product(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      wholesalerId: int.tryParse(json['wholesaler_id']?.toString() ?? '') ?? 0,
      nameAr: nameAr,
      nameFr: nameFr,
      emoji: json['emoji']?.toString() ?? defaultEmoji,
      price: (json['price_per_unit'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit']?.toString() ?? '',
      color: defaultColor,
      category: category,
      description: json['description']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      imageUrl: json['image_url']?.toString(),
      availableQuantity:
          (json['available_quantity'] as num?)?.toDouble() ?? 0.0,
      isActive: json['is_active'] is bool
          ? json['is_active']
          : (json['is_active'] == 1 ||
                json['is_active']?.toString().toLowerCase() == 'true'),
    );
  }
}
