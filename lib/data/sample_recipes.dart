import '../models/recipe.dart';

const Recipe masoorDal = Recipe(
  title: 'Creamy Masoor Dal',
  imagePath: 'assets/images/masoor_dal.jpg',
  minutes: 30,
  difficulty: 'Easy',
  servings: 3,
  description:
  'A comforting red lentil dal simmered with tomato, ginger and garlic. Soft, creamy and ready in half an hour.',
  ingredients: ['Lentils', 'Tomato', 'Onion', 'Garlic', 'Ginger', 'Cumin'],
  amounts: {
    'Lentils': '1 cup (red masoor)',
    'Tomato': '2 medium',
    'Onion': '1 medium',
    'Garlic': '4 cloves',
    'Ginger': '1 inch piece',
    'Cumin': '1 tsp',
  },
  steps: [
    'Rinse the lentils until the water runs clear.',
    'Boil the lentils in 3 cups of water with a pinch of salt for 15 minutes, until soft.',
    'Heat 2 tbsp oil in a pan and add the cumin. Let it sizzle for 30 seconds.',
    'Add chopped onion, garlic and ginger. Cook for 5 minutes until golden.',
    'Add chopped tomatoes and cook for 5 minutes until soft and the oil separates.',
    'Pour the masala into the dal, mash lightly, and simmer for 5 minutes. Adjust salt and serve hot.',
  ],
);

const Recipe dalBhat = Recipe(
  title: 'Dal Bhat Tarkari',
  imagePath: 'assets/images/dal_bhat.jpg',
  minutes: 40,
  difficulty: 'Easy',
  servings: 3,
  description:
  'The everyday Nepali plate: steamed rice, lentil soup and a simple vegetable curry.',
  ingredients: [
    'Rice',
    'Lentils',
    'Potato',
    'Cauliflower',
    'Onion',
    'Garlic',
    'Turmeric'
  ],
  amounts: {
    'Rice': '1.5 cups',
    'Lentils': '1 cup',
    'Potato': '2 medium',
    'Cauliflower': '1 small head',
    'Onion': '1 medium',
    'Garlic': '4 cloves',
    'Turmeric': '1 tsp',
  },
  steps: [
    'Wash the rice and cook it with 3 cups of water until fluffy.',
    'Boil the lentils with half the turmeric and a pinch of salt until soft, about 20 minutes.',
    'Heat oil in a pan and fry sliced onion and garlic until golden.',
    'Add cubed potato and cauliflower with the remaining turmeric and salt.',
    'Cover and cook on low heat for 12 minutes until the vegetables are tender.',
    'Serve the rice with the dal and the vegetable curry.',
  ],
);

const Recipe vegJholMomo = Recipe(
  title: 'Veg Jhol Momo',
  imagePath: 'assets/images/veg_jhol_momo.jpg',
  minutes: 45,
  difficulty: 'Medium',
  servings: 4,
  description:
  'Steamed vegetable dumplings served in a warm, tangy sesame and tomato soup.',
  ingredients: [
    'Flour',
    'Cabbage',
    'Carrot',
    'Onion',
    'Tomato',
    'Garlic',
    'Ginger',
    'Sesame'
  ],
  amounts: {
    'Flour': '2 cups',
    'Cabbage': '1 cup, finely chopped',
    'Carrot': '1 medium, grated',
    'Onion': '1 small',
    'Tomato': '3 medium',
    'Garlic': '5 cloves',
    'Ginger': '1 inch piece',
    'Sesame': '3 tbsp',
  },
  steps: [
    'Knead the flour with water into a soft dough. Cover and rest for 20 minutes.',
    'Mix cabbage, carrot, onion, half the garlic and ginger with salt for the filling.',
    'Roll the dough thin, cut circles, fill, and pleat the momos closed.',
    'Steam the momos for 10 to 12 minutes.',
    'Dry roast the sesame, then blend with tomatoes, the rest of the garlic and ginger.',
    'Warm the sauce with a little water to make the jhol, and pour it over the momos.',
  ],
);

const Recipe alooTama = Recipe(
  title: 'Aloo Tama Bodi',
  imagePath: 'assets/images/aloo_tama.jpg',
  minutes: 35,
  difficulty: 'Easy',
  servings: 3,
  description:
  'A tangy Newari curry of potato, fermented bamboo shoots and black-eyed peas.',
  ingredients: [
    'Potato',
    'Bamboo shoots',
    'Black-eyed peas',
    'Turmeric',
    'Cumin'
  ],
  amounts: {
    'Potato': '2 medium',
    'Bamboo shoots': '1 cup',
    'Black-eyed peas': '1/2 cup, soaked',
    'Turmeric': '1/2 tsp',
    'Cumin': '1 tsp',
  },
  steps: [
    'Boil the soaked black-eyed peas until just tender.',
    'Heat oil and add the cumin until it sizzles.',
    'Add the bamboo shoots and cook for 3 minutes.',
    'Add cubed potato, turmeric and salt, then stir well.',
    'Add the peas and 1 cup of water. Cover and simmer for 15 minutes until the potato is soft.',
  ],
);

