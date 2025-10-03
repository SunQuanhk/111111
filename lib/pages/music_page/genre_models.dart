import 'package:flutter/material.dart';

class Genre {
  final String name;
  final IconData icon;
  final Color color;
  final List<String> subGenres;

  const Genre(this.name, this.icon, this.color, this.subGenres);
}

class Mood {
  final String name;
  final String emoji;
  final Color color;

  const Mood(this.name, this.emoji, this.color);
}
