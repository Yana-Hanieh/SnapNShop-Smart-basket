/// The choices offered on the Preferences screen.
class PreferenceOptions {
  const PreferenceOptions({
    required this.allergens,
    required this.sensitivities,
    required this.dietRules,
    required this.plantBased,
    required this.health,
    required this.brands,
  });

  final List<String> allergens;
  final List<String> sensitivities;
  final List<String> dietRules;
  final List<String> plantBased;
  final List<String> health;
  final List<String> brands;
}

/// What a shopper avoids, prefers and wants to spend.
///
/// The sets may also hold entries the shopper typed in, which are not in
/// [PreferenceOptions].
class ShoppingProfile {
  const ShoppingProfile({
    this.avoided = const {},
    this.diet = const {},
    this.brands = const {},
    this.tripBudget = 50,
    this.suggestCheaper = true,
    this.minSavingsPercent = 10,
    this.budgetAlert = true,
  });

  /// Reads what [toJson] wrote. Missing values get their default.
  factory ShoppingProfile.fromJson(Map<String, dynamic> json) {
    const standard = ShoppingProfile();
    Set<String> names(String key) => {
      ...?(json[key] as List<dynamic>?)?.cast<String>(),
    };
    return ShoppingProfile(
      avoided: names('avoided'),
      diet: names('diet'),
      brands: names('brands'),
      // Kept within the sliders, which reject anything else.
      tripBudget: (json['tripBudget'] as int? ?? standard.tripBudget).clamp(
        minTripBudget,
        maxTripBudget,
      ),
      suggestCheaper:
          json['suggestCheaper'] as bool? ?? standard.suggestCheaper,
      minSavingsPercent:
          (json['minSavingsPercent'] as int? ?? standard.minSavingsPercent)
              .clamp(minSavings, maxSavings),
      budgetAlert: json['budgetAlert'] as bool? ?? standard.budgetAlert,
    );
  }

  static const minTripBudget = 15;
  static const maxTripBudget = 200;
  static const minSavings = 5;
  static const maxSavings = 30;

  /// Allergens and ingredient sensitivities.
  final Set<String> avoided;
  final Set<String> diet;
  final Set<String> brands;

  /// Target for one shopping trip, in dollars.
  final int tripBudget;
  final bool suggestCheaper;

  /// Cheaper alternatives are only suggested from this saving on.
  final int minSavingsPercent;

  /// Whether to warn at 80% of [tripBudget].
  final bool budgetAlert;

  Map<String, dynamic> toJson() => {
    'avoided': [...avoided],
    'diet': [...diet],
    'brands': [...brands],
    'tripBudget': tripBudget,
    'suggestCheaper': suggestCheaper,
    'minSavingsPercent': minSavingsPercent,
    'budgetAlert': budgetAlert,
  };

  ShoppingProfile copyWith({
    Set<String>? avoided,
    Set<String>? diet,
    Set<String>? brands,
    int? tripBudget,
    bool? suggestCheaper,
    int? minSavingsPercent,
    bool? budgetAlert,
  }) => ShoppingProfile(
    avoided: avoided ?? this.avoided,
    diet: diet ?? this.diet,
    brands: brands ?? this.brands,
    tripBudget: tripBudget ?? this.tripBudget,
    suggestCheaper: suggestCheaper ?? this.suggestCheaper,
    minSavingsPercent: minSavingsPercent ?? this.minSavingsPercent,
    budgetAlert: budgetAlert ?? this.budgetAlert,
  );
}
