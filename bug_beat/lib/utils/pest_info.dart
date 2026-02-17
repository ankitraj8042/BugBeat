/// Comprehensive pest information including common names, local names,
/// and categorization (pest vs beneficial)
class PestInfo {
  final String scientificName;
  final String englishName;
  final String hindiName;
  final String kannadaName;
  final bool isBeneficial;
  final String? role;
  final String category;

  const PestInfo({
    required this.scientificName,
    required this.englishName,
    required this.hindiName,
    required this.kannadaName,
    required this.isBeneficial,
    this.role,
    required this.category,
  });

  /// Get warning message based on pest type
  String getWarningMessage(String language) {
    if (isBeneficial) {
      switch (language) {
        case 'hindi':
          return '⚠️ यह लाभकारी कीट है! इसे न मारें।';
        case 'kannada':
          return '⚠️ ಇದು ಪ್ರಯೋಜನಕಾರಿ ಕೀಟ! ಇದನ್ನು ಕೊಲ್ಲಬೇಡಿ.';
        default:
          return '⚠️ This is a beneficial insect! Do NOT kill.';
      }
    } else {
      switch (language) {
        case 'hindi':
          return '🚨 यह हानिकारक कीट है। नियंत्रण की आवश्यकता है।';
        case 'kannada':
          return '🚨 ಇದು ಹಾನಿಕಾರಕ ಕೀಟ. ನಿಯಂತ್ರಣದ ಅಗತ್ಯವಿದೆ.';
        default:
          return '🚨 This is a harmful pest. Control needed.';
      }
    }
  }

  /// Get display name in specified language
  String getName(String language) {
    switch (language) {
      case 'hindi':
        return hindiName;
      case 'kannada':
        return kannadaName;
      default:
        return englishName;
    }
  }
}

