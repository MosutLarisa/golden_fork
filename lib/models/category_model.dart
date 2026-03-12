import 'package:flutter/material.dart';

class Category {
  final String id;
  final String title;
  final IconData icon;
  final Color color;

  const Category({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
  });
}

class AppCategories {
  static const List<Category> list = [
    Category(
      id: 'c1',
      title: 'Toate',
      icon: Icons.restaurant_menu,
      color: Colors.blueGrey,
    ),
    Category(
      id: 'c2',
      title: 'Mic Dejun',
      icon: Icons.free_breakfast_outlined,
      color: Colors.orange,
    ),
    Category(
      id: 'c3',
      title: 'Prânz',
      icon: Icons.lunch_dining_outlined,
      color: Colors.redAccent,
    ),
    Category(
      id: 'c4',
      title: 'Cină',
      icon: Icons.dinner_dining_outlined,
      color: Colors.indigo,
    ),
    Category(
      id: 'c5',
      title: 'Desert',
      icon: Icons.cake_outlined,
      color: Colors.pinkAccent,
    ),
    Category(
      id: 'c6',
      title: 'Băuturi',
      icon: Icons.local_cafe_outlined,
      color: Colors.brown,
    ),
  ];
}
