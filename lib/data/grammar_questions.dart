// ============================================================
// Fahim App — Grammar Questions Bank (200+ سؤال)
// Location: lib/data/grammar_questions.dart
// كل المستويات: A1 → B2
// كل الأنواع: fill | error | correct
// ============================================================

import 'lesson_data.dart';

class GrammarQuestions {
  static const List<LessonContent> data = [

    // ═══════════════════════════════════════════════════════════
    // LEVEL A1: Basic Grammar (1-50)
    // ═══════════════════════════════════════════════════════════

    // ── To Be ──
    LessonContent(type: 'fill', question: 'She _____ a teacher.', options: ['am', 'is', 'are', 'be'], correctIndex: 1, explanation: 'Third person singular uses "is."'),
    LessonContent(type: 'fill', question: 'They _____ from Japan.', options: ['is', 'am', 'are', 'be'], correctIndex: 2, explanation: 'Plural subject "they" uses "are."'),
    LessonContent(type: 'fill', question: 'I _____ 25 years old.', options: ['is', 'am', 'are', 'be'], correctIndex: 1, explanation: 'First person "I" always uses "am."'),
    LessonContent(type: 'correct', question: 'Which sentence is correct?', options: ['He am a doctor.', 'He is a doctor.', 'He are a doctor.', 'He be a doctor.'], correctIndex: 1, explanation: 'Third person singular: He is.'),
    LessonContent(type: 'error', question: 'Find the error: "She are very happy today."', options: ['She', 'are', 'very', 'today'], correctIndex: 1, explanation: 'Should be "is" — She is very happy today.'),

    // ── Present Simple ──
    LessonContent(type: 'fill', question: 'He _____ to school every day.', options: ['go', 'goes', 'going', 'gone'], correctIndex: 1, explanation: 'Third person singular adds -es: goes.'),
    LessonContent(type: 'fill', question: 'She _____ English very well.', options: ['speak', 'speaks', 'speaking', 'spoke'], correctIndex: 1, explanation: 'Third person singular: speaks.'),
    LessonContent(type: 'fill', question: 'They _____ football on Fridays.', options: ['plays', 'play', 'playing', 'played'], correctIndex: 1, explanation: 'Plural subject uses base form: play.'),
    LessonContent(type: 'fill', question: 'He _____ not like coffee.', options: ['do', 'does', 'is', 'has'], correctIndex: 1, explanation: 'Third person negative: does not.'),
    LessonContent(type: 'error', question: 'Find the error: "She don\'t like pizza."', options: ['She', 'don\'t', 'like', 'pizza'], correctIndex: 1, explanation: 'Should be "doesn\'t" — She doesn\'t like pizza.'),
    LessonContent(type: 'correct', question: 'Which sentence is correct?', options: ['He drink water.', 'He drinks water.', 'He drinking water.', 'He drinked water.'], correctIndex: 1, explanation: 'Present simple third person: drinks.'),

    // ── Articles ──
    LessonContent(type: 'fill', question: 'She is _____ engineer.', options: ['a', 'an', 'the', '—'], correctIndex: 1, explanation: '"An" before vowel sounds: an engineer.'),
    LessonContent(type: 'fill', question: 'I saw _____ cat in the garden.', options: ['a', 'an', 'the', '—'], correctIndex: 0, explanation: '"A" before consonant sounds for first mention.'),
    LessonContent(type: 'fill', question: '_____ sun rises in the east.', options: ['A', 'An', 'The', '—'], correctIndex: 2, explanation: '"The" for unique things: the sun.'),
    LessonContent(type: 'error', question: 'Find the error: "He is a honest man."', options: ['He', 'a', 'honest', 'man'], correctIndex: 1, explanation: 'Should be "an" — honest starts with a vowel sound.'),

    // ── Pronouns ──
    LessonContent(type: 'fill', question: 'This book belongs to Mary. It is _____.', options: ['her', 'hers', 'she', 'herself'], correctIndex: 1, explanation: 'Possessive pronoun without noun: hers.'),
    LessonContent(type: 'fill', question: '_____ are going to the park.', options: ['Us', 'We', 'Our', 'Ours'], correctIndex: 1, explanation: 'Subject pronoun: We.'),
    LessonContent(type: 'fill', question: 'I gave _____ the book.', options: ['he', 'his', 'him', 'himself'], correctIndex: 2, explanation: 'Object pronoun after verb: him.'),

    // ── Prepositions ──
    LessonContent(type: 'fill', question: 'The meeting is _____ Monday.', options: ['in', 'on', 'at', 'by'], correctIndex: 1, explanation: '"On" for days: on Monday.'),
    LessonContent(type: 'fill', question: 'I wake up _____ 7 o\'clock.', options: ['in', 'on', 'at', 'by'], correctIndex: 2, explanation: '"At" for specific times: at 7 o\'clock.'),
    LessonContent(type: 'fill', question: 'She was born _____ 1995.', options: ['in', 'on', 'at', 'by'], correctIndex: 0, explanation: '"In" for years: in 1995.'),
    LessonContent(type: 'fill', question: 'The cat is _____ the table.', options: ['under', 'at', 'in', 'on'], correctIndex: 0, explanation: '"Under" means below/beneath the table.'),
    LessonContent(type: 'error', question: 'Find the error: "I will see you at Friday."', options: ['I', 'see', 'at', 'Friday'], correctIndex: 2, explanation: 'Should be "on" — on Friday.'),

    // ── There is / There are ──
    LessonContent(type: 'fill', question: 'There _____ a book on the desk.', options: ['is', 'are', 'am', 'be'], correctIndex: 0, explanation: 'Singular: There is a book.'),
    LessonContent(type: 'fill', question: 'There _____ many students in the class.', options: ['is', 'are', 'am', 'was'], correctIndex: 1, explanation: 'Plural: There are many students.'),

    // ── Can / Can't ──
    LessonContent(type: 'fill', question: 'She _____ swim very well.', options: ['can', 'cans', 'could to', 'can to'], correctIndex: 0, explanation: '"Can" + base form for ability.'),
    LessonContent(type: 'fill', question: 'He _____ drive. He doesn\'t have a license.', options: ['can', 'can\'t', 'must', 'should'], correctIndex: 1, explanation: '"Can\'t" for inability.'),

    // ── Plurals ──
    LessonContent(type: 'correct', question: 'Which is the correct plural?', options: ['childs', 'childrens', 'children', 'child'], correctIndex: 2, explanation: 'Irregular plural: children.'),
    LessonContent(type: 'correct', question: 'Which is the correct plural?', options: ['womans', 'womens', 'women', 'womanses'], correctIndex: 2, explanation: 'Irregular plural: women.'),
    LessonContent(type: 'fill', question: 'There are three _____ on the table.', options: ['knife', 'knifes', 'knives', 'knive'], correctIndex: 2, explanation: 'Knife → knives (f → ves).'),

    // ── Possessives ──
    LessonContent(type: 'fill', question: 'This is _____ car.', options: ['John', 'John\'s', 'Johns', 'Johns\''], correctIndex: 1, explanation: 'Apostrophe + s for possession: John\'s.'),
    LessonContent(type: 'error', question: 'Find the error: "The childrens\' toys are broken."', options: ['The', 'childrens\'', 'toys', 'broken'], correctIndex: 1, explanation: 'Should be "children\'s" — irregular plural + \'s.'),

    // ── Imperatives ──
    LessonContent(type: 'correct', question: 'Which is a correct imperative?', options: ['You close the door.', 'Close the door.', 'Closing the door.', 'To close the door.'], correctIndex: 1, explanation: 'Imperative uses base form: Close the door.'),

    // ── Question Words ──
    LessonContent(type: 'fill', question: '_____ is your name?', options: ['Who', 'What', 'Where', 'When'], correctIndex: 1, explanation: '"What" for asking about things/names.'),
    LessonContent(type: 'fill', question: '_____ do you live?', options: ['What', 'Who', 'Where', 'When'], correctIndex: 2, explanation: '"Where" for asking about places.'),
    LessonContent(type: 'fill', question: '_____ did you arrive?', options: ['What', 'Where', 'Who', 'When'], correctIndex: 3, explanation: '"When" for asking about time.'),

    // ── Countable / Uncountable ──
    LessonContent(type: 'fill', question: 'How _____ water do you need?', options: ['many', 'much', 'few', 'several'], correctIndex: 1, explanation: '"Much" for uncountable nouns.'),
    LessonContent(type: 'fill', question: 'How _____ apples are there?', options: ['much', 'many', 'little', 'amount'], correctIndex: 1, explanation: '"Many" for countable nouns.'),
    LessonContent(type: 'fill', question: 'There is _____ milk in the fridge.', options: ['a few', 'a little', 'many', 'several'], correctIndex: 1, explanation: '"A little" for uncountable nouns.'),
    LessonContent(type: 'fill', question: 'I have _____ friends in this city.', options: ['a little', 'a few', 'much', 'amount'], correctIndex: 1, explanation: '"A few" for countable nouns.'),

    // ── Past Simple (regular) ──
    LessonContent(type: 'fill', question: 'She _____ the door and left.', options: ['close', 'closes', 'closed', 'closing'], correctIndex: 2, explanation: 'Past simple regular: closed.'),
    LessonContent(type: 'fill', question: 'They _____ to Paris last summer.', options: ['travel', 'traveled', 'traveling', 'travels'], correctIndex: 1, explanation: 'Past simple regular: traveled.'),
    LessonContent(type: 'fill', question: 'I _____ TV yesterday evening.', options: ['watch', 'watches', 'watched', 'watching'], correctIndex: 2, explanation: 'Past simple: watched.'),

    // ── Past Simple (irregular) ──
    LessonContent(type: 'fill', question: 'He _____ to the store yesterday.', options: ['go', 'goes', 'went', 'gone'], correctIndex: 2, explanation: 'Irregular past: go → went.'),
    LessonContent(type: 'fill', question: 'She _____ a beautiful song.', options: ['sing', 'sang', 'sung', 'singed'], correctIndex: 1, explanation: 'Irregular past: sing → sang.'),
    LessonContent(type: 'fill', question: 'I _____ breakfast at 7 AM.', options: ['eat', 'ate', 'eaten', 'eated'], correctIndex: 1, explanation: 'Irregular past: eat → ate.'),
    LessonContent(type: 'fill', question: 'They _____ the answer immediately.', options: ['know', 'knew', 'known', 'knowed'], correctIndex: 1, explanation: 'Irregular past: know → knew.'),
    LessonContent(type: 'error', question: 'Find the error: "He goed to school early."', options: ['He', 'goed', 'to', 'early'], correctIndex: 1, explanation: 'Should be "went" — irregular past of go.'),

    // ═══════════════════════════════════════════════════════════
    // LEVEL A2: Elementary Grammar (51-100)
    // ═══════════════════════════════════════════════════════════

    // ── Present Continuous ──
    LessonContent(type: 'fill', question: 'She _____ right now.', options: ['study', 'studies', 'is studying', 'studied'], correctIndex: 2, explanation: 'Present continuous: is + -ing for now.'),
    LessonContent(type: 'fill', question: 'They _____ football at the moment.', options: ['play', 'plays', 'are playing', 'played'], correctIndex: 2, explanation: 'Present continuous: are + -ing.'),
    LessonContent(type: 'error', question: 'Find the error: "He is play tennis now."', options: ['He', 'is', 'play', 'now'], correctIndex: 2, explanation: 'Should be "playing" — is playing.'),
    LessonContent(type: 'correct', question: 'Which sentence is correct?', options: ['I am go home.', 'I am going home.', 'I going home.', 'I am goes home.'], correctIndex: 1, explanation: 'Present continuous: am + going.'),

    // ── Past Continuous ──
    LessonContent(type: 'fill', question: 'I _____ when the phone rang.', options: ['sleep', 'slept', 'was sleeping', 'am sleeping'], correctIndex: 2, explanation: 'Past continuous for interrupted action: was + -ing.'),
    LessonContent(type: 'fill', question: 'They _____ dinner when I arrived.', options: ['have', 'had', 'were having', 'are having'], correctIndex: 2, explanation: 'Past continuous: were having.'),

    // ── Future (will / going to) ──
    LessonContent(type: 'fill', question: 'I _____ help you tomorrow.', options: ['will', 'am', 'going', 'do'], correctIndex: 0, explanation: '"Will" for future promises/decisions.'),
    LessonContent(type: 'fill', question: 'She _____ going to visit her parents.', options: ['will', 'is', 'does', 'has'], correctIndex: 1, explanation: '"Is going to" for planned future.'),
    LessonContent(type: 'fill', question: 'Look at the clouds! It _____ rain.', options: ['will', 'is going to', 'does', 'has'], correctIndex: 1, explanation: '"Going to" for predictions with evidence.'),

    // ── Comparatives ──
    LessonContent(type: 'fill', question: 'This book is _____ than that one.', options: ['interesting', 'more interesting', 'most interesting', 'interestinger'], correctIndex: 1, explanation: 'Long adjectives: more + adjective.'),
    LessonContent(type: 'fill', question: 'He is _____ than his brother.', options: ['tall', 'taller', 'tallest', 'more tall'], correctIndex: 1, explanation: 'Short adjectives: + er = taller.'),
    LessonContent(type: 'fill', question: 'This is the _____ movie I have ever seen.', options: ['good', 'better', 'best', 'goodest'], correctIndex: 2, explanation: 'Superlative irregular: good → best.'),
    LessonContent(type: 'fill', question: 'My car is _____ than yours.', options: ['fast', 'faster', 'fastest', 'more fast'], correctIndex: 1, explanation: 'Comparative: faster.'),
    LessonContent(type: 'error', question: 'Find the error: "She is more taller than me."', options: ['She', 'more taller', 'than', 'me'], correctIndex: 1, explanation: 'Don\'t use "more" with -er. Should be just "taller."'),

    // ── Superlatives ──
    LessonContent(type: 'fill', question: 'He is the _____ student in the class.', options: ['smart', 'smarter', 'smartest', 'most smart'], correctIndex: 2, explanation: 'Superlative: the + -est.'),
    LessonContent(type: 'fill', question: 'This is the _____ expensive hotel in town.', options: ['more', 'much', 'most', 'very'], correctIndex: 2, explanation: 'Superlative: the most + long adjective.'),

    // ── Should / Must / Have to ──
    LessonContent(type: 'fill', question: 'You _____ see a doctor. You look sick.', options: ['should', 'can', 'might', 'would'], correctIndex: 0, explanation: '"Should" for advice.'),
    LessonContent(type: 'fill', question: 'Students _____ wear uniforms. It\'s the rule.', options: ['should', 'might', 'must', 'could'], correctIndex: 2, explanation: '"Must" for obligation/rules.'),
    LessonContent(type: 'fill', question: 'You _____ drive without a license. It\'s illegal.', options: ['mustn\'t', 'don\'t have to', 'shouldn\'t', 'can\'t'], correctIndex: 0, explanation: '"Mustn\'t" for prohibition.'),
    LessonContent(type: 'fill', question: 'You _____ come if you don\'t want to. It\'s optional.', options: ['mustn\'t', 'don\'t have to', 'can\'t', 'shouldn\'t'], correctIndex: 1, explanation: '"Don\'t have to" = no obligation.'),

    // ── Adverbs of Frequency ──
    LessonContent(type: 'fill', question: 'She _____ goes to the gym. (3 times a week)', options: ['never', 'rarely', 'often', 'always'], correctIndex: 2, explanation: '"Often" = frequently, 3 times a week.'),
    LessonContent(type: 'correct', question: 'Which sentence has correct word order?', options: ['He always is late.', 'He is always late.', 'Always he is late.', 'He is late always.'], correctIndex: 1, explanation: 'Frequency adverb after "be": He is always late.'),

    // ── Conjunctions ──
    LessonContent(type: 'fill', question: 'I like tea _____ coffee.', options: ['but', 'and', 'or', 'so'], correctIndex: 1, explanation: '"And" to add: tea and coffee.'),
    LessonContent(type: 'fill', question: 'I was tired, _____ I went to bed early.', options: ['but', 'and', 'or', 'so'], correctIndex: 3, explanation: '"So" for result.'),
    LessonContent(type: 'fill', question: 'He studied hard, _____ he failed the exam.', options: ['so', 'because', 'but', 'and'], correctIndex: 2, explanation: '"But" for contrast.'),
    LessonContent(type: 'fill', question: 'I stayed home _____ I was sick.', options: ['but', 'so', 'because', 'or'], correctIndex: 2, explanation: '"Because" for reason.'),

    // ── Some / Any ──
    LessonContent(type: 'fill', question: 'Is there _____ milk in the fridge?', options: ['some', 'any', 'a', 'much'], correctIndex: 1, explanation: '"Any" in questions.'),
    LessonContent(type: 'fill', question: 'I need _____ help with this.', options: ['any', 'some', 'no', 'few'], correctIndex: 1, explanation: '"Some" in positive statements/requests.'),
    LessonContent(type: 'fill', question: 'There aren\'t _____ eggs left.', options: ['some', 'any', 'no', 'much'], correctIndex: 1, explanation: '"Any" in negative sentences.'),

    // ═══════════════════════════════════════════════════════════
    // LEVEL B1: Intermediate Grammar (101-160)
    // ═══════════════════════════════════════════════════════════

    // ── Present Perfect ──
    LessonContent(type: 'fill', question: 'She _____ to London three times.', options: ['has been', 'was', 'is', 'goes'], correctIndex: 0, explanation: 'Present perfect for life experience: has been.'),
    LessonContent(type: 'fill', question: 'I _____ finished my homework yet.', options: ['haven\'t', 'didn\'t', 'don\'t', 'wasn\'t'], correctIndex: 0, explanation: '"Haven\'t + yet" = not completed so far.'),
    LessonContent(type: 'fill', question: 'He has _____ here since 2020.', options: ['live', 'lived', 'living', 'lives'], correctIndex: 1, explanation: 'Present perfect: has + past participle.'),
    LessonContent(type: 'fill', question: 'Have you ever _____ sushi?', options: ['eat', 'ate', 'eaten', 'eating'], correctIndex: 2, explanation: 'Present perfect: have + eaten.'),
    LessonContent(type: 'fill', question: 'They have known each other _____ ten years.', options: ['since', 'for', 'during', 'while'], correctIndex: 1, explanation: '"For" + duration of time.'),
    LessonContent(type: 'fill', question: 'She has worked here _____ January.', options: ['for', 'since', 'during', 'from'], correctIndex: 1, explanation: '"Since" + point in time.'),
    LessonContent(type: 'error', question: 'Find the error: "I have went to Paris twice."', options: ['I', 'have went', 'to Paris', 'twice'], correctIndex: 1, explanation: 'Should be "have gone" or "have been."'),

    // ── Present Perfect Continuous ──
    LessonContent(type: 'fill', question: 'She has been _____ for three hours.', options: ['study', 'studied', 'studying', 'studies'], correctIndex: 2, explanation: 'Present perfect continuous: has been + -ing.'),
    LessonContent(type: 'fill', question: 'It _____ been raining all day.', options: ['has', 'have', 'is', 'was'], correctIndex: 0, explanation: '"It" uses "has" been.'),

    // ── Past Perfect ──
    LessonContent(type: 'fill', question: 'By the time I arrived, she _____ already left.', options: ['has', 'had', 'have', 'was'], correctIndex: 1, explanation: 'Past perfect: had + past participle.'),
    LessonContent(type: 'fill', question: 'He _____ never seen snow before he moved to Canada.', options: ['has', 'had', 'have', 'is'], correctIndex: 1, explanation: 'Past perfect: had never seen.'),
    LessonContent(type: 'fill', question: 'After she _____ dinner, she went to bed.', options: ['has', 'had', 'have', 'was'], correctIndex: 1, explanation: 'Past perfect: after she had had dinner.'),

    // ── Passive Voice ──
    LessonContent(type: 'fill', question: 'The cake _____ made by my mother.', options: ['is', 'was', 'were', 'been'], correctIndex: 1, explanation: 'Past passive: was + past participle.'),
    LessonContent(type: 'fill', question: 'English _____ spoken in many countries.', options: ['are', 'is', 'was', 'were'], correctIndex: 1, explanation: 'Present passive: is + spoken.'),
    LessonContent(type: 'fill', question: 'The homework must _____ submitted by Friday.', options: ['be', 'been', 'being', 'is'], correctIndex: 0, explanation: 'Passive with modal: must be + past participle.'),
    LessonContent(type: 'fill', question: 'The letter _____ delivered yesterday.', options: ['is', 'was', 'has', 'will'], correctIndex: 1, explanation: 'Past passive: was delivered.'),
    LessonContent(type: 'correct', question: 'Which is correct passive?', options: ['The window broke by the ball.', 'The window was broken by the ball.', 'The window broken by the ball.', 'The window is broke by the ball.'], correctIndex: 1, explanation: 'Passive: was + past participle (broken).'),

    // ── Conditionals (0, 1, 2) ──
    LessonContent(type: 'fill', question: 'If you heat water to 100°C, it _____.', options: ['boil', 'boils', 'will boil', 'would boil'], correctIndex: 1, explanation: 'Zero conditional: If + present, present (fact).'),
    LessonContent(type: 'fill', question: 'If it rains tomorrow, I _____ stay home.', options: ['will', 'would', 'had', 'am'], correctIndex: 0, explanation: 'First conditional: If + present, will + base.'),
    LessonContent(type: 'fill', question: 'If I _____ rich, I would travel the world.', options: ['am', 'was', 'were', 'be'], correctIndex: 2, explanation: 'Second conditional: If + were (unreal present).'),
    LessonContent(type: 'fill', question: 'If I had a car, I _____ drive to work.', options: ['will', 'would', 'can', 'do'], correctIndex: 1, explanation: 'Second conditional: would + base form.'),
    LessonContent(type: 'error', question: 'Find the error: "If I will see him, I will tell him."', options: ['If', 'will see', 'I will', 'tell him'], correctIndex: 1, explanation: 'Don\'t use "will" in the if-clause. Should be "If I see him."'),

    // ── Relative Clauses ──
    LessonContent(type: 'fill', question: 'The man _____ lives next door is a pilot.', options: ['which', 'who', 'whose', 'whom'], correctIndex: 1, explanation: '"Who" for people as subject.'),
    LessonContent(type: 'fill', question: 'The book _____ I bought is interesting.', options: ['who', 'which', 'whose', 'whom'], correctIndex: 1, explanation: '"Which/that" for things.'),
    LessonContent(type: 'fill', question: 'The girl _____ father is a doctor won the prize.', options: ['who', 'which', 'whose', 'whom'], correctIndex: 2, explanation: '"Whose" for possession.'),
    LessonContent(type: 'fill', question: 'This is the place _____ I was born.', options: ['which', 'who', 'where', 'when'], correctIndex: 2, explanation: '"Where" for places.'),

    // ── Reported Speech ──
    LessonContent(type: 'fill', question: 'He said he _____ tired.', options: ['is', 'was', 'will be', 'has been'], correctIndex: 1, explanation: 'Reported speech: is → was.'),
    LessonContent(type: 'fill', question: 'She told me she _____ come tomorrow.', options: ['will', 'would', 'can', 'shall'], correctIndex: 1, explanation: 'Reported speech: will → would.'),
    LessonContent(type: 'fill', question: 'He asked me where I _____.', options: ['live', 'lived', 'living', 'am living'], correctIndex: 1, explanation: 'Reported speech: present → past.'),
    LessonContent(type: 'fill', question: 'She said she _____ seen the movie.', options: ['has', 'had', 'have', 'was'], correctIndex: 1, explanation: 'Reported speech: has → had.'),

    // ── Used to ──
    LessonContent(type: 'fill', question: 'I _____ play tennis when I was young.', options: ['use to', 'used to', 'used', 'using to'], correctIndex: 1, explanation: '"Used to" for past habits.'),
    LessonContent(type: 'fill', question: 'She is used to _____ up early.', options: ['wake', 'waking', 'woke', 'waken'], correctIndex: 1, explanation: '"Is used to + gerund" = accustomed to.'),
    LessonContent(type: 'error', question: 'Find the error: "He use to live in London."', options: ['He', 'use', 'to live', 'London'], correctIndex: 1, explanation: 'Should be "used to" not "use to."'),

    // ── Gerunds & Infinitives ──
    LessonContent(type: 'fill', question: 'I enjoy _____ music.', options: ['listen', 'listening', 'to listen', 'listened'], correctIndex: 1, explanation: '"Enjoy" + gerund.'),
    LessonContent(type: 'fill', question: 'He decided _____ a new car.', options: ['buy', 'buying', 'to buy', 'bought'], correctIndex: 2, explanation: '"Decide" + infinitive.'),
    LessonContent(type: 'fill', question: 'She avoids _____ fast food.', options: ['eat', 'to eat', 'eating', 'ate'], correctIndex: 2, explanation: '"Avoid" + gerund.'),
    LessonContent(type: 'fill', question: 'I want _____ English fluently.', options: ['speak', 'speaking', 'to speak', 'spoke'], correctIndex: 2, explanation: '"Want" + infinitive.'),
    LessonContent(type: 'fill', question: 'He finished _____ the report.', options: ['write', 'to write', 'writing', 'wrote'], correctIndex: 2, explanation: '"Finish" + gerund.'),
    LessonContent(type: 'fill', question: 'I suggest _____ to the park.', options: ['go', 'to go', 'going', 'went'], correctIndex: 2, explanation: '"Suggest" + gerund.'),

    // ═══════════════════════════════════════════════════════════
    // LEVEL B2: Upper-Intermediate Grammar (161-210)
    // ═══════════════════════════════════════════════════════════

    // ── Third Conditional ──
    LessonContent(type: 'fill', question: 'If she _____ studied, she would have passed.', options: ['has', 'had', 'have', 'would'], correctIndex: 1, explanation: 'Third conditional: If + had + past participle.'),
    LessonContent(type: 'fill', question: 'If I had known, I _____ have helped.', options: ['will', 'would', 'can', 'should'], correctIndex: 1, explanation: 'Third conditional: would have + past participle.'),
    LessonContent(type: 'fill', question: 'He wouldn\'t have been late if he _____ earlier.', options: ['leaves', 'left', 'had left', 'has left'], correctIndex: 2, explanation: 'Third conditional: if + had left.'),
    LessonContent(type: 'error', question: 'Find the error: "If I would have known, I would have come."', options: ['If', 'would have known', 'I would', 'have come'], correctIndex: 1, explanation: 'Should be "had known" not "would have known" in if-clause.'),

    // ── Wish ──
    LessonContent(type: 'fill', question: 'I wish I _____ taller.', options: ['am', 'was', 'were', 'be'], correctIndex: 2, explanation: '"Wish" + were for unreal present.'),
    LessonContent(type: 'fill', question: 'I wish I _____ studied harder.', options: ['have', 'had', 'would', 'was'], correctIndex: 1, explanation: '"Wish" + past perfect for past regrets.'),
    LessonContent(type: 'fill', question: 'She wishes she _____ speak French.', options: ['can', 'could', 'will', 'may'], correctIndex: 1, explanation: '"Wish" + could for unreal ability.'),

    // ── Causatives ──
    LessonContent(type: 'fill', question: 'She had her hair _____ yesterday.', options: ['cut', 'cutting', 'to cut', 'cuts'], correctIndex: 0, explanation: 'Causative: had + object + past participle.'),
    LessonContent(type: 'fill', question: 'I got my car _____ last week.', options: ['repair', 'repaired', 'repairing', 'repairs'], correctIndex: 1, explanation: 'Causative: got + object + past participle.'),
    LessonContent(type: 'fill', question: 'The teacher made the students _____ the test again.', options: ['take', 'to take', 'taking', 'took'], correctIndex: 0, explanation: '"Make" + object + base form.'),
    LessonContent(type: 'fill', question: 'She let him _____ early.', options: ['leave', 'to leave', 'leaving', 'left'], correctIndex: 0, explanation: '"Let" + object + base form.'),

    // ── Modals (advanced) ──
    LessonContent(type: 'fill', question: 'He _____ be at home. His lights are on.', options: ['can\'t', 'must', 'shouldn\'t', 'won\'t'], correctIndex: 1, explanation: '"Must" for logical deduction (positive).'),
    LessonContent(type: 'fill', question: 'She _____ be at work. It\'s Sunday.', options: ['must', 'can\'t', 'should', 'will'], correctIndex: 1, explanation: '"Can\'t" for logical deduction (negative).'),
    LessonContent(type: 'fill', question: 'He _____ have forgotten about the meeting.', options: ['must', 'might', 'should', 'All are possible'], correctIndex: 3, explanation: 'All three modals work: must/might/should have + past participle.'),
    LessonContent(type: 'fill', question: 'You _____ have told me earlier!', options: ['should', 'must', 'can', 'will'], correctIndex: 0, explanation: '"Should have" for past criticism/regret.'),

    // ── Inversion ──
    LessonContent(type: 'fill', question: 'Not only did he pass, _____ he got the highest grade.', options: ['and', 'but', 'or', 'so'], correctIndex: 1, explanation: '"Not only...but (also)" correlative conjunction.'),
    LessonContent(type: 'fill', question: 'Hardly _____ I arrived when the phone rang.', options: ['did', 'had', 'have', 'was'], correctIndex: 1, explanation: 'Inversion: Hardly had I arrived...'),
    LessonContent(type: 'fill', question: 'Never _____ I seen such a beautiful sunset.', options: ['had', 'have', 'did', 'was'], correctIndex: 1, explanation: 'Inversion with "never": Never have I seen.'),

    // ── Cleft Sentences ──
    LessonContent(type: 'fill', question: 'It _____ John who broke the window.', options: ['is', 'was', 'were', 'has'], correctIndex: 1, explanation: 'Cleft sentence: It was... who/that...'),
    LessonContent(type: 'fill', question: 'What I need _____ a vacation.', options: ['are', 'is', 'were', 'has'], correctIndex: 1, explanation: '"What I need is..." — pseudo-cleft.'),

    // ── Mixed Conditionals ──
    LessonContent(type: 'fill', question: 'If I had studied medicine, I _____ a doctor now.', options: ['will be', 'would be', 'am', 'was'], correctIndex: 1, explanation: 'Mixed conditional: past cause → present result.'),
    LessonContent(type: 'fill', question: 'If she were braver, she _____ have spoken up yesterday.', options: ['will', 'would', 'can', 'did'], correctIndex: 1, explanation: 'Mixed conditional: present cause → past result.'),

    // ── Subjunctive ──
    LessonContent(type: 'fill', question: 'I suggest that he _____ on time.', options: ['arrives', 'arrive', 'arrived', 'arriving'], correctIndex: 1, explanation: 'Subjunctive after "suggest": base form.'),
    LessonContent(type: 'fill', question: 'It is essential that she _____ the meeting.', options: ['attends', 'attend', 'attended', 'attending'], correctIndex: 1, explanation: 'Subjunctive after "essential that": base form.'),

    // ── Participle Clauses ──
    LessonContent(type: 'fill', question: '_____ the door, he walked into the room.', options: ['Open', 'Opening', 'Opened', 'To open'], correctIndex: 1, explanation: 'Present participle clause: Opening...'),
    LessonContent(type: 'fill', question: '_____ by the news, she sat down.', options: ['Shock', 'Shocking', 'Shocked', 'To shock'], correctIndex: 2, explanation: 'Past participle clause (passive): Shocked by...'),

    // ── Advanced Passives ──
    LessonContent(type: 'fill', question: 'The house is believed _____ haunted.', options: ['be', 'to be', 'being', 'been'], correctIndex: 1, explanation: 'Passive reporting: is believed to be.'),
    LessonContent(type: 'fill', question: 'He is said _____ very intelligent.', options: ['be', 'to be', 'being', 'been'], correctIndex: 1, explanation: 'Passive reporting: is said to be.'),

    // ── Despite / In spite of / Although ──
    LessonContent(type: 'fill', question: '_____ the rain, we went for a walk.', options: ['Although', 'Despite', 'However', 'But'], correctIndex: 1, explanation: '"Despite" + noun/gerund.'),
    LessonContent(type: 'fill', question: '_____ he was tired, he continued working.', options: ['Despite', 'In spite of', 'Although', 'However'], correctIndex: 2, explanation: '"Although" + clause.'),
    LessonContent(type: 'error', question: 'Find the error: "Despite he was tired, he worked."', options: ['Despite', 'he was', 'tired', 'worked'], correctIndex: 0, explanation: '"Despite" needs a noun/gerund. Should be "Although" or "Despite being tired."'),

    // ── Phrasal Verb Patterns ──
    LessonContent(type: 'fill', question: 'She looks _____ to her vacation.', options: ['up', 'forward', 'after', 'into'], correctIndex: 1, explanation: '"Looks forward to" = anticipates.'),
    LessonContent(type: 'fill', question: 'Can you look _____ my cat while I\'m away?', options: ['for', 'after', 'up', 'into'], correctIndex: 1, explanation: '"Look after" = take care of.'),
    LessonContent(type: 'fill', question: 'He turned _____ the job offer.', options: ['on', 'off', 'down', 'up'], correctIndex: 2, explanation: '"Turn down" = reject.'),
    LessonContent(type: 'fill', question: 'She came _____ an old photo in the drawer.', options: ['up', 'across', 'into', 'over'], correctIndex: 1, explanation: '"Came across" = found by chance.'),
    LessonContent(type: 'fill', question: 'He put _____ the meeting until next week.', options: ['on', 'off', 'up', 'away'], correctIndex: 1, explanation: '"Put off" = postpone.'),
    LessonContent(type: 'fill', question: 'The plane took _____ on time.', options: ['on', 'off', 'up', 'out'], correctIndex: 1, explanation: '"Took off" = departed (airplane).'),

    // ── Tag Questions ──
    LessonContent(type: 'fill', question: 'She is a doctor, _____ she?', options: ['is', 'isn\'t', 'does', 'doesn\'t'], correctIndex: 1, explanation: 'Positive statement → negative tag: isn\'t she?'),
    LessonContent(type: 'fill', question: 'They don\'t like fish, _____ they?', options: ['don\'t', 'do', 'are', 'aren\'t'], correctIndex: 1, explanation: 'Negative statement → positive tag: do they?'),
    LessonContent(type: 'fill', question: 'He can swim, _____ he?', options: ['can', 'can\'t', 'does', 'doesn\'t'], correctIndex: 1, explanation: 'Positive with "can" → can\'t he?'),

    // ── Either / Neither ──
    LessonContent(type: 'fill', question: 'Neither Tom _____ Jerry came to the party.', options: ['or', 'and', 'nor', 'but'], correctIndex: 2, explanation: '"Neither...nor."'),
    LessonContent(type: 'fill', question: 'You can have _____ tea or coffee.', options: ['neither', 'either', 'both', 'nor'], correctIndex: 1, explanation: '"Either...or" for choices.'),

    // ── So / Such ──
    LessonContent(type: 'fill', question: 'It was _____ a beautiful day that we went to the beach.', options: ['so', 'such', 'very', 'too'], correctIndex: 1, explanation: '"Such + a + adjective + noun."'),
    LessonContent(type: 'fill', question: 'He was _____ tired that he fell asleep immediately.', options: ['such', 'so', 'very', 'too'], correctIndex: 1, explanation: '"So + adjective + that."'),

    // ═══════════════════════════════════════════════════════════
    // EXTRA: Mixed All Levels (211+)
    // ═══════════════════════════════════════════════════════════

    // ── More Error Finding ──
    LessonContent(type: 'error', question: 'Find the error: "He don\'t like swimming."', options: ['He', 'don\'t', 'like', 'swimming'], correctIndex: 1, explanation: 'Should be "doesn\'t" — third person singular.'),
    LessonContent(type: 'error', question: 'Find the error: "They was playing football."', options: ['They', 'was', 'playing', 'football'], correctIndex: 1, explanation: 'Should be "were" — They were playing.'),
    LessonContent(type: 'error', question: 'Find the error: "I have saw that movie before."', options: ['I', 'have saw', 'that movie', 'before'], correctIndex: 1, explanation: 'Should be "have seen" — past participle.'),
    LessonContent(type: 'error', question: 'Find the error: "She is more better than him."', options: ['She', 'more better', 'than', 'him'], correctIndex: 1, explanation: 'Double comparative. Should be just "better."'),
    LessonContent(type: 'error', question: 'Find the error: "The informations are incorrect."', options: ['The', 'informations', 'are', 'incorrect'], correctIndex: 1, explanation: '"Information" is uncountable — no plural.'),
    LessonContent(type: 'error', question: 'Find the error: "He suggested me to go."', options: ['He', 'suggested me', 'to go', '—'], correctIndex: 1, explanation: '"Suggest" + gerund or "suggest that." Not "suggest someone to."'),
    LessonContent(type: 'error', question: 'Find the error: "I am agree with you."', options: ['I', 'am agree', 'with', 'you'], correctIndex: 1, explanation: '"Agree" is a verb, not adjective. Should be "I agree."'),
    LessonContent(type: 'error', question: 'Find the error: "He can to swim very well."', options: ['He', 'can to', 'swim', 'very well'], correctIndex: 1, explanation: '"Can" + base form directly. No "to."'),
    LessonContent(type: 'error', question: 'Find the error: "Each students must take the exam."', options: ['Each', 'students', 'must take', 'the exam'], correctIndex: 1, explanation: '"Each" + singular: Each student.'),
    LessonContent(type: 'error', question: 'Find the error: "He is taller as his brother."', options: ['He', 'taller', 'as', 'his brother'], correctIndex: 2, explanation: 'Should be "than" not "as." Taller than.'),

    // ── More Correct Sentence ──
    LessonContent(type: 'correct', question: 'Which sentence is correct?', options: ['I didn\'t went to school.', 'I didn\'t go to school.', 'I don\'t went to school.', 'I didn\'t goes to school.'], correctIndex: 1, explanation: 'After "didn\'t," use base form: go.'),
    LessonContent(type: 'correct', question: 'Which sentence is correct?', options: ['He has been work here.', 'He has been working here.', 'He has been worked here.', 'He have been working here.'], correctIndex: 1, explanation: 'Present perfect continuous: has been + -ing.'),
    LessonContent(type: 'correct', question: 'Which sentence is correct?', options: ['If I was you, I will go.', 'If I were you, I would go.', 'If I am you, I will go.', 'If I were you, I will go.'], correctIndex: 1, explanation: 'Second conditional: If + were, would + base.'),
    LessonContent(type: 'correct', question: 'Which sentence is correct?', options: ['She told to me a story.', 'She said me a story.', 'She told me a story.', 'She said to me a story.'], correctIndex: 2, explanation: '"Tell + person + something." No "to."'),
    LessonContent(type: 'correct', question: 'Which sentence is correct?', options: ['He must to finish.', 'He must finishes.', 'He must finish.', 'He must finishing.'], correctIndex: 2, explanation: '"Must" + base form directly.'),
    LessonContent(type: 'correct', question: 'Which sentence is correct?', options: ['I look forward to hear from you.', 'I look forward to hearing from you.', 'I look forward hearing from you.', 'I look forward to heard from you.'], correctIndex: 1, explanation: '"Look forward to + gerund."'),
    LessonContent(type: 'correct', question: 'Which sentence is correct?', options: ['He is enough old to drive.', 'He is old enough to drive.', 'He enough old is to drive.', 'He is old to enough drive.'], correctIndex: 1, explanation: 'Adjective + enough + to.'),
    LessonContent(type: 'correct', question: 'Which sentence is correct?', options: ['Despite of the rain, we went out.', 'Despite the rain, we went out.', 'Despite it rained, we went out.', 'Despite raining of, we went out.'], correctIndex: 1, explanation: '"Despite" + noun (no "of").'),

    // ── More Fill (Mixed Topics) ──
    LessonContent(type: 'fill', question: 'He _____ rather walk than drive.', options: ['will', 'would', 'should', 'can'], correctIndex: 1, explanation: '"Would rather" + base form.'),
    LessonContent(type: 'fill', question: 'I _____ swimming when I was a child.', options: ['use to go', 'used to go', 'used going', 'use going'], correctIndex: 1, explanation: '"Used to + base form" for past habits.'),
    LessonContent(type: 'fill', question: 'The harder you work, the _____ you earn.', options: ['much', 'more', 'most', 'many'], correctIndex: 1, explanation: '"The harder...the more" comparative structure.'),
    LessonContent(type: 'fill', question: 'He acted as if he _____ the boss.', options: ['is', 'was', 'were', 'be'], correctIndex: 2, explanation: '"As if" + were (subjunctive/unreal).'),
    LessonContent(type: 'fill', question: 'By next year, I _____ graduated.', options: ['will', 'will have', 'have', 'had'], correctIndex: 1, explanation: 'Future perfect: will have + past participle.'),
    LessonContent(type: 'fill', question: 'He is the person to _____ I spoke.', options: ['who', 'whom', 'which', 'whose'], correctIndex: 1, explanation: '"Whom" after prepositions: to whom.'),
    LessonContent(type: 'fill', question: 'She couldn\'t help _____ when she heard the joke.', options: ['laugh', 'to laugh', 'laughing', 'laughed'], correctIndex: 2, explanation: '"Can\'t help + gerund" = unable to stop.'),
    LessonContent(type: 'fill', question: 'No sooner had he arrived _____ it started raining.', options: ['when', 'than', 'that', 'then'], correctIndex: 1, explanation: '"No sooner...than" = immediately after.'),
    LessonContent(type: 'fill', question: 'I\'d rather you _____ smoke here.', options: ['don\'t', 'didn\'t', 'won\'t', 'hasn\'t'], correctIndex: 1, explanation: '"Would rather + someone + past tense."'),
    LessonContent(type: 'fill', question: 'Not until he called _____ I realize the problem.', options: ['do', 'did', 'had', 'was'], correctIndex: 1, explanation: 'Inversion: Not until... did I...'),
    LessonContent(type: 'fill', question: '_____ having studied all night, he failed the exam.', options: ['Although', 'Despite', 'However', 'Because'], correctIndex: 1, explanation: '"Despite + gerund" = in spite of.'),
    LessonContent(type: 'fill', question: 'She speaks English _____ if she were a native speaker.', options: ['like', 'as', 'as if', 'so'], correctIndex: 2, explanation: '"As if" + past tense for unreal comparison.'),
    LessonContent(type: 'fill', question: 'The exam was _____ difficult that nobody passed.', options: ['such', 'so', 'very', 'too'], correctIndex: 1, explanation: '"So + adjective + that."'),
    LessonContent(type: 'fill', question: 'He is _____ honest that everyone trusts him.', options: ['such', 'so', 'very', 'too'], correctIndex: 1, explanation: '"So + adjective + that."'),
    LessonContent(type: 'fill', question: 'She has _____ experience that she got the job easily.', options: ['so much', 'such', 'so many', 'so'], correctIndex: 0, explanation: '"So much" + uncountable noun.'),
    LessonContent(type: 'fill', question: 'He had his wallet _____ on the bus.', options: ['steal', 'stole', 'stolen', 'stealing'], correctIndex: 2, explanation: 'Causative (negative): had + object + past participle.'),
    LessonContent(type: 'fill', question: 'Only after reading the letter _____ he understand.', options: ['do', 'did', 'has', 'was'], correctIndex: 1, explanation: 'Inversion: Only after... did he...'),
    LessonContent(type: 'fill', question: 'I\'d sooner _____ at home than go to the party.', options: ['stay', 'to stay', 'staying', 'stayed'], correctIndex: 0, explanation: '"Sooner + base form" = prefer to.'),
    LessonContent(type: 'fill', question: '_____ he rich, he would donate to charity.', options: ['Is', 'Was', 'Were', 'Be'], correctIndex: 2, explanation: 'Inverted conditional (formal): Were he rich = If he were rich.'),
    LessonContent(type: 'fill', question: 'Scarcely had she finished _____ the bell rang.', options: ['than', 'when', 'that', 'then'], correctIndex: 1, explanation: '"Scarcely...when" = as soon as.'),
    LessonContent(type: 'fill', question: 'It\'s time we _____ home.', options: ['go', 'went', 'going', 'gone'], correctIndex: 1, explanation: '"It\'s time + past tense" for unreal present.'),
    LessonContent(type: 'fill', question: 'He demanded that the work _____ completed immediately.', options: ['is', 'be', 'was', 'been'], correctIndex: 1, explanation: 'Subjunctive after "demand": base form "be."'),
    LessonContent(type: 'fill', question: 'Little _____ he know about the surprise.', options: ['do', 'did', 'has', 'was'], correctIndex: 1, explanation: 'Inversion: Little did he know.'),
  ];
}

