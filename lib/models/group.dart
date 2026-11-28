import 'package:flutter/material.dart';

class Group {
  final String id;
  String name;
  String description;
  int iconIndex;
  String organizerId;
  final List<String> memberIds;

  Group({
    required this.id,
    required this.name,
    this.description = '',
    this.iconIndex = 0,
    required this.organizerId,
    List<String>? memberIds,
  }) : memberIds = memberIds ?? [];

  static const List<IconData> icons = [
    Icons.flight_takeoff_rounded,
    Icons.cake_rounded,
    Icons.favorite_rounded,
    Icons.home_rounded,
    Icons.fitness_center_rounded,
    Icons.groups_rounded,
  ];

  IconData get icon => icons[iconIndex % icons.length];
}
