import '../model/cefr_data.dart';

/// Sentences that get mixed up. Used by Word Jumble and Find My Level.
/// The capital letter and the full stop stay on their words as clues.
const List<JumbleTask> jumbleTasks = [
  // Level 1 (A1)
  JumbleTask.sentence('I am happy.', level: 'A1'),
  JumbleTask.sentence('The dog is big.', level: 'A1'),
  JumbleTask.sentence('She has a kite.', level: 'A1'),
  JumbleTask.sentence('We go to school.', level: 'A1'),
  JumbleTask.sentence('The cat is black.', level: 'A1'),
  JumbleTask.sentence('I like red apples.', level: 'A1'),
  JumbleTask.sentence('The sun is hot.', level: 'A1'),
  JumbleTask.sentence('He can swim.', level: 'A1'),
  JumbleTask.sentence('My bag is blue.', level: 'A1'),
  JumbleTask.sentence('This is my book.', level: 'A1'),
  JumbleTask.sentence('We play with a ball.', level: 'A1'),
  JumbleTask.sentence('The baby is asleep.', level: 'A1'),
  JumbleTask.sentence('I see a bird.', level: 'A1'),
  JumbleTask.sentence('It is cold today.', level: 'A1'),
  JumbleTask.sentence('Mum is at home.', level: 'A1'),
  JumbleTask.sentence('The frog can jump.', level: 'A1'),
  JumbleTask.sentence('They are my friends.', level: 'A1'),
  JumbleTask.sentence('I have two hands.', level: 'A1'),
  JumbleTask.sentence('The bus is late.', level: 'A1'),
  JumbleTask.sentence('He rides a bike.', level: 'A1'),
  JumbleTask.sentence('My name is Tara.', level: 'A1'),
  JumbleTask.sentence('The fish can swim.', level: 'A1'),
  JumbleTask.sentence('She likes to sing.', level: 'A1'),
  JumbleTask.sentence('Dad has a hat.', level: 'A1'),
  JumbleTask.sentence('We eat rice.', level: 'A1'),
  JumbleTask.sentence('The moon is round.', level: 'A1'),
  JumbleTask.sentence('I can see you.', level: 'A1'),
  JumbleTask.sentence('The tree is tall.', level: 'A1'),
  JumbleTask.sentence('You are my friend.', level: 'A1'),
  JumbleTask.sentence('Look at the star.', level: 'A1'),

  // Level 2 (A2)
  JumbleTask.sentence('We went to the zoo on Sunday.', level: 'A2'),
  JumbleTask.sentence('The monkey ate all my bananas.', level: 'A2'),
  JumbleTask.sentence('My sister is playing in the garden.', level: 'A2'),
  JumbleTask.sentence('I brush my teeth every morning.', level: 'A2'),
  JumbleTask.sentence('The bird is making a nest.', level: 'A2'),
  JumbleTask.sentence('Please close the door quietly.', level: 'A2'),
  JumbleTask.sentence('We are going to the beach today.', level: 'A2'),
  JumbleTask.sentence('Can you help me please?', level: 'A2'),
  JumbleTask.sentence('The boy kicked the ball over the fence.', level: 'A2'),
  JumbleTask.sentence('I wash my hands before I eat.', level: 'A2'),
  JumbleTask.sentence('Grandma tells us funny stories.', level: 'A2'),
  JumbleTask.sentence('The train stops at our village.', level: 'A2'),
  JumbleTask.sentence('We planted seeds in the garden.', level: 'A2'),
  JumbleTask.sentence('My brother is afraid of spiders.', level: 'A2'),
  JumbleTask.sentence('The children ran to the gate.', level: 'A2'),
  JumbleTask.sentence('I gave Grandma a big hug.', level: 'A2'),
  JumbleTask.sentence('She wears a warm coat in winter.', level: 'A2'),
  JumbleTask.sentence('The puppy hid under the table.', level: 'A2'),
  JumbleTask.sentence('Dad is cooking dinner for us.', level: 'A2'),
  JumbleTask.sentence('What time does the film start?', level: 'A2'),
  JumbleTask.sentence('The moon shines brightly at night.', level: 'A2'),
  JumbleTask.sentence('We made a big sandcastle.', level: 'A2'),
  JumbleTask.sentence('The farmer feeds his cows every day.', level: 'A2'),
  JumbleTask.sentence('My shoes are too small for me.', level: 'A2'),
  JumbleTask.sentence('They are waiting for the bus.', level: 'A2'),
  JumbleTask.sentence('I can count up to one hundred.', level: 'A2'),
  JumbleTask.sentence('The cat is asleep on my bed.', level: 'A2'),
  JumbleTask.sentence('She drew a picture of me.', level: 'A2'),
  JumbleTask.sentence('Where did you put the scissors?', level: 'A2'),
  JumbleTask.sentence('Our teacher read us a long story.', level: 'A2'),

  // Level 3 (B1)
  JumbleTask.sentence('The children are building a treehouse.', level: 'B1'),
  JumbleTask.sentence('We visited the museum last Saturday.', level: 'B1'),
  JumbleTask.sentence('My friend forgot her umbrella again.', level: 'B1'),
  JumbleTask.sentence('The train arrived ten minutes late.', level: 'B1'),
  JumbleTask.sentence('She wrote a story about a dragon.', level: 'B1'),
  JumbleTask.sentence('We are going camping next month.', level: 'B1'),
  JumbleTask.sentence('He finished his homework before dinner.', level: 'B1'),
  JumbleTask.sentence('The puppy followed me to school.', level: 'B1'),
  JumbleTask.sentence('Our team won the final match.', level: 'B1'),
  JumbleTask.sentence('I have never seen a whale.', level: 'B1'),
  JumbleTask.sentence('They walked home through the forest.', level: 'B1'),
  JumbleTask.sentence('The magician pulled out a rabbit.', level: 'B1'),
  JumbleTask.sentence('Dolphins sleep with one eye open.', level: 'B1'),
  JumbleTask.sentence('You must not touch the painting.', level: 'B1'),
  JumbleTask.sentence('The stars look brighter in the village.', level: 'B1'),
  JumbleTask.sentence('My grandfather taught me to swim.', level: 'B1'),
  JumbleTask.sentence('The storm woke the whole village.', level: 'B1'),
  JumbleTask.sentence('She drew a map of the island.', level: 'B1'),
  JumbleTask.sentence('We planted twenty trees this year.', level: 'B1'),
  JumbleTask.sentence('The museum was closed on Monday.', level: 'B1'),
  JumbleTask.sentence(
    'My little sister wants to be an astronaut.',
    level: 'B1',
  ),
  JumbleTask.sentence('The parrot learned to say hello.', level: 'B1'),
  JumbleTask.sentence('We waited an hour for the bus.', level: 'B1'),
  JumbleTask.sentence('The bakery smells of fresh bread.', level: 'B1'),
  JumbleTask.sentence('Please tidy your room before you go out.', level: 'B1'),
  JumbleTask.sentence('The snake slid under a rock.', level: 'B1'),
  JumbleTask.sentence('He told us a joke about a penguin.', level: 'B1'),
  JumbleTask.sentence('They painted the fence bright yellow.', level: 'B1'),
  JumbleTask.sentence('I found an old coin in the garden.', level: 'B1'),
  JumbleTask.sentence('The river was too deep to cross.', level: 'B1'),

  // Level 4 (B2)
  JumbleTask.sentence('Although it rained, we had a picnic.', level: 'B2'),
  JumbleTask.sentence(
    'The explorers followed the river to the sea.',
    level: 'B2',
  ),
  JumbleTask.sentence('Nobody knew who had hidden the treasure.', level: 'B2'),
  JumbleTask.sentence(
    'If you mix blue and yellow, you get green.',
    level: 'B2',
  ),
  JumbleTask.sentence('The astronaut waved to the crowd below.', level: 'B2'),
  JumbleTask.sentence(
    'We should protect the animals of the rainforest.',
    level: 'B2',
  ),
  JumbleTask.sentence(
    'She was the first person to reach the top.',
    level: 'B2',
  ),
  JumbleTask.sentence(
    'Reading every day makes you a better writer.',
    level: 'B2',
  ),
  JumbleTask.sentence(
    'The bridge was built more than a century ago.',
    level: 'B2',
  ),
  JumbleTask.sentence('He apologised for breaking the window.', level: 'B2'),
  JumbleTask.sentence(
    'The scientist looked through her microscope.',
    level: 'B2',
  ),
  JumbleTask.sentence('My sister asks a hundred questions a day.', level: 'B2'),
  JumbleTask.sentence(
    'The penguins huddled together to keep warm.',
    level: 'B2',
  ),
  JumbleTask.sentence(
    'Our teacher explained why the sky is blue.',
    level: 'B2',
  ),
  JumbleTask.sentence('The desert is freezing cold at night.', level: 'B2'),
  JumbleTask.sentence(
    'I would rather read than watch television.',
    level: 'B2',
  ),
  JumbleTask.sentence(
    'They have been friends since they were five.',
    level: 'B2',
  ),
  JumbleTask.sentence(
    'An owl can turn its head almost backwards.',
    level: 'B2',
  ),
  JumbleTask.sentence('We watched the sunrise from the roof.', level: 'B2'),
  JumbleTask.sentence(
    'It was raining so hard that the road flooded.',
    level: 'B2',
  ),

  // Level 5 (C1)
  JumbleTask.sentence(
    'Not every spider spins a web to catch food.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'The more you practise, the easier it becomes.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'She had never felt so proud of her brother.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'By the time we arrived, the show had begun.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'The captain refused to leave the sinking ship.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'Everyone laughed when the rock began to walk.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'Scientists have discovered a frog smaller than a coin.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'Without sunlight, most plants would not survive.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'The library contains books in forty different languages.',
    level: 'C1',
  ),
  JumbleTask.sentence('He spoke so softly that nobody heard him.', level: 'C1'),
  JumbleTask.sentence(
    'Every snowflake begins as a tiny speck of dust.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'The tallest tree was struck by lightning twice.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'Few people believed that the machine would fly.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'It takes courage to admit that you were wrong.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'The orchestra practised until the sun went down.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'Unless we hurry, we will miss the eclipse.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'Bats find their way in the dark by listening.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'The river changes its course every few hundred years.',
    level: 'C1',
  ),
  JumbleTask.sentence(
    'Her voice echoed all the way down the tunnel.',
    level: 'C1',
  ),
  JumbleTask.sentence('I wish I had brought a warmer coat.', level: 'C1'),

  // Level 6 (C2)
  JumbleTask.sentence(
    'Had we left earlier, we would have seen the comet.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'Never before had the village been so silent.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'It was the last question that surprised everybody.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'The explorers were determined to go on, whatever the weather.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'Rarely does a mistake turn out to be so useful.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'What the detective overlooked was the colour of the ink.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'So quiet was the hall that we heard the clock.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'The more she learned, the more she wanted to know.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'If only the statue could tell us what it has seen.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'Much of the ocean floor has never been explored.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'Not until midnight did the storm finally pass.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'He behaved as though nothing unusual had happened.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'The theory was simple enough for a child to understand.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'Only by working together could they lift the stone.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'She would sooner climb the mountain than admit defeat.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'Starlight travels for years before it reaches us.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'No sooner had he sat down than the bell rang.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'The invention that changed the world began as an accident.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'Were it not for bees, many fruits would disappear.',
    level: 'C2',
  ),
  JumbleTask.sentence(
    'However hard he tried, the knot would not come loose.',
    level: 'C2',
  ),
];
