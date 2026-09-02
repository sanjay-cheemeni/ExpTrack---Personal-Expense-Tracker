import 'package:flutter/material.dart';

class Category {
  final int? id;
  final String name;
  final Color? color;

  Category({
    this.id,
    required this.name,
    this.color,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color?.value,
    };
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int?,
      name: json['name'] as String,
      color: json['color'] != null
          ? Color(json['color'] as int)
          : null,
    );
  }

  Category copyWith({
    int? id,
    String? name,
    Color? color,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
    );
  }
}