/// Pest information database
class PestDatabase {
  static const Map<String, PestInfo> _pestData = {
    // ==================== PESTS (HARMFUL) ====================
    'absoluta': PestInfo(
      scientificName: 'Tuta absoluta',
      englishName: 'Tomato Leaf Miner',
      hindiName: 'टमाटर का लीफ माइनर',
      kannadaName: 'ಟೊಮ್ಯಾಟೋ ಎಲೆ ಸುರಂಗದ ಹುಳು',
      isBeneficial: false,
      category: 'Leaf Miner',
    ),

    'viridula': PestInfo(
      scientificName: 'Nezara viridula',
      englishName: 'Southern Green Stink Bug',
      hindiName: 'हरा बदबूदार कीड़ा',
      kannadaName: 'ಹಸಿರು ದುರ್ನಾತದ ತಿಗಣೆ',
      isBeneficial: false,
      category: 'Stink Bug',
    ),

    'halys': PestInfo(
      scientificName: 'Halyomorpha halys',
      englishName: 'Brown Marmorated Stink Bug',
      hindiName: 'बदबूदार कीड़ा',
      kannadaName: 'ಕಂದು ದುರ್ನಾತದ ತಿಗಣೆ',
      isBeneficial: false,
      category: 'Stink Bug',
    ),

    'persicae': PestInfo(
      scientificName: 'Myzus persicae',
      englishName: 'Green Peach Aphid',
      hindiName: 'हरा माहू / लाही',
      kannadaName: 'ಹಸಿರು ಹೇನು',
      isBeneficial: false,
      category: 'Aphid',
    ),

    'vaporariorum': PestInfo(
      scientificName: 'Trialeurodes vaporariorum',
      englishName: 'Greenhouse Whitefly',
      hindiName: 'सफेद मक्खी',
      kannadaName: 'ಬಿಳಿ ನೊಣ',
      isBeneficial: false,
      category: 'Whitefly',
    ),

    'difformis': PestInfo(
      scientificName: 'Bradysia difformis',
      englishName: 'Fungus Gnat',
      hindiName: 'फंगस ग्नैट / काली मक्खी',
      kannadaName: 'ಶಿಲೀಂಧ್ರ ನೊಣ',
      isBeneficial: false,
      category: 'Gnat',
    ),

    'prasina': PestInfo(
      scientificName: 'Palomena prasina',
      englishName: 'Green Shield Bug',
      hindiName: 'हरा शील्ड बग',
      kannadaName: 'ಹಸಿರು ಗುರಾಣಿ ತಿಗಣೆ',
      isBeneficial: false,
      category: 'Shield Bug',
    ),

    'nebulos': PestInfo(
      scientificName: 'Rhaphigaster nebulosa',
      englishName: 'Mottled Shield Bug',
      hindiName: 'धब्बेदार शील्ड बग',
      kannadaName: 'ಮಚ್ಚೆಯುಳ್ಳ ಗುರಾಣಿ ತಿಗಣೆ',
      isBeneficial: false,
      category: 'Shield Bug',
    ),

    // ==================== BENEFICIALS (FRIENDS) ====================
    'septempunctata': PestInfo(
      scientificName: 'Coccinella septempunctata',
      englishName: 'Seven-Spot Ladybird',
      hindiName: 'सोनपंखी / लेडीबर्ड',
      kannadaName: 'ಗುಲಗಂಜಿ ಹುಳು',
      isBeneficial: true,
      role: 'Predator (Eats Aphids)',
      category: 'Ladybird',
    ),

    'terrestris': PestInfo(
      scientificName: 'Bombus terrestris',
      englishName: 'Buff-tailed Bumblebee',
      hindiName: 'भंवरा',
      kannadaName: 'ದುಂಬಿ',
      isBeneficial: true,
      role: 'Pollinator',
      category: 'Bumblebee',
    ),

    'balteatus': PestInfo(
      scientificName: 'Episyrphus balteatus',
      englishName: 'Marmalade Hoverfly',
      hindiName: 'होवरफ्लाई',
      kannadaName: 'ಹೂವು ನೊಣ',
      isBeneficial: true,
      role: 'Predator (Larvae eat Aphids)',
      category: 'Hoverfly',
    ),

    'aphidimyza': PestInfo(
      scientificName: 'Aphidoletes aphidimyza',
      englishName: 'Aphid Midge',
      hindiName: 'माहू मिज',
      kannadaName: 'ಆಫಿಡ್ ಮಿಡ್ಜ್',
      isBeneficial: true,
      role: 'Predator (Eats Aphids)',
      category: 'Midge',
    ),
  };

  /// Get pest information by code
  static PestInfo? getInfo(String pestCode) {
    return _pestData[pestCode.toLowerCase()];
  }

  /// Check if pest is beneficial
  static bool isBeneficial(String pestCode) {
    return _pestData[pestCode.toLowerCase()]?.isBeneficial ?? false;
  }

  /// Get all pests
  static List<String> getAllPests() {
    return _pestData.entries
        .where((e) => !e.value.isBeneficial)
        .map((e) => e.key)
        .toList();
  }

  /// Get all beneficials
  static List<String> getAllBeneficials() {
    return _pestData.entries
        .where((e) => e.value.isBeneficial)
        .map((e) => e.key)
        .toList();
  }

  /// Get color for pest type (for UI display)
  static int getColorForPest(String pestCode) {
    final info = getInfo(pestCode);
    if (info == null) return 0xFFFF9800; // Orange for unknown
    
    if (info.isBeneficial) {
      return 0xFF4CAF50; // Green for beneficial
    } else {
      return 0xFFF44336; // Red for pests
    }
  }

  /// Get icon for pest category
  static String getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'ladybird':
        return '🐞';
      case 'bumblebee':
        return '🐝';
      case 'hoverfly':
      case 'whitefly':
      case 'gnat':
        return '🪰';
      case 'aphid':
        return '🦠';
      case 'stink bug':
      case 'shield bug':
        return '🪲';
      case 'leaf miner':
        return '🐛';
      case 'midge':
        return '🦟';
      default:
        return '🐛';
    }
  }
}