const Recipe chatamari = Recipe(
  title: 'Chatamari',
  imagePath: 'assets/images/chatamari.jpg',
  minutes: 25,
  difficulty: 'Medium',
  servings: 2,
  description:
  'The Newari rice-flour crepe, often called Nepali pizza, topped with egg and vegetables.',
  ingredients: ['Rice flour', 'Onion', 'Tomato', 'Egg', 'Ginger'],
  amounts: {
    'Rice flour': '1 cup',
    'Onion': '1 small, chopped',
    'Tomato': '1 medium, chopped',
    'Egg': '2',
    'Ginger': '1/2 inch, grated',
  },
  steps: [
    'Whisk the rice flour with 1 cup of water and a pinch of salt into a thin batter.',
    'Heat a non-stick pan and pour in a ladle of batter. Spread it thin.',
    'Top with onion, tomato and ginger, then crack an egg over it.',
    'Cover and cook on low heat for 3 to 4 minutes until the egg sets.',
    'Slide onto a plate and serve hot.',
  ],
);

const Recipe tomatoAchar = Recipe(
  title: 'Golbheda Ko Achar',
  imagePath: 'assets/images/tomato_achar.jpg',
  minutes: 15,
  difficulty: 'Easy',
  servings: 4,
  description:
  'A smoky roasted tomato pickle with chili, garlic and sesame, the classic Nepali side.',
  ingredients: ['Tomato', 'Chili', 'Garlic', 'Cilantro', 'Sesame'],
  amounts: {
    'Tomato': '3 medium',
    'Chili': '2',
    'Garlic': '3 cloves',
    'Cilantro': '1 small bunch',
    'Sesame': '2 tbsp',
  },
  steps: [
    'Roast the tomatoes, chilies and garlic on a dry pan until the skin blisters.',
    'Dry roast the sesame seeds for 1 minute, then grind them.',
    'Peel the tomatoes and blend them with the chili, garlic and sesame.',
    'Stir in chopped cilantro and salt. Serve fresh.',
  ],
);

const Recipe alooJeera = Recipe(
  title: 'Aloo Jeera',
  imagePath: 'assets/images/aloo_jeera.jpg',
  minutes: 20,
  difficulty: 'Easy',
  servings: 2,
  description: 'Quick cumin-spiced potatoes. A simple side that goes with anything.',
  ingredients: ['Potato', 'Cumin', 'Turmeric', 'Chili'],
  amounts: {
    'Potato': '3 medium',
    'Cumin': '1 tsp',
    'Turmeric': '1/2 tsp',
    'Chili': '1',
  },
  steps: [
    'Boil the potatoes until just tender, then peel and cube them.',
    'Heat oil and add the cumin and chili.',
    'Add the potatoes, turmeric and salt.',
    'Toss for 5 minutes until lightly golden.',
  ],
);

const Recipe eggFriedRice = Recipe(
  title: 'Egg Fried Rice',
  imagePath: 'assets/images/egg_fried_rice.jpg',
  minutes: 20,
  difficulty: 'Easy',
  servings: 2,
  description: 'A fast way to turn leftover rice into a full meal.',
  ingredients: ['Rice', 'Egg', 'Onion', 'Carrot', 'Garlic'],
  amounts: {
    'Rice': '2 cups, cooked',
    'Egg': '2',
    'Onion': '1 small',
    'Carrot': '1 small, diced',
    'Garlic': '3 cloves',
  },
  steps: [
    'Heat oil in a wide pan and fry the garlic and onion for 2 minutes.',
    'Add the carrot and cook for 3 minutes.',
    'Push the vegetables aside, scramble the eggs in the empty space.',
    'Add the cooked rice and salt. Toss on high heat for 3 to 4 minutes.',
  ],
);

/// Home screen: AI recipe suggestions.
final List<Recipe> sampleSuggestions = [
  masoorDal.copyWith(matchPercent: 92),
  vegJholMomo.copyWith(matchPercent: 92),
];

/// Home screen: Popular in Kathmandu.
final List<Recipe> samplePopular = [
  dalBhat.copyWith(tag: 'WEEKDAY FAVOURITE'),
  alooTama.copyWith(tag: 'NEWARI CLASSIC'),
  chatamari.copyWith(tag: 'STREET FOOD'),
];

/// Full pool used by the ingredient matcher.
const List<Recipe> allRecipes = [
  masoorDal,
  dalBhat,
  vegJholMomo,
  alooTama,
  chatamari,
  tomatoAchar,
  alooJeera,
  eggFriedRice,
];