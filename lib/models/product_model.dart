class Product {
  int? id;
  String? title;
  double? price;
  String? description;
  String? image;
  String? category;
  Rating? rating;

  Product({
    this.id,
    this.title,
    this.price,
    this.description,
    this.image,
    this.category,
    this.rating,
  });

  factory Product.fromJSON(Map<String, dynamic> parsedJson) {
    return Product(
      id: parsedJson['id'],
      title: parsedJson['title'],
      price: parsedJson['price']?.toDouble(),
      description: parsedJson['description'],
      image: parsedJson['image'],
      category: parsedJson['category'],
      rating: parsedJson['rating'] != null
          ? Rating.fromJSON(parsedJson['rating'])
          : null,
    );
  }

  Map<String, dynamic> toJSON() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'image': image,
      'category': category,
      'rating': rating?.toJSON(),
    };
  }
}

class Rating {
  double? rate;
  int? count;

  Rating({this.rate, this.count});

  factory Rating.fromJSON(Map<String, dynamic> parsedJson) {
    return Rating(
      rate: parsedJson['rate']?.toDouble(),
      count: parsedJson['count'],
    );
  }

  Map<String, dynamic> toJSON() {
    return {
      'rate': rate,
      'count': count,
    };
  }
}
