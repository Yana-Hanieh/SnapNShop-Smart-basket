import 'package:snapnshop/models/shopping_profile.dart';

const samplePreferenceOptions = PreferenceOptions(
  allergens: [
    'Peanuts',
    'Tree Nuts',
    'Shellfish',
    'Dairy/Lactose',
    'Gluten',
    'Soy',
    'Eggs',
    'Sesame',
  ],
  sensitivities: [
    'Artificial Food Dyes',
    'MSG',
    'High-Fructose Corn Syrup',
    'Artificial Sweeteners',
    'Sulfites',
    'Nitrates',
  ],
  dietRules: [
    'Halal Only',
    'Kosher Only',
    'No Alcohol-Derived Ingredients',
    'No Pork / Gelatin',
  ],
  plantBased: ['Vegan', 'Vegetarian', 'Plant-Based Only', 'Pescatarian'],
  health: [
    'Keto-Friendly',
    'Diabetic-Friendly',
    'Low Sugar',
    'Heart-Healthy / Low Sodium',
    'Organic Only',
  ],
  brands: [
    'PastelMart Store Brand',
    'Organic Valley',
    'Nature’s Path',
    'Simple Mills',
    'Oatly',
    'Kirkland / Value Pack',
  ],
);

/// Placeholder profile, used until the app reads the shopper's own.
const sampleShoppingProfile = ShoppingProfile(
  avoided: {'Peanuts', 'Gluten', 'Artificial Food Dyes'},
  diet: {'Halal Only', 'No Alcohol-Derived Ingredients', 'Diabetic-Friendly'},
  brands: {'PastelMart Store Brand', 'Nature’s Path'},
);
