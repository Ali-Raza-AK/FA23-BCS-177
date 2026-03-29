class Product {
  int? id;
  String name;
  String category;
  int quantity;
  double price;
  String? createdAt; // Kab add hua
  String? deletedAt; // Kab delete hua (history ke liye)

  Product({
    this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.price,
    this.createdAt,
    this.deletedAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'category': category,
      'quantity': quantity,
      'price': price,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
      'deleted_at': deletedAt,
    };
    if (id != null) map['id'] = id; // ✅ id sirf update mein jayega
    return map;
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      quantity: map['quantity'],
      price: map['price'],
      createdAt: map['created_at'],
      deletedAt: map['deleted_at'],
    );
  }
}
