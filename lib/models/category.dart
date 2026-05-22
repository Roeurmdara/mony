class Category {
  final String id;
  final String strCategory;
  final String? strCategoryThumb;
  final String? strCategoryDescription;

  const Category({
    required this.id,
    required this.strCategory,
    this.strCategoryThumb,
    this.strCategoryDescription,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id']?.toString() ?? '',
      strCategory: json['strCategory']?.toString() ??
          json['category']?.toString() ??
          '',
      strCategoryThumb: json['strCategoryThumb']?.toString() ??
          json['category_thumb']?.toString(),
      strCategoryDescription: json['strCategoryDescription']?.toString() ??
          json['category_description']?.toString(),
    );
  }
}
