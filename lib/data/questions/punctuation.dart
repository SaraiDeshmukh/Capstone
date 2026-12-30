import '../model/cefr_data.dart';

/// Sentences with the punctuation missing. Used by Punctuation & Expression.
/// Put __ for every missing mark, and give one entry for each gap, in order.
/// An entry with two marks, such as '.!', accepts either of them.
const List<PunctuationItem> punctuationItems = [
  // Level 1 (A1)
  PunctuationItem(
    sentenceWithBlanks: 'How are you __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'My name is Riya __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Where is my shoe __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'I like mangoes __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Can you swim __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The dog is asleep __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'What is your name __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'We are at the park __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Is this your bag __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'She has a blue kite __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Do you like rice __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The sun is hot __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Who is that boy __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'I can ride a bike __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Where do you live __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'My cat is black __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'When is your birthday __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'It is time for bed __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Are you six __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Dad is in the kitchen __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'What is in the box __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The bus is here __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Can I come too __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'We have two rabbits __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Is it raining __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'I lost my tooth __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'How old is your sister __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The frog is in the pond __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Do birds have teeth __',
    correctPunctuation: ['?'],
    level: 'A1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'This is my best friend __',
    correctPunctuation: ['.'],
    level: 'A1',
  ),

  // Level 2 (A2)
  PunctuationItem(
    sentenceWithBlanks: 'I like apples __ bananas and grapes __',
    correctPunctuation: [',', '.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'We saw a lion __ a tiger and a bear __',
    correctPunctuation: [',', '.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Wow __ That is amazing __',
    correctPunctuation: ['!', '!.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Hello __ how are you today __',
    correctPunctuation: [',', '?'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Ouch __ I hurt my toe __',
    correctPunctuation: ['!', '.!'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Riya __ can you help me __',
    correctPunctuation: [',', '?'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'I have a pen __ a book and a ruler __',
    correctPunctuation: [',', '.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Hurray __ We won the match __',
    correctPunctuation: ['!', '!.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Yes __ I would love to come __',
    correctPunctuation: [',', '.!'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'No __ I did not eat the cake __',
    correctPunctuation: [',', '.!'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Where are my socks __ Have you seen them __',
    correctPunctuation: ['?', '?'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'It is cold today __ Where is your coat __',
    correctPunctuation: ['.!', '?'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Help __ I am stuck in the mud __',
    correctPunctuation: ['!', '!.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'First __ wash your hands __',
    correctPunctuation: [',', '.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'We need milk __ eggs and flour __',
    correctPunctuation: [',', '.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'What is the time __ Are we late __',
    correctPunctuation: ['?', '?'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Please __ may I have some water __',
    correctPunctuation: [',', '?'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Look __ There is a rainbow __',
    correctPunctuation: ['!', '!.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'My dog is brown __ Her name is Coco __',
    correctPunctuation: ['.', '.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Mum __ Dad and I went to the zoo __',
    correctPunctuation: [',', '.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Watch out __ The floor is wet __',
    correctPunctuation: ['!', '!.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Are you ready __ Let’s go __',
    correctPunctuation: ['?', '!.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The sky is dark __ I think it will rain __',
    correctPunctuation: ['.', '.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Happy birthday __ Here is your present __',
    correctPunctuation: ['!', '.!'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Thank you __ Grandma __',
    correctPunctuation: [',', '.!'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'On Sunday __ we went swimming __',
    correctPunctuation: [',', '.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Who is at the door __ Is it Grandpa __',
    correctPunctuation: ['?', '?'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Oh no __ My ice cream fell __',
    correctPunctuation: ['!', '!.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'I love red __ blue and green __',
    correctPunctuation: [',', '.'],
    level: 'A2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Can you hear that __ It sounds like a drum __',
    correctPunctuation: ['?', '.!'],
    level: 'A2',
  ),

  // Level 3 (B1)
  PunctuationItem(
    sentenceWithBlanks: 'It__s raining outside __',
    correctPunctuation: ['\'', '.'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'I can__t find my shoes __',
    correctPunctuation: ['\'', '.!'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'That is Sara__s bicycle __',
    correctPunctuation: ['\'', '.'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'We__re going to the beach __',
    correctPunctuation: ['\'', '.!'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Don__t worry, be happy __',
    correctPunctuation: ['\'', '.!'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'After lunch __ we played chess __',
    correctPunctuation: [',', '.'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The dog__s tail is fluffy __',
    correctPunctuation: ['\'', '.'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'What__s for dinner __',
    correctPunctuation: ['\'', '?'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Mum said, __Wash your hands.__',
    correctPunctuation: ['"', '"'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: '__Where are you going?__ asked Ali.',
    correctPunctuation: ['"', '"'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Let__s build a den __',
    correctPunctuation: ['\'', '.!'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'When it rains __ the frogs sing __',
    correctPunctuation: [',', '.'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'My brother__s room is a mess __',
    correctPunctuation: ['\'', '.!'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'He shouted, __Goal!__',
    correctPunctuation: ['"', '"'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'If you are cold __ put on a jumper __',
    correctPunctuation: [',', '.'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'You__re my best friend __',
    correctPunctuation: ['\'', '.!'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'We packed apples __ water and a map __',
    correctPunctuation: [',', '.'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'She isn__t late, is she __',
    correctPunctuation: ['\'', '?'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'I__ve lost my pencil __',
    correctPunctuation: ['\'', '.!'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: '__I love this song,__ said Meera.',
    correctPunctuation: ['"', '"'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Look out __ There is a snake __',
    correctPunctuation: ['!', '!.'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Mum, can I have a mango __',
    correctPunctuation: ['?'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'My best friends are Ali __ Tara and Zoe __',
    correctPunctuation: [',', '.'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'It__s my turn to feed the cat __',
    correctPunctuation: ['\'', '.!'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Where did you put Dad__s keys __',
    correctPunctuation: ['\'', '?'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'We didn__t see the lion __',
    correctPunctuation: ['\'', '.'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: '__Come and play!__ shouted Riya.',
    correctPunctuation: ['"', '"'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Before bed __ I read a story __',
    correctPunctuation: [',', '.'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Yes, that__s my hat __',
    correctPunctuation: ['\'', '.!'],
    level: 'B1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'She said, __I am hungry.__',
    correctPunctuation: ['"', '"'],
    level: 'B1',
  ),

  // Level 4 (B2)
  PunctuationItem(
    sentenceWithBlanks: 'There are three colours __ red, blue and green __',
    correctPunctuation: [':', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'It was very late __ we were still awake __',
    correctPunctuation: [';', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The girls__ team won the match __',
    correctPunctuation: ['\'', '.!'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks:
        'Bring the following __ a hat, a towel and some water __',
    correctPunctuation: [':', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'However __ nobody believed him __',
    correctPunctuation: [',', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The dogs__ bowls were empty __',
    correctPunctuation: ['\'', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'He had one wish __ to fly __',
    correctPunctuation: [':', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'I opened the box __ it was empty __',
    correctPunctuation: [';:', '.!'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: '__Hurry up!__ called Dad.',
    correctPunctuation: ['"', '"'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The moon rose __ the wolves began to howl __',
    correctPunctuation: [';', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'My sister, who is six __ can swim __',
    correctPunctuation: [',', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'She asked, __Is it time yet?__',
    correctPunctuation: ['"', '"'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The children__s paintings were on the wall __',
    correctPunctuation: ['\'', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Remember this __ never feed the monkeys __',
    correctPunctuation: [':', '.!'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Although he was tired __ he kept running __',
    correctPunctuation: [',', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The recipe needs two things __ time and patience __',
    correctPunctuation: [':', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'We have lived in Pune __ Delhi and Kochi __',
    correctPunctuation: [',', '.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The ladies__ hats were enormous __',
    correctPunctuation: ['\'', '.!'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Stop __ That’s my sandwich __',
    correctPunctuation: ['!', '!.'],
    level: 'B2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'It wasn__t a ghost __ it was only the cat.',
    correctPunctuation: ['\'', ';:'],
    level: 'B2',
  ),

  // Level 5 (C1)
  PunctuationItem(
    sentenceWithBlanks: 'The giraffe __see page 12__ is the tallest animal.',
    correctPunctuation: ['(', ')'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The UN __United Nations__ was founded in 1945.',
    correctPunctuation: ['(', ')'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Mozart __1756–1791__ wrote music when he was five.',
    correctPunctuation: ['(', ')'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'There is only one rule __ never give up __',
    correctPunctuation: [':', '.!'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The sky darkened __ a storm was coming __',
    correctPunctuation: [';:', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The boys__ shoes were covered in mud __',
    correctPunctuation: ['\'', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Some people love the rain __ others hide from it __',
    correctPunctuation: [';', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'If I were you __ I would apologise __',
    correctPunctuation: [',', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Tara, my cousin __ is an artist __',
    correctPunctuation: [',', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: '__What a view!__ gasped the climber.',
    correctPunctuation: ['"', '"'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'It is a well__known story about a fox __',
    correctPunctuation: ['-', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'I have a six__year__old cousin.',
    correctPunctuation: ['-', '-'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The king, however __ was not amused __',
    correctPunctuation: [',', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'You need three things __ string, glue and patience __',
    correctPunctuation: [':', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The twins__ birthday is in June __',
    correctPunctuation: ['\'', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'He whispered, __Don’t look behind you.__',
    correctPunctuation: ['"', '"'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The plan was simple __ climb the wall and run __',
    correctPunctuation: [':', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The lake was frozen __ nobody dared to cross it __',
    correctPunctuation: [';', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'It__s a pity that the puppy hurt its paw __',
    correctPunctuation: ['\'', '.'],
    level: 'C1',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Wait __ I have forgotten my bag __',
    correctPunctuation: ['!', '!.'],
    level: 'C1',
  ),

  // Level 6 (C2)
  PunctuationItem(
    sentenceWithBlanks: 'Marie Curie __1867–1934__ won two Nobel Prizes.',
    correctPunctuation: ['(', ')'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks:
        'The play lasts for two hours __including the interval__.',
    correctPunctuation: ['(', ')'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The word __serendipity__ means a happy accident.',
    correctPunctuation: ['"', '"'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The word __nice__ once meant foolish.',
    correctPunctuation: ['"', '"'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Some birds migrate __ others stay all winter __',
    correctPunctuation: [';', '.'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks:
        'She packed for every kind of weather __ sun, snow and storms __',
    correctPunctuation: [':', '.'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks:
        'The crown, which was stolen in 1900 __ has never been found __',
    correctPunctuation: [',', '.'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks:
        'To the scientists__ surprise, the experiment worked __',
    correctPunctuation: ['\'', '.!'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'He asked whether I was ready __',
    correctPunctuation: ['.'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'I wonder where the time went __',
    correctPunctuation: ['.'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Is it true, she wondered, that whales sing __',
    correctPunctuation: ['?'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The creaking door opened __ no one was there __',
    correctPunctuation: [';:', '.!'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'It was a once__in__a__lifetime chance.',
    correctPunctuation: ['-', '-', '-'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The well__known author signed my book __',
    correctPunctuation: ['-', '.'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'Nevertheless __ the expedition continued __',
    correctPunctuation: [',', '.'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks:
        'Bring tea, which is hot __ juice, which is cold __ and cake.',
    correctPunctuation: [';', ';'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The museum opens at nine __ it closes at five __',
    correctPunctuation: [';', '.'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks:
        'He had all he needed __ a boat, a map and a brave heart __',
    correctPunctuation: [':', '.'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks: 'The children__s laughter echoed through the castle __',
    correctPunctuation: ['\'', '.'],
    level: 'C2',
  ),
  PunctuationItem(
    sentenceWithBlanks:
        'We left early __ otherwise __ we would have missed the comet.',
    correctPunctuation: [';', ','],
    level: 'C2',
  ),
];
