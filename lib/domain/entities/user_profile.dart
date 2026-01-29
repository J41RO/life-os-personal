import 'package:equatable/equatable.dart';

enum PrivacyLevel { public, private }

class UserProfile extends Equatable {
  final String id;
  final String? googleId;
  final String name;
  final String? email;
  final DateTime? birthDate;
  final String currency;
  final PrivacyLevel privacyLevel;
  final bool isFounder;

  const UserProfile({
    required this.id,
    this.googleId,
    required this.name,
    this.email,
    this.birthDate,
    required this.currency,
    required this.privacyLevel,
    this.isFounder = false,
  });

  @override
  List<Object?> get props => [
    id,
    googleId,
    name,
    email,
    birthDate,
    currency,
    privacyLevel,
    isFounder,
  ];
  UserProfile copyWith({
    String? id,
    String? googleId,
    String? name,
    String? email,
    DateTime? birthDate,
    String? currency,
    PrivacyLevel? privacyLevel,
    bool? isFounder,
  }) {
    return UserProfile(
      id: id ?? this.id,
      googleId: googleId ?? this.googleId,
      name: name ?? this.name,
      email: email ?? this.email,
      birthDate: birthDate ?? this.birthDate,
      currency: currency ?? this.currency,
      privacyLevel: privacyLevel ?? this.privacyLevel,
      isFounder: isFounder ?? this.isFounder,
    );
  }
}
