import 'package:flutter/material.dart';

/// Utility class to map icon names (String) to IconData.
class IconMapper {
  /// Returns the IconData corresponding to the given [iconName].
  /// Returns `null` if the name is not a known Material Icon key (likely an Emoji).
  static IconData? getIconFromName(String? iconName) {
    if (iconName == null || iconName.isEmpty) {
      return null;
    }

    // Basic mapping - Should match keys if used legacy.
    // If it's an Emoji, this will return null, allowing the UI to render Text(emoji).
    switch (iconName.toLowerCase()) {
      case 'comida':
      case 'restaurant':
        return Icons.restaurant;
      case 'transporte':
      case 'directions_car':
        return Icons.directions_car;
      case 'casa':
      case 'home':
        return Icons.home;
      case 'entretenimiento':
      case 'movie':
        return Icons.movie;
      case 'salud':
      case 'local_hospital':
        return Icons.local_hospital;
      case 'educacion':
      case 'school':
        return Icons.school;
      case 'banco':
      case 'account_balance':
        return Icons.account_balance;
      case 'regalo':
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'work':
        return Icons.work;
      case 'pets':
        return Icons.pets;
      case 'travel':
      case 'flight':
        return Icons.flight;

      // Tech / Brands (Future Proofing for Payees)
      case 'netflix':
        return Icons.tv; // Placeholder for brand
      case 'amazon':
        return Icons.shopping_bag; // Placeholder
      case 'spotify':
        return Icons.music_note; // Placeholder
      case 'youtube':
        return Icons.play_circle_filled;

      default:
        return null;
    }
  }
}
