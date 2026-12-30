import '../models/recipe.dart';

const Recipe masoorDal = Recipe(
  beginnerTips: {
    0: 'Rub the lentils between your fingers in a bowl of water, drain, and repeat 3 to 4 times.',
    1: 'Keep the heat medium. If foam rises, skim it off with a spoon.',
    2: 'Wait until the oil shimmers. The cumin should sizzle right away. If it burns, start over.',
    4: 'The masala is ready when oil floats on top and the tomatoes look mushy.',
  },
  quickSteps: [
    'Rinse lentils.',
    'Boil lentils in 3 cups water with salt, 15 minutes.',
    'Sizzle cumin in 2 tbsp oil, 30 seconds.',
    'Cook onion, garlic and ginger until golden, 5 minutes.',
    'Add tomatoes, cook until oil separates, 5 minutes.',
    'Combine with dal, mash, simmer 5 minutes.',
  ],
  title: 'Creamy Masoor Dal',
  imagePath: 'assets/images/masoor_dal.jpg',
  minutes: 30,
  difficulty: 'Easy',
  servings: 3,
  description:
  'A comforting red lentil dal simmered with tomato, ginger and garlic. Soft, creamy and ready in half an hour.',
  ingredients: ['Lentils', 'Tomato', 'Onion', 'Garlic', 'Ginger', 'Cumin'],
  // TODO team: check against the real recipe (type of oil used)
  allergens: [],
  dietaryTags: ['Vegetarian', 'Vegan', 'Pescatarian', 'Halal'],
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
  beginnerTips: {
    0: 'A pot with a tight lid works best. Do not lift the lid while the rice cooks.',
    1: 'Add water if the dal gets too thick. It should be pourable like soup.',
    3: 'Cut the potato into small cubes so it cooks as fast as the cauliflower.',
    4: 'Check with a fork. If the potato slides off easily, it is done.',
  },
  quickSteps: [
    'Cook rice in 3 cups water.',
    'Boil lentils with half the turmeric and salt, 20 minutes.',
    'Fry onion and garlic until golden.',
    'Add potato, cauliflower, remaining turmeric and salt.',
    'Cover and cook on low, 12 minutes.',
    'Serve rice, dal and curry.',
  ],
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
  // TODO team: check against the real recipe (type of oil used)
  allergens: [],
  dietaryTags: ['Vegetarian', 'Vegan', 'Pescatarian', 'Halal'],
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
  beginnerTips: {
    0: 'The dough should feel soft like an earlobe. Add water a spoonful at a time.',
    1: 'Squeeze the chopped cabbage in a cloth first to remove extra water, so the wrappers do not tear.',
    2: 'Do not overfill. About a tablespoon of filling per momo is enough.',
    3: 'Oil the steamer tray lightly so the momos do not stick.',
  },
  quickSteps: [
    'Knead flour dough, rest 20 minutes.',
    'Mix cabbage, carrot, onion, half the garlic and ginger, salt.',
    'Roll, cut, fill and pleat.',
    'Steam 10 to 12 minutes.',
    'Roast sesame, blend with tomatoes, remaining garlic and ginger.',
    'Warm with water into jhol and pour over momos.',
  ],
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
  // TODO team: check against the real recipe
  allergens: ['gluten', 'sesame'],
  dietaryTags: ['Vegetarian', 'Vegan', 'Pescatarian', 'Halal'],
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
  beginnerTips: {
    0: 'Soak the peas for a few hours or overnight first, so they cook evenly.',
    2: 'Bamboo shoots smell strong at first. That is normal and fades as they cook.',
    4: 'Stir once halfway and add a splash of water if the pot looks dry.',
  },
  quickSteps: [
    'Boil soaked peas until tender.',
    'Sizzle cumin in oil.',
    'Cook bamboo shoots, 3 minutes.',
    'Add potato, turmeric and salt.',
    'Add peas and 1 cup water, simmer covered 15 minutes.',
  ],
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
  // TODO team: check against the real recipe (type of oil used)
  allergens: [],
  dietaryTags: ['Vegetarian', 'Vegan', 'Pescatarian', 'Halal'],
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
  beginnerTips: {
    0: 'Whisk until there are no lumps. The batter should be as thin as cream.',
    1: 'Spread with the back of the ladle in circles, working quickly before the batter sets.',
    3: 'Lift the lid at the end. The egg white should be fully set with no wobble.',
  },
  quickSteps: [
    'Whisk rice flour, 1 cup water and salt into a thin batter.',
    'Pour a ladle onto a hot pan and spread thin.',
    'Top with onion, tomato, ginger and an egg.',
    'Cover, cook on low 3 to 4 minutes.',
    'Serve hot.',
  ],
  title: 'Chatamari',
  imagePath: 'assets/images/chatamari.jpg',
  minutes: 25,
  difficulty: 'Medium',
  servings: 2,
  description:
  'The Newari rice-flour crepe, often called Nepali pizza, topped with egg and vegetables.',
  ingredients: ['Rice flour', 'Onion', 'Tomato', 'Egg', 'Ginger'],
  // TODO team: check against the real recipe
  allergens: ['eggs'],
  dietaryTags: ['Pescatarian', 'Halal'],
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
  beginnerTips: {
    0: 'Turn the tomatoes often so the skin blackens on all sides, not just one.',
    1: 'Sesame burns quickly. Stir constantly and stop when it smells nutty.',
  },
  quickSteps: [
    'Roast tomatoes, chilies and garlic until blistered.',
    'Dry roast and grind sesame, 1 minute.',
    'Peel tomatoes, blend with chili, garlic and sesame.',
    'Mix in cilantro and salt.',
  ],
  title: 'Golbheda Ko Achar',
  imagePath: 'assets/images/tomato_achar.jpg',
  minutes: 15,
  difficulty: 'Easy',
  servings: 4,
  description:
  'A smoky roasted tomato pickle with chili, garlic and sesame, the classic Nepali side.',
  ingredients: ['Tomato', 'Chili', 'Garlic', 'Cilantro', 'Sesame'],
  // TODO team: check against the real recipe
  allergens: ['sesame'],
  dietaryTags: ['Vegetarian', 'Vegan', 'Pescatarian', 'Halal'],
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
  beginnerTips: {
    0: 'Cool the boiled potatoes before peeling. The skin comes off much easier.',
    3: 'Use a wide pan and do not stir too much, so the potatoes brown instead of breaking.',
  },
  quickSteps: [
    'Boil, peel and cube potatoes.',
    'Heat oil, add cumin and chili.',
    'Add potatoes, turmeric and salt.',
    'Toss 5 minutes until golden.',
  ],
  title: 'Aloo Jeera',
  imagePath: 'assets/images/aloo_jeera.jpg',
  minutes: 20,
  difficulty: 'Easy',
  servings: 2,
  description: 'Quick cumin-spiced potatoes. A simple side that goes with anything.',
  ingredients: ['Potato', 'Cumin', 'Turmeric', 'Chili'],
  // TODO team: check against the real recipe (type of oil used)
  allergens: [],
  dietaryTags: ['Vegetarian', 'Vegan', 'Pescatarian', 'Halal'],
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
  beginnerTips: {
    0: 'Use leftover rice from the fridge. Fresh rice turns mushy.',
    2: 'Keep stirring the eggs so they break into small soft pieces.',
  },
  quickSteps: [
    'Fry garlic and onion, 2 minutes.',
    'Add carrot, cook 3 minutes.',
    'Scramble eggs on the side.',
    'Add rice and salt, toss 3 to 4 minutes.',
  ],
  title: 'Egg Fried Rice',
  imagePath: 'assets/images/egg_fried_rice.jpg',
  minutes: 20,
  difficulty: 'Easy',
  servings: 2,
  description: 'A fast way to turn leftover rice into a full meal.',
  ingredients: ['Rice', 'Egg', 'Onion', 'Carrot', 'Garlic'],
  // TODO team: check against the real recipe (any soy sauce added?)
  allergens: ['eggs'],
  dietaryTags: ['Pescatarian', 'Halal'],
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