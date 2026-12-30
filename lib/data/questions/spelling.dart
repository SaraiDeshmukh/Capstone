import '../model/cefr_data.dart';

/// Sentences with letters missing from one word. Used by Fill in the Blanks, Jumbled Spelling and Find My Level.
/// Put one _ for every missing letter.
const List<SpellingTask> spellingTasks = [
  // Level 1 (A1)
  SpellingTask(prompt: 'The d_g is barking.', answer: 'dog', level: 'A1'),
  SpellingTask(prompt: 'I have a c_t.', answer: 'cat', level: 'A1'),
  SpellingTask(prompt: 'The s_n is hot.', answer: 'sun', level: 'A1'),
  SpellingTask(prompt: 'He wears a h_t.', answer: 'hat', level: 'A1'),
  SpellingTask(prompt: 'We go to school by b_s.', answer: 'bus', level: 'A1'),
  SpellingTask(prompt: 'I sleep in my b_d.', answer: 'bed', level: 'A1'),
  SpellingTask(prompt: 'I write with a p_n.', answer: 'pen', level: 'A1'),
  SpellingTask(prompt: 'The c_w gives us milk.', answer: 'cow', level: 'A1'),
  SpellingTask(prompt: 'The p_g is pink.', answer: 'pig', level: 'A1'),
  SpellingTask(prompt: 'The h_n lays an egg.', answer: 'hen', level: 'A1'),
  SpellingTask(prompt: 'The fr_g can jump.', answer: 'frog', level: 'A1'),
  SpellingTask(prompt: 'The b_rd can fly.', answer: 'bird', level: 'A1'),
  SpellingTask(prompt: 'A f_sh swims in the sea.', answer: 'fish', level: 'A1'),
  SpellingTask(prompt: 'I drink m_lk.', answer: 'milk', level: 'A1'),
  SpellingTask(prompt: 'We eat birthday c_ke.', answer: 'cake', level: 'A1'),
  SpellingTask(prompt: 'I read a b__k.', answer: 'book', level: 'A1'),
  SpellingTask(prompt: 'I kick the b_ll.', answer: 'ball', level: 'A1'),
  SpellingTask(
    prompt: 'The m__n is out at night.',
    answer: 'moon',
    level: 'A1',
  ),
  SpellingTask(
    prompt: 'I can see a st_r in the sky.',
    answer: 'star',
    level: 'A1',
  ),
  SpellingTask(prompt: 'The tr__ is tall.', answer: 'tree', level: 'A1'),
  SpellingTask(prompt: 'This is my h__se.', answer: 'house', level: 'A1'),
  SpellingTask(prompt: 'Please shut the d__r.', answer: 'door', level: 'A1'),
  SpellingTask(prompt: 'I can fly a k_te.', answer: 'kite', level: 'A1'),
  SpellingTask(prompt: 'The l_on can roar.', answer: 'lion', level: 'A1'),
  SpellingTask(prompt: 'The d_ck says quack.', answer: 'duck', level: 'A1'),
  SpellingTask(prompt: 'The school b_ll rings.', answer: 'bell', level: 'A1'),
  SpellingTask(prompt: 'Hold my h_nd.', answer: 'hand', level: 'A1'),
  SpellingTask(prompt: 'I eat an a_ple.', answer: 'apple', level: 'A1'),
  SpellingTask(prompt: 'The b_by is asleep.', answer: 'baby', level: 'A1'),
  SpellingTask(prompt: 'I put on my sh__.', answer: 'shoe', level: 'A1'),
  SpellingTask(prompt: 'I get wet in the r__n.', answer: 'rain', level: 'A1'),
  SpellingTask(prompt: 'We go out in the b__t.', answer: 'boat', level: 'A1'),

  // Level 2 (A2)
  SpellingTask(
    prompt: 'The mon_ey likes bananas.',
    answer: 'monkey',
    level: 'A2',
  ),
  SpellingTask(
    prompt: 'The rab__t has long ears.',
    answer: 'rabbit',
    level: 'A2',
  ),
  SpellingTask(prompt: 'The b_nan_ is yellow.', answer: 'banana', level: 'A2'),
  SpellingTask(prompt: 'Mum cuts the or_n_e.', answer: 'orange', level: 'A2'),
  SpellingTask(prompt: 'I brush my t__th.', answer: 'teeth', level: 'A2'),
  SpellingTask(prompt: 'We eat at the t_bl_.', answer: 'table', level: 'A2'),
  SpellingTask(prompt: 'The cl__k says nine.', answer: 'clock', level: 'A2'),
  SpellingTask(prompt: 'Sit on the ch__r.', answer: 'chair', level: 'A2'),
  SpellingTask(prompt: 'I like br__d and jam.', answer: 'bread', level: 'A2'),
  SpellingTask(
    prompt: 'A bee is on the fl_w_r.',
    answer: 'flower',
    level: 'A2',
  ),
  SpellingTask(prompt: 'Open your umbr__la.', answer: 'umbrella', level: 'A2'),
  SpellingTask(prompt: 'The t_g_r has stripes.', answer: 'tiger', level: 'A2'),
  SpellingTask(
    prompt: 'I wear gl_v_s when it is cold.',
    answer: 'gloves',
    level: 'A2',
  ),
  SpellingTask(
    prompt: 'The r__nb_w has seven colours.',
    answer: 'rainbow',
    level: 'A2',
  ),
  SpellingTask(
    prompt: 'Our t__ch_r reads us a story.',
    answer: 'teacher',
    level: 'A2',
  ),
  SpellingTask(prompt: 'I draw with a p_nc_l.', answer: 'pencil', level: 'A2'),
  SpellingTask(
    prompt: 'The b_tt_rfly is pretty.',
    answer: 'butterfly',
    level: 'A2',
  ),
  SpellingTask(
    prompt: 'The el__hant has a trunk.',
    answer: 'elephant',
    level: 'A2',
  ),
  SpellingTask(prompt: 'The p_rr_t can talk.', answer: 'parrot', level: 'A2'),
  SpellingTask(prompt: 'He plays the g__t_r.', answer: 'guitar', level: 'A2'),
  SpellingTask(prompt: 'The tr__n is late.', answer: 'train', level: 'A2'),
  SpellingTask(prompt: 'My m_th_r is kind.', answer: 'mother', level: 'A2'),
  SpellingTask(prompt: 'We swim in the r_v_r.', answer: 'river', level: 'A2'),
  SpellingTask(
    prompt: 'Dad is in the k_tch_n.',
    answer: 'kitchen',
    level: 'A2',
  ),
  SpellingTask(
    prompt: 'I blew up a red b_ll__n.',
    answer: 'balloon',
    level: 'A2',
  ),
  SpellingTask(
    prompt: 'The r_ck_t went into space.',
    answer: 'rocket',
    level: 'A2',
  ),
  SpellingTask(
    prompt: 'The king wears a gold cr_wn.',
    answer: 'crown',
    level: 'A2',
  ),
  SpellingTask(
    prompt: 'My fr__nd makes me laugh.',
    answer: 'friend',
    level: 'A2',
  ),
  SpellingTask(
    prompt: 'Wash your hands with s__p.',
    answer: 'soap',
    level: 'A2',
  ),
  SpellingTask(
    prompt: 'The sp_d_r has eight legs.',
    answer: 'spider',
    level: 'A2',
  ),
  SpellingTask(prompt: 'We crossed the br_dg_.', answer: 'bridge', level: 'A2'),
  SpellingTask(
    prompt: 'The c_stl_ has tall towers.',
    answer: 'castle',
    level: 'A2',
  ),

  // Level 3 (B1)
  SpellingTask(
    prompt: 'We borrow books from the li___ry.',
    answer: 'library',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'The we___er was cloudy all week.',
    answer: 'weather',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'I looked up the word in a dic____ary.',
    answer: 'dictionary',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'The sc____ist found a new planet.',
    answer: 'scientist',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'She plays the v___in in the school band.',
    answer: 'violin',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'We saw old bones at the m___um.',
    answer: 'museum',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'Our ap____ent is on the fifth floor.',
    answer: 'apartment',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'The jigsaw was very di____ult.',
    answer: 'difficult',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'He wore a ra____at in the storm.',
    answer: 'raincoat',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'My birthday is in Se____ber.',
    answer: 'September',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'A do___in swam beside our boat.',
    answer: 'dolphin',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'The queen lives in a p___ce.',
    answer: 'palace',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'We watched a film at the c___ma.',
    answer: 'cinema',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'Eat plenty of fresh veg____les.',
    answer: 'vegetables',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'A hel____ter flew over the airport.',
    answer: 'helicopter',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'I love ch____ate cake.',
    answer: 'chocolate',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'I sent my aunt a thank-you me___ge.',
    answer: 'message',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'Playing with fire is da____ous.',
    answer: 'dangerous',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'We built a san____tle at the beach.',
    answer: 'sandcastle',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'The st____er rang to say he was lost.',
    answer: 'stranger',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'We flew a kite on the mo____in.',
    answer: 'mountain',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'I keep my money in a p__se.',
    answer: 'purse',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'The aq____um was full of colourful fish.',
    answer: 'aquarium',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'My ba____ck is packed for school.',
    answer: 'backpack',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'A z__ra has black and white stripes.',
    answer: 'zebra',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'We heard the th___er from our house.',
    answer: 'thunder',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'She won first p__ze in the race.',
    answer: 'prize',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'The baby cr____ile hatched from an egg.',
    answer: 'crocodile',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'I can count up to a th____nd.',
    answer: 'thousand',
    level: 'B1',
  ),
  SpellingTask(
    prompt: 'We took a pho____aph of the whole family.',
    answer: 'photograph',
    level: 'B1',
  ),

  // Level 4 (B2)
  SpellingTask(
    prompt: 'Our ex_____ent turned the water purple.',
    answer: 'experiment',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'That story was really in______ing.',
    answer: 'interesting',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'The li____ing lit up the whole sky.',
    answer: 'lightning',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'We had a long di_____ion about the rules.',
    answer: 'discussion',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'She has a great im______ion.',
    answer: 'imagination',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'The main ch____ter in the story is a fox.',
    answer: 'character',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'The te______ure rises in summer.',
    answer: 'temperature',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'I need your as_____nce with this puzzle.',
    answer: 'assistance',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'Polar bears live in an icy en______ent.',
    answer: 'environment',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'The au____ce clapped for ten minutes.',
    answer: 'audience',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'He gave a clear ex______ion.',
    answer: 'explanation',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'I did not re____ise you in that mask.',
    answer: 'recognise',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'The dinosaur sk____on was huge.',
    answer: 'skeleton',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'It is ne____ary to wear a helmet.',
    answer: 'necessary',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'They explored the sea in a su____ine.',
    answer: 'submarine',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'The de____ive asked us five questions.',
    answer: 'detective',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'I have a su_____ion for a new game.',
    answer: 'suggestion',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'The be____ing of the film was exciting.',
    answer: 'beginning',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'She is a br____ant swimmer.',
    answer: 'brilliant',
    level: 'B2',
  ),
  SpellingTask(
    prompt: 'The two teams are very di____ent.',
    answer: 'different',
    level: 'B2',
  ),

  // Level 5 (C1)
  SpellingTask(
    prompt: 'The arc_______ist dug up an ancient pot.',
    answer: 'archaeologist',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'Her det_______ion helped her to win the final.',
    answer: 'determination',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'A ch_____on can change its colour.',
    answer: 'chameleon',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'The acrobat had ext_______ary balance.',
    answer: 'extraordinary',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'It was an em_______ing mistake.',
    answer: 'embarrassing',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'We learned the names of the con_______ions.',
    answer: 'constellations',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'The dancers moved to the r___hm of the drum.',
    answer: 'rhythm',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'Volcanoes are often unp_______ble.',
    answer: 'unpredictable',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'He is very en_______tic about space.',
    answer: 'enthusiastic',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'The ma______pt was written in a secret code.',
    answer: 'manuscript',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'She is a pr_______nal artist.',
    answer: 'professional',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'A bi_____hy is the story of someone’s life.',
    answer: 'biography',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'The li______se guided the ship through the storm.',
    answer: 'lighthouse',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'That is an in_____us invention.',
    answer: 'ingenious',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'The magician made the coin di_____ar.',
    answer: 'disappear',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'The co_____or of the orchestra waved his stick.',
    answer: 'conductor',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'The climbers took a tr______ous path.',
    answer: 'treacherous',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'We found a so____on to the problem.',
    answer: 'solution',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'The force of g____ty pulls us to the ground.',
    answer: 'gravity',
    level: 'C1',
  ),
  SpellingTask(
    prompt: 'The re______nce between the twins is amazing.',
    answer: 'resemblance',
    level: 'C1',
  ),

  // Level 6 (C2)
  SpellingTask(
    prompt: 'A met_______ist studies the weather.',
    answer: 'meteorologist',
    level: 'C2',
  ),
  SpellingTask(
    prompt: '“Buzz” is an example of on_______eia.',
    answer: 'onomatopoeia',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'They enjoyed the tr_______ity of the forest.',
    answer: 'tranquillity',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'The explorer’s journey was p_____us.',
    answer: 'perilous',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'Some sea creatures are bio_______cent.',
    answer: 'bioluminescent',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'She answered without he______on.',
    answer: 'hesitation',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'The inventor was ec_____ic and a little forgetful.',
    answer: 'eccentric',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'The twins are almost indis_______hable.',
    answer: 'indistinguishable',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'It took a co_______on of luck and hard work.',
    answer: 'combination',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'The storm was ca_______hic.',
    answer: 'catastrophic',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'The met_______sis of a caterpillar amazes scientists.',
    answer: 'metamorphosis',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'He has an ex_______al memory.',
    answer: 'exceptional',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'The cave was a la_____th of tunnels.',
    answer: 'labyrinth',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'The market was a ka_______ope of colours.',
    answer: 'kaleidoscope',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'The mi_______us monkey stole my hat.',
    answer: 'mischievous',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'The rocket left the Earth’s at______re.',
    answer: 'atmosphere',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'There was an an_______ent over the loudspeaker.',
    answer: 'announcement',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'Everyone had a different int_______tion of the poem.',
    answer: 'interpretation',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'The swimmers moved in perfect sync_______tion.',
    answer: 'synchronisation',
    level: 'C2',
  ),
  SpellingTask(
    prompt: 'The bridge is a ma_______ce of engineering.',
    answer: 'masterpiece',
    level: 'C2',
  ),
];
