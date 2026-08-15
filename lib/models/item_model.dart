class ItemModel {
  final int id;
  final String code;
  final String name;
  final String type; 
  final String? category;
  final String? imageUrl; 
  final int stock;
  final int availableStock;
  final String conditionStatus; 
  final bool isActive;
  final double price;
  final String? description;

  ItemModel({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.stock,
    required this.availableStock,
    required this.conditionStatus,
    required this.isActive,
    this.category,
    this.price = 0.0,
    this.description,
    this.imageUrl,
  });


  bool get isAvailable => isActive && availableStock > 0;

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'] is int 
          ? json['id'] 
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString() ?? 'barang',
      category: json['category']?.toString(),
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      description: json['description']?.toString(),
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString(),
      stock: json['stock'] is int 
          ? json['stock'] 
          : int.tryParse(json['stock']?.toString() ?? '1') ?? 1,
      availableStock: json['available_stock'] is int
          ? json['available_stock']
          : int.tryParse(json['available_stock']?.toString() ?? '1') ?? 1,
      conditionStatus: json['condition_status']?.toString() ?? json['condition']?.toString() ?? 'baik',
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }

 Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'type': type,
      'category': category,
      'price': price,
      'description': description,
      'image_url': imageUrl,
      'stock': stock,
      'available_stock': availableStock,
      'condition_status': conditionStatus,
      'is_active': isActive,
    };
  }
}