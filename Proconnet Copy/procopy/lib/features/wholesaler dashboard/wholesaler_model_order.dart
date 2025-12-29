class OfferModel {
  String title;
  String description;
  String validTill;
  bool isActive;
  String? imageUrl;

  OfferModel({
    required this.title,
    required this.description,
    required this.validTill,
    required this.isActive,
    this.imageUrl,
  });
}

/// 🔹 Global offer list shared by all pages
List<OfferModel> offerList = [];