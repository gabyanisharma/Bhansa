import '../models/recipe.dart';

const List<Recipe> sampleSuggestions = [
  Recipe(
    title: 'Creamy Masoor Dal',
    imagePath: 'assets/images/masoor_dal.jpg',
    minutes: 30,
    difficulty: 'Easy',
    matchPercent: 92,
  ),
  Recipe(
    title: 'Veg Jhol Momo',
    imagePath: 'assets/images/veg_jhol_momo.jpg',
    minutes: 45,
    difficulty: 'Medium',
    matchPercent: 92,
  ),
];

const List<Recipe> samplePopular = [
  Recipe(
    title: 'Dal Bhat Tarkari',
    imagePath: 'assets/images/dal_bhat.jpg',
    minutes: 40,
    difficulty: 'Easy',
    tag: 'WEEKDAY FAVOURITE',
  ),
  Recipe(
    title: 'Aloo Tama Bodi',
    imagePath: 'assets/images/aloo_tama.jpg',
    minutes: 35,
    difficulty: 'Easy',
    tag: 'NEWARI CLASSIC',
  ),
  Recipe(
    title: 'Chatamari',
    imagePath: 'assets/images/chatamari.jpg',
    minutes: 25,
    difficulty: 'Medium',
    tag: 'STREET FOOD',
  ),
];