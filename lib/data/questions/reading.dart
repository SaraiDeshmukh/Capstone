import '../model/cefr_data.dart';

/// Short passages with one question each. Used by Read with Me, Story Snippets and Find My Level.
/// expectedKeywords: saying or typing any one of these counts as right.
const List<CEFRActivity> cefrActivities = [
  // Level 1 (A1)
  CEFRActivity(
    passage: 'The dog is big.',
    question: 'What is big?',
    expectedKeywords: ['dog'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'I see a red ball.',
    question: 'What colour is the ball?',
    expectedKeywords: ['red'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The cat is on the mat.',
    question: 'Where is the cat?',
    expectedKeywords: ['mat'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'She has a blue kite.',
    question: 'What does she have?',
    expectedKeywords: ['kite'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'We play in the park.',
    question: 'Where do we play?',
    expectedKeywords: ['park'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The sun is hot.',
    question: 'What is hot?',
    expectedKeywords: ['sun'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'I like sweet mangoes.',
    question: 'What do I like?',
    expectedKeywords: ['mangoes', 'mango'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The frog can jump.',
    question: 'What can the frog do?',
    expectedKeywords: ['jump', 'jumps'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'My hat is yellow.',
    question: 'What colour is my hat?',
    expectedKeywords: ['yellow'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The baby is asleep.',
    question: 'Who is asleep?',
    expectedKeywords: ['baby'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'Two birds sit in a tree.',
    question: 'How many birds are there?',
    expectedKeywords: ['two'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'Mum gives me some milk.',
    question: 'What does Mum give me?',
    expectedKeywords: ['milk'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The bus is here.',
    question: 'What is here?',
    expectedKeywords: ['bus'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'I can ride my bike.',
    question: 'What can I ride?',
    expectedKeywords: ['bike', 'bicycle'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The fish is in the water.',
    question: 'Where is the fish?',
    expectedKeywords: ['water'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'Riya has a new bag.',
    question: 'What is new?',
    expectedKeywords: ['bag'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The duck says quack.',
    question: 'Who says quack?',
    expectedKeywords: ['duck'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'I put on my shoes.',
    question: 'What do I put on?',
    expectedKeywords: ['shoes', 'shoe'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The moon is up at night.',
    question: 'When is the moon up?',
    expectedKeywords: ['night'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'Grandpa tells me a story.',
    question: 'Who tells me a story?',
    expectedKeywords: ['grandpa', 'grandfather'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The monkey eats a banana.',
    question: 'What does the monkey eat?',
    expectedKeywords: ['banana'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'It is raining. I have an umbrella.',
    question: 'What do I have?',
    expectedKeywords: ['umbrella'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The bee is on the flower.',
    question: 'Where is the bee?',
    expectedKeywords: ['flower'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'We sing and clap.',
    question: 'What do we do?',
    expectedKeywords: ['sing', 'clap'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The elephant has big ears.',
    question: 'What is big?',
    expectedKeywords: ['ears', 'ear'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'I brush my teeth.',
    question: 'What do I brush?',
    expectedKeywords: ['teeth', 'tooth'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The door is open.',
    question: 'Is the door open or shut?',
    expectedKeywords: ['open'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'My teacher is kind.',
    question: 'Who is kind?',
    expectedKeywords: ['teacher'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'The train is long and fast.',
    question: 'What is long and fast?',
    expectedKeywords: ['train'],
    level: 'A1',
  ),
  CEFRActivity(
    passage: 'I read a book in bed.',
    question: 'Where do I read?',
    expectedKeywords: ['bed'],
    level: 'A1',
  ),

  // Level 2 (A2)
  CEFRActivity(
    passage: 'Meera lost her red shoe. She found it under the bed.',
    question: 'Where was the shoe?',
    expectedKeywords: ['bed'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'It rained all day, so we played inside.',
    question: 'Why did we play inside?',
    expectedKeywords: ['rain', 'rained', 'raining', 'wet'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'Kabir gave the hungry puppy some food.',
    question: 'Who was hungry?',
    expectedKeywords: ['puppy', 'dog'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'The bell rang and everyone ran out to play.',
    question: 'What rang?',
    expectedKeywords: ['bell'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'My sister blew out six candles on her cake.',
    question: 'How many candles were there?',
    expectedKeywords: ['six'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'The little bird built a nest in our mango tree.',
    question: 'Where is the nest?',
    expectedKeywords: ['tree'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'Dad and I washed the car. We got very wet!',
    question: 'What did we wash?',
    expectedKeywords: ['car'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'Anaya planted a seed. After a week, a tiny leaf came out.',
    question: 'What did Anaya plant?',
    expectedKeywords: ['seed', 'seeds'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'The monkey took my cap and ran up the tree.',
    question: 'What did the monkey take?',
    expectedKeywords: ['cap', 'hat'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'Rohan was thirsty after the race, so he drank some water.',
    question: 'Why did Rohan drink water?',
    expectedKeywords: ['thirsty', 'race'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'We saw a tall giraffe at the zoo. It was eating leaves.',
    question: 'What was the giraffe eating?',
    expectedKeywords: ['leaves', 'leaf'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'Grandma makes the best soup. I help her stir it.',
    question: 'What does Grandma make?',
    expectedKeywords: ['soup'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'The kite got stuck on the roof. Uncle used a ladder to get it.',
    question: 'What did Uncle use?',
    expectedKeywords: ['ladder'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'Tara’s tooth came out today. She put it in a little box.',
    question: 'What came out today?',
    expectedKeywords: ['tooth'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'The snail is slow, but it never stops.',
    question: 'Is the snail fast or slow?',
    expectedKeywords: ['slow'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'We made a boat out of paper. It floated on the puddle.',
    question: 'What was the boat made of?',
    expectedKeywords: ['paper'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'The lights went off, so Mum lit a candle.',
    question: 'Why did Mum light a candle?',
    expectedKeywords: ['lights', 'light', 'dark'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'My cousin lives by the sea. He swims every morning.',
    question: 'Where does my cousin live?',
    expectedKeywords: ['sea'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'Zoya shares her crayons with everyone in class.',
    question: 'What does Zoya share?',
    expectedKeywords: ['crayons', 'crayon'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'The clown dropped his hat and we all laughed.',
    question: 'What did the clown drop?',
    expectedKeywords: ['hat'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'At night, the owl wakes up and looks for food.',
    question: 'When does the owl wake up?',
    expectedKeywords: ['night'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'I fell off my bike, but my helmet kept me safe.',
    question: 'What kept me safe?',
    expectedKeywords: ['helmet'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'The ants carried a big crumb back to their home.',
    question: 'What did the ants carry?',
    expectedKeywords: ['crumb', 'crumbs', 'food'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'We missed the bus, so we walked to school.',
    question: 'How did we get to school?',
    expectedKeywords: ['walked', 'walk', 'foot'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'Arjun’s balloon popped with a loud bang.',
    question: 'What popped?',
    expectedKeywords: ['balloon'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'The farmer gets up early to feed the cows.',
    question: 'Who gets up early?',
    expectedKeywords: ['farmer'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'I was cold, so I put on my green jumper.',
    question: 'What colour is the jumper?',
    expectedKeywords: ['green'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'The rabbit hid in a hole when it saw the fox.',
    question: 'Where did the rabbit hide?',
    expectedKeywords: ['hole'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'Our class grew tomatoes in the school garden.',
    question: 'What did our class grow?',
    expectedKeywords: ['tomatoes', 'tomato'],
    level: 'A2',
  ),
  CEFRActivity(
    passage: 'There was a rainbow after the rain. It had seven colours.',
    question: 'How many colours did it have?',
    expectedKeywords: ['seven'],
    level: 'A2',
  ),

  // Level 3 (B1)
  CEFRActivity(
    passage:
        'The old lighthouse keeper climbed one hundred steps every evening to light the lamp.',
    question: 'What did the keeper light?',
    expectedKeywords: ['lamp', 'light'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'Although it was raining, the children finished their football match and walked home covered in mud.',
    question: 'What were the children covered in?',
    expectedKeywords: ['mud'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'An octopus has three hearts and eight arms, and it can change colour to hide from danger.',
    question: 'How many hearts does an octopus have?',
    expectedKeywords: ['three'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'Priya practised her speech in front of the mirror until she knew every word.',
    question: 'Where did Priya practise?',
    expectedKeywords: ['mirror'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'The baker wakes up at four o’clock, because bread takes a long time to rise.',
    question: 'Why does the baker wake up early?',
    expectedKeywords: ['bread', 'rise'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'When the power went out, the whole family sat around a candle and told ghost stories.',
    question: 'What did the family tell?',
    expectedKeywords: ['stories', 'story'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'Camels store fat in their humps, which helps them to cross the desert without food.',
    question: 'What is stored in a camel’s hump?',
    expectedKeywords: ['fat'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'Our class wrote letters to children in Japan, and last week they wrote back.',
    question: 'Who wrote back?',
    expectedKeywords: ['children', 'japan'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'The museum guide let us hold a fossil that was older than the dinosaurs.',
    question: 'What did we hold?',
    expectedKeywords: ['fossil'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'Kabir wanted to give up, but his coach told him that every expert was once a beginner.',
    question: 'Who talked to Kabir?',
    expectedKeywords: ['coach'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'The river was so clear that we could count the fish from the bridge.',
    question: 'Where were we standing?',
    expectedKeywords: ['bridge'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'My grandmother keeps a box of old photographs, and each one has a story.',
    question: 'What is in the box?',
    expectedKeywords: ['photographs', 'photos', 'pictures', 'photograph'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'A caterpillar eats leaves all day long, and then it builds a tiny house around itself and sleeps.',
    question: 'What does a caterpillar eat?',
    expectedKeywords: ['leaves', 'leaf'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'Zoya’s little brother could not sleep, so she sang him a song about a sleepy bear.',
    question: 'What did Zoya sing about?',
    expectedKeywords: ['bear'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'The market was so noisy that I had to shout to ask for two kilos of potatoes.',
    question: 'Why did I have to shout?',
    expectedKeywords: ['noisy', 'noise', 'loud'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'We stayed very still, and at last the deer came close enough to drink from the stream.',
    question: 'What did the deer drink from?',
    expectedKeywords: ['stream', 'river', 'water'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'Rohan forgot his lines, but his friend whispered them from behind the curtain.',
    question: 'Who helped Rohan?',
    expectedKeywords: ['friend'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'The old clock in the hall strikes twelve times at midnight and wakes up the cat.',
    question: 'Who wakes up at midnight?',
    expectedKeywords: ['cat'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'Before the race, the coach told us to drink some water and tie our laces.',
    question: 'What did we have to tie?',
    expectedKeywords: ['laces', 'shoelaces', 'lace'],
    level: 'B1',
  ),
  CEFRActivity(
    passage:
        'It took three hours to climb the hill, but the view from the top was worth it.',
    question: 'How long did the climb take?',
    expectedKeywords: ['three', '3'],
    level: 'B1',
  ),

  // Level 4 (B2)
  CEFRActivity(
    passage:
        'Honeybees perform a special dance to show other bees exactly where to find the best flowers.',
    question: 'Why do honeybees dance?',
    expectedKeywords: ['flowers', 'show', 'flower'],
    level: 'B2',
  ),
  CEFRActivity(
    passage:
        'The explorers had almost run out of water when they noticed birds flying towards a hidden valley.',
    question: 'What did the explorers notice?',
    expectedKeywords: ['birds', 'bird'],
    level: 'B2',
  ),
  CEFRActivity(
    passage:
        'Because the Moon has no wind or rain, the footprints left there by astronauts may last for millions of years.',
    question: 'Why do the footprints last so long?',
    expectedKeywords: ['wind', 'rain'],
    level: 'B2',
  ),
  CEFRActivity(
    passage:
        'After three failed attempts, Meera’s paper bridge finally held the weight of ten books.',
    question: 'How many books did the bridge hold?',
    expectedKeywords: ['ten'],
    level: 'B2',
  ),
  CEFRActivity(
    passage:
        'The library was about to close for ever, so the whole village raised money to save it.',
    question: 'What did the village save?',
    expectedKeywords: ['library'],
    level: 'B2',
  ),
  CEFRActivity(
    passage:
        'Some trees warn their neighbours about hungry insects by releasing a scent into the air.',
    question: 'How do trees warn their neighbours?',
    expectedKeywords: ['scent', 'smell', 'air'],
    level: 'B2',
  ),
  CEFRActivity(
    passage:
        'The detective realised that the muddy boots by the door were two sizes too small for the gardener.',
    question: 'What was too small for the gardener?',
    expectedKeywords: ['boots', 'boot'],
    level: 'B2',
  ),
  CEFRActivity(
    passage:
        'Before clocks were invented, people used shadows and water to measure the time.',
    question: 'What did people use to measure the time?',
    expectedKeywords: ['shadows', 'water', 'shadow'],
    level: 'B2',
  ),
  CEFRActivity(
    passage:
        'He had never spoken in front of a crowd before, yet his voice did not shake once.',
    question: 'Did his voice shake?',
    expectedKeywords: ['no', 'not', 'never'],
    level: 'B2',
  ),
  CEFRActivity(
    passage:
        'Instead of buying a present, Tara wrote her father a poem and framed it.',
    question: 'What did Tara give her father?',
    expectedKeywords: ['poem'],
    level: 'B2',
  ),
  CEFRActivity(
    passage:
        'The orchestra fell silent as the smallest girl in the school lifted her violin.',
    question: 'Which instrument did the girl play?',
    expectedKeywords: ['violin'],
    level: 'B2',
  ),
  CEFRActivity(
    passage:
        'A cheetah can outrun any other land animal, but only for a very short distance.',
    question: 'How far can a cheetah run at top speed?',
    expectedKeywords: ['short'],
    level: 'B2',
  ),

  // Level 5 (C1)
  CEFRActivity(
    passage:
        'Deep in the ocean, where sunlight never reaches, many creatures produce their own light in order to hunt, hide or find a mate.',
    question: 'Why do deep-sea creatures make light?',
    expectedKeywords: ['hunt', 'hide', 'mate'],
    level: 'C1',
  ),
  CEFRActivity(
    passage:
        'The inventor kept a notebook of everything that had gone wrong, because she believed that every mistake contained a clue.',
    question: 'What was in the notebook?',
    expectedKeywords: ['wrong', 'mistakes', 'mistake'],
    level: 'C1',
  ),
  CEFRActivity(
    passage:
        'Long before maps were printed, sailors in the Pacific found distant islands by studying the stars, the waves and the flight of birds.',
    question: 'How did the sailors find islands?',
    expectedKeywords: ['stars', 'waves', 'birds'],
    level: 'C1',
  ),
  CEFRActivity(
    passage:
        'Although the two villages had argued about the river for a century, a single flood taught them to share it.',
    question: 'What did the villages share?',
    expectedKeywords: ['river'],
    level: 'C1',
  ),
  CEFRActivity(
    passage:
        'The spider rebuilt her web each morning, patiently and without complaint, as though the wind had done her no harm.',
    question: 'What did the spider rebuild?',
    expectedKeywords: ['web'],
    level: 'C1',
  ),
  CEFRActivity(
    passage:
        'A good scientist is not the person who has all the answers, but the one who asks the most interesting questions.',
    question: 'What does a good scientist do?',
    expectedKeywords: ['questions', 'asks', 'ask', 'question'],
    level: 'C1',
  ),
  CEFRActivity(
    passage:
        'The old banyan tree had seen so many generations of children that its branches seemed to remember every game.',
    question: 'What had the tree seen?',
    expectedKeywords: ['children', 'generations'],
    level: 'C1',
  ),
  CEFRActivity(
    passage:
        'Recycling a single aluminium can saves enough energy to run a television for several hours, so small habits really do add up.',
    question: 'What does recycling a can save?',
    expectedKeywords: ['energy'],
    level: 'C1',
  ),

  // Level 6 (C2)
  CEFRActivity(
    passage:
        'Whether the legendary city had ever truly existed scarcely mattered; what drove the travellers onward was the possibility that it might.',
    question: 'What drove the travellers onward?',
    expectedKeywords: ['possibility', 'might', 'city'],
    level: 'C2',
  ),
  CEFRActivity(
    passage:
        'Had the young astronomer not noticed a single misplaced dot on the photograph, the comet would have passed by entirely unnamed.',
    question: 'What did the astronomer notice?',
    expectedKeywords: ['dot'],
    level: 'C2',
  ),
  CEFRActivity(
    passage:
        'The most remarkable thing about the silence after the storm was not its depth but how quickly the birds dared to break it.',
    question: 'Who broke the silence?',
    expectedKeywords: ['birds'],
    level: 'C2',
  ),
  CEFRActivity(
    passage:
        'Stories survive not because they never change, but because each generation reshapes them to answer the questions of its own time.',
    question: 'Why do stories survive?',
    expectedKeywords: ['change', 'generation', 'reshapes', 'reshape'],
    level: 'C2',
  ),
  CEFRActivity(
    passage:
        'She had assumed that courage was the absence of fear, until she watched her trembling brother walk on to the stage regardless.',
    question: 'Who walked on to the stage?',
    expectedKeywords: ['brother'],
    level: 'C2',
  ),
  CEFRActivity(
    passage:
        'To the untrained eye the desert appeared empty, yet beneath every stone an entire community was waiting for nightfall.',
    question: 'What were the creatures waiting for?',
    expectedKeywords: ['nightfall', 'night'],
    level: 'C2',
  ),
  CEFRActivity(
    passage:
        'Languages are like rivers: they borrow from every land they pass through, and no two travellers ever describe them in quite the same way.',
    question: 'What are languages compared to?',
    expectedKeywords: ['rivers', 'river'],
    level: 'C2',
  ),
  CEFRActivity(
    passage:
        'The clockmaker’s final masterpiece did not tell the time at all; it merely reminded its owner to look up.',
    question: 'What did the clock remind its owner to do?',
    expectedKeywords: ['look', 'up'],
    level: 'C2',
  ),
];
