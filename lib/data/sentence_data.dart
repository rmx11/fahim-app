class Sentence {
  final String english;
  final String arabic;
  final String audioFile;
  final String level;

  const Sentence({
    required this.english,
    required this.arabic,
    required this.audioFile,
    required this.level,
  });
}

class SentenceData {
  static const List<Sentence> allSentences = [
    // ===== A1 (35 sentences) =====
    Sentence(english: 'How are you?', arabic: '\u0643\u064A\u0641 \u062D\u0627\u0644\u0643\u061F', audioFile: 'how_are_you', level: 'A1'),
    Sentence(english: 'What is your name?', arabic: '\u0648\u0634 \u0627\u0633\u0645\u0643\u061F', audioFile: 'what_is_your_name', level: 'A1'),
    Sentence(english: 'My name is Khaled', arabic: '\u0627\u0633\u0645\u064A \u062E\u0627\u0644\u062F', audioFile: 'my_name_is', level: 'A1'),
    Sentence(english: 'Nice to meet you', arabic: '\u062A\u0634\u0631\u0641\u0646\u0627', audioFile: 'nice_to_meet_you', level: 'A1'),
    Sentence(english: 'I am fine, thank you', arabic: '\u0623\u0646\u0627 \u0628\u062E\u064A\u0631 \u0634\u0643\u0631\u0627\u064B', audioFile: 'i_am_fine', level: 'A1'),
    Sentence(english: 'Where are you from?', arabic: '\u0645\u0646 \u0648\u064A\u0646 \u0623\u0646\u062A\u061F', audioFile: 'where_are_you_from', level: 'A1'),
    Sentence(english: 'I am from Saudi Arabia', arabic: '\u0623\u0646\u0627 \u0645\u0646 \u0627\u0644\u0633\u0639\u0648\u062F\u064A\u0629', audioFile: 'i_am_from_saudi', level: 'A1'),
    Sentence(english: 'Good morning', arabic: '\u0635\u0628\u0627\u062D \u0627\u0644\u062E\u064A\u0631', audioFile: 'good_morning', level: 'A1'),
    Sentence(english: 'Good night', arabic: '\u062A\u0635\u0628\u062D \u0639\u0644\u0649 \u062E\u064A\u0631', audioFile: 'good_night', level: 'A1'),
    Sentence(english: 'See you tomorrow', arabic: '\u0623\u0634\u0648\u0641\u0643 \u0628\u0643\u0631\u0629', audioFile: 'see_you_tomorrow', level: 'A1'),
    Sentence(english: 'Have a nice day', arabic: '\u064A\u0648\u0645\u0643 \u0633\u0639\u064A\u062F', audioFile: 'have_a_nice_day', level: 'A1'),
    Sentence(english: 'How old are you?', arabic: '\u0643\u0645 \u0639\u0645\u0631\u0643\u061F', audioFile: 'how_old_are_you', level: 'A1'),
    Sentence(english: 'I am twenty years old', arabic: '\u0639\u0645\u0631\u064A \u0639\u0634\u0631\u064A\u0646 \u0633\u0646\u0629', audioFile: 'i_am_twenty_years_old', level: 'A1'),
    Sentence(english: 'What color is this?', arabic: '\u0648\u0634 \u0647\u0627\u0644\u0644\u0648\u0646\u061F', audioFile: 'what_color_is_this', level: 'A1'),
    Sentence(english: 'My favorite color is blue', arabic: '\u0644\u0648\u0646\u064A \u0627\u0644\u0645\u0641\u0636\u0644 \u0623\u0632\u0631\u0642', audioFile: 'my_favorite_color_is_blue', level: 'A1'),
    Sentence(english: 'I have two brothers', arabic: '\u0639\u0646\u062F\u064A \u0623\u062E\u064A\u0646', audioFile: 'i_have_two_brothers', level: 'A1'),
    Sentence(english: 'This is my family', arabic: '\u0647\u0630\u064A \u0639\u0627\u0626\u0644\u062A\u064A', audioFile: 'this_is_my_family', level: 'A1'),
    Sentence(english: 'I love my mother', arabic: '\u0623\u062D\u0628 \u0623\u0645\u064A', audioFile: 'i_love_my_mother', level: 'A1'),
    Sentence(english: 'My father is a teacher', arabic: '\u0623\u0628\u0648\u064A \u0645\u0639\u0644\u0645', audioFile: 'my_father_is_a_teacher', level: 'A1'),
    Sentence(english: 'I am hungry', arabic: '\u0623\u0646\u0627 \u062C\u0648\u0639\u0627\u0646', audioFile: 'i_am_hungry', level: 'A1'),
    Sentence(english: 'I want water please', arabic: '\u0623\u0628\u063A\u0649 \u0645\u0627\u0621 \u0644\u0648 \u0633\u0645\u062D\u062A', audioFile: 'i_want_water_please', level: 'A1'),
    Sentence(english: 'Can I have coffee?', arabic: '\u0645\u0645\u0643\u0646 \u0642\u0647\u0648\u0629\u061F', audioFile: 'can_i_have_coffee', level: 'A1'),
    Sentence(english: 'The food is delicious', arabic: '\u0627\u0644\u0623\u0643\u0644 \u0644\u0630\u064A\u0630', audioFile: 'the_food_is_delicious', level: 'A1'),
    Sentence(english: 'I like chicken and rice', arabic: '\u0623\u062D\u0628 \u062F\u062C\u0627\u062C \u0648\u0631\u0632', audioFile: 'i_like_chicken_and_rice', level: 'A1'),
    Sentence(english: 'Where is the restaurant?', arabic: '\u0648\u064A\u0646 \u0627\u0644\u0645\u0637\u0639\u0645\u061F', audioFile: 'where_is_the_restaurant', level: 'A1'),
    Sentence(english: 'The bill please', arabic: '\u0627\u0644\u062D\u0633\u0627\u0628 \u0644\u0648 \u0633\u0645\u062D\u062A', audioFile: 'the_bill_please', level: 'A1'),
    Sentence(english: 'How much is this?', arabic: '\u0628\u0643\u0645 \u0647\u0630\u0627\u061F', audioFile: 'how_much_is_this', level: 'A1'),
    Sentence(english: 'I want tea with milk', arabic: '\u0623\u0628\u063A\u0649 \u0634\u0627\u064A \u0628\u062D\u0644\u064A\u0628', audioFile: 'i_want_tea_with_milk', level: 'A1'),
    Sentence(english: 'This is my house', arabic: '\u0647\u0630\u0627 \u0628\u064A\u062A\u064A', audioFile: 'this_is_my_house', level: 'A1'),
    Sentence(english: 'Where is the bathroom?', arabic: '\u0648\u064A\u0646 \u0627\u0644\u062D\u0645\u0627\u0645\u061F', audioFile: 'where_is_the_bathroom', level: 'A1'),
    Sentence(english: 'I need a new shirt', arabic: '\u0623\u062D\u062A\u0627\u062C \u0642\u0645\u064A\u0635 \u062C\u062F\u064A\u062F', audioFile: 'i_need_a_new_shirt', level: 'A1'),
    Sentence(english: 'This is too expensive', arabic: '\u0647\u0630\u0627 \u063A\u0627\u0644\u064A \u0648\u0627\u064A\u062F', audioFile: 'this_is_too_expensive', level: 'A1'),
    Sentence(english: 'Do you have a smaller size?', arabic: '\u0639\u0646\u062F\u0643\u0645 \u0645\u0642\u0627\u0633 \u0623\u0635\u063A\u0631\u061F', audioFile: 'do_you_have_a_smaller_size', level: 'A1'),
    Sentence(english: 'I want to buy this', arabic: '\u0623\u0628\u063A\u0649 \u0623\u0634\u062A\u0631\u064A \u0647\u0630\u0627', audioFile: 'i_want_to_buy_this', level: 'A1'),
    Sentence(english: 'Can you help me?', arabic: '\u062A\u0642\u062F\u0631 \u062A\u0633\u0627\u0639\u062F\u0646\u064A\u061F', audioFile: 'can_you_help_me', level: 'A1'),

    // ===== A2 (35 sentences) =====
    Sentence(english: 'What time is it?', arabic: '\u0643\u0645 \u0627\u0644\u0633\u0627\u0639\u0629\u061F', audioFile: 'what_time_is_it', level: 'A2'),
    Sentence(english: 'I wake up at seven', arabic: '\u0623\u0635\u062D\u0649 \u0627\u0644\u0633\u0627\u0639\u0629 \u0633\u0628\u0639\u0629', audioFile: 'i_wake_up_at_seven', level: 'A2'),
    Sentence(english: 'I go to work every day', arabic: '\u0623\u0631\u0648\u062D \u0627\u0644\u0634\u063A\u0644 \u0643\u0644 \u064A\u0648\u0645', audioFile: 'i_go_to_work_every_day', level: 'A2'),
    Sentence(english: 'What do you do?', arabic: '\u0648\u0634 \u0634\u063A\u0644\u0643\u061F', audioFile: 'what_do_you_do', level: 'A2'),
    Sentence(english: 'I am a student', arabic: '\u0623\u0646\u0627 \u0637\u0627\u0644\u0628', audioFile: 'i_am_a_student', level: 'A2'),
    Sentence(english: 'I study English', arabic: '\u0623\u062F\u0631\u0633 \u0625\u0646\u062C\u0644\u064A\u0632\u064A', audioFile: 'i_study_english', level: 'A2'),
    Sentence(english: 'Where is the school?', arabic: '\u0648\u064A\u0646 \u0627\u0644\u0645\u062F\u0631\u0633\u0629\u061F', audioFile: 'where_is_the_school', level: 'A2'),
    Sentence(english: 'I have a meeting today', arabic: '\u0639\u0646\u062F\u064A \u0627\u062C\u062A\u0645\u0627\u0639 \u0627\u0644\u064A\u0648\u0645', audioFile: 'i_have_a_meeting_today', level: 'A2'),
    Sentence(english: 'Send me an email', arabic: '\u0623\u0631\u0633\u0644 \u0644\u064A \u0625\u064A\u0645\u064A\u0644', audioFile: 'send_me_an_email', level: 'A2'),
    Sentence(english: 'I need a doctor', arabic: '\u0623\u062D\u062A\u0627\u062C \u062F\u0643\u062A\u0648\u0631', audioFile: 'i_need_a_doctor', level: 'A2'),
    Sentence(english: 'My head hurts', arabic: '\u0631\u0623\u0633\u064A \u064A\u0639\u0648\u0631\u0646\u064A', audioFile: 'my_head_hurts', level: 'A2'),
    Sentence(english: 'I feel tired', arabic: '\u0623\u062D\u0633 \u0625\u0646\u064A \u062A\u0639\u0628\u0627\u0646', audioFile: 'i_feel_tired', level: 'A2'),
    Sentence(english: 'Take this medicine', arabic: '\u062E\u0630 \u0647\u0627\u0644\u062F\u0648\u0627', audioFile: 'take_this_medicine', level: 'A2'),
    Sentence(english: 'Where is the hospital?', arabic: '\u0648\u064A\u0646 \u0627\u0644\u0645\u0633\u062A\u0634\u0641\u0649\u061F', audioFile: 'where_is_the_hospital', level: 'A2'),
    Sentence(english: 'I want to travel', arabic: '\u0623\u0628\u063A\u0649 \u0623\u0633\u0627\u0641\u0631', audioFile: 'i_want_to_travel', level: 'A2'),
    Sentence(english: 'Where is the airport?', arabic: '\u0648\u064A\u0646 \u0627\u0644\u0645\u0637\u0627\u0631\u061F', audioFile: 'where_is_the_airport', level: 'A2'),
    Sentence(english: 'I need a taxi', arabic: '\u0623\u062D\u062A\u0627\u062C \u062A\u0627\u0643\u0633\u064A', audioFile: 'i_need_a_taxi', level: 'A2'),
    Sentence(english: 'How far is it?', arabic: '\u0643\u0645 \u064A\u0628\u0639\u062F\u061F', audioFile: 'how_far_is_it', level: 'A2'),
    Sentence(english: 'Can I see your passport?', arabic: '\u0645\u0645\u0643\u0646 \u0623\u0634\u0648\u0641 \u062C\u0648\u0627\u0632\u0643\u061F', audioFile: 'can_i_see_your_passport', level: 'A2'),
    Sentence(english: 'I have a reservation', arabic: '\u0639\u0646\u062F\u064A \u062D\u062C\u0632', audioFile: 'i_have_a_reservation', level: 'A2'),
    Sentence(english: 'The weather is hot today', arabic: '\u0627\u0644\u062C\u0648 \u062D\u0627\u0631 \u0627\u0644\u064A\u0648\u0645', audioFile: 'the_weather_is_hot_today', level: 'A2'),
    Sentence(english: 'It is raining', arabic: '\u0627\u0644\u062F\u0646\u064A\u0627 \u062A\u0645\u0637\u0631', audioFile: 'it_is_raining', level: 'A2'),
    Sentence(english: 'I love the summer', arabic: '\u0623\u062D\u0628 \u0627\u0644\u0635\u064A\u0641', audioFile: 'i_love_the_summer', level: 'A2'),
    Sentence(english: 'The sea is beautiful', arabic: '\u0627\u0644\u0628\u062D\u0631 \u062D\u0644\u0648', audioFile: 'the_sea_is_beautiful', level: 'A2'),
    Sentence(english: 'I am happy today', arabic: '\u0623\u0646\u0627 \u0633\u0639\u064A\u062F \u0627\u0644\u064A\u0648\u0645', audioFile: 'i_am_happy_today', level: 'A2'),
    Sentence(english: 'Do not be sad', arabic: '\u0644\u0627 \u062A\u062D\u0632\u0646', audioFile: 'do_not_be_sad', level: 'A2'),
    Sentence(english: 'This is very important', arabic: '\u0647\u0630\u0627 \u0645\u0647\u0645 \u062C\u062F\u0627\u064B', audioFile: 'this_is_very_important', level: 'A2'),
    Sentence(english: 'The exam is easy', arabic: '\u0627\u0644\u0627\u062E\u062A\u0628\u0627\u0631 \u0633\u0647\u0644', audioFile: 'the_exam_is_easy', level: 'A2'),
    Sentence(english: 'I am looking for a job', arabic: '\u0623\u062F\u0648\u0631 \u0648\u0638\u064A\u0641\u0629', audioFile: 'i_am_looking_for_a_job', level: 'A2'),
    Sentence(english: 'The manager is busy', arabic: '\u0627\u0644\u0645\u062F\u064A\u0631 \u0645\u0634\u063A\u0648\u0644', audioFile: 'the_manager_is_busy', level: 'A2'),
    Sentence(english: 'Turn right', arabic: '\u0644\u0641 \u064A\u0645\u064A\u0646', audioFile: 'turn_right', level: 'A2'),
    Sentence(english: 'Go straight', arabic: '\u0631\u0648\u062D \u0639\u0644\u0649 \u0637\u0648\u0644', audioFile: 'go_straight', level: 'A2'),
    Sentence(english: 'It is next to the bank', arabic: '\u062C\u0646\u0628 \u0627\u0644\u0628\u0646\u0643', audioFile: 'it_is_next_to_the_bank', level: 'A2'),
    Sentence(english: 'Where is the pharmacy?', arabic: '\u0648\u064A\u0646 \u0627\u0644\u0635\u064A\u062F\u0644\u064A\u0629\u061F', audioFile: 'where_is_the_pharmacy', level: 'A2'),
    Sentence(english: 'I am lost', arabic: '\u0623\u0646\u0627 \u0636\u0627\u064A\u0639', audioFile: 'i_am_lost', level: 'A2'),

    // ===== B1 (30 sentences) =====
    Sentence(english: 'Can you speak English?', arabic: '\u062A\u062A\u0643\u0644\u0645 \u0625\u0646\u062C\u0644\u064A\u0632\u064A\u061F', audioFile: 'can_you_speak_english', level: 'B1'),
    Sentence(english: 'I am learning English', arabic: '\u0623\u062A\u0639\u0644\u0645 \u0625\u0646\u062C\u0644\u064A\u0632\u064A', audioFile: 'i_am_learning_english', level: 'B1'),
    Sentence(english: 'Please speak slowly', arabic: '\u0644\u0648 \u0633\u0645\u062D\u062A \u062A\u0643\u0644\u0645 \u0628\u0627\u0644\u0631\u0627\u062D\u0629', audioFile: 'please_speak_slowly', level: 'B1'),
    Sentence(english: 'What does this mean?', arabic: '\u0648\u0634 \u0645\u0639\u0646\u0649 \u0647\u0630\u0627\u061F', audioFile: 'what_does_this_mean', level: 'B1'),
    Sentence(english: 'I do not understand', arabic: '\u0645\u0627 \u0641\u0647\u0645\u062A', audioFile: 'i_do_not_understand', level: 'B1'),
    Sentence(english: 'Can you repeat that?', arabic: '\u062A\u0642\u062F\u0631 \u062A\u0639\u064A\u062F\u0647\u0627\u061F', audioFile: 'can_you_repeat_that', level: 'B1'),
    Sentence(english: 'I play football every week', arabic: '\u0623\u0644\u0639\u0628 \u0643\u0631\u0629 \u0643\u0644 \u0623\u0633\u0628\u0648\u0639', audioFile: 'i_play_football_every_week', level: 'B1'),
    Sentence(english: 'What is your hobby?', arabic: '\u0648\u0634 \u0647\u0648\u0627\u064A\u062A\u0643\u061F', audioFile: 'what_is_your_hobby', level: 'B1'),
    Sentence(english: 'I like reading books', arabic: '\u0623\u062D\u0628 \u0623\u0642\u0631\u0623 \u0643\u062A\u0628', audioFile: 'i_like_reading_books', level: 'B1'),
    Sentence(english: "Let's go to the gym", arabic: '\u064A\u0644\u0627 \u0646\u0631\u0648\u062D \u0627\u0644\u0646\u0627\u062F\u064A', audioFile: 'lets_go_to_the_gym', level: 'B1'),
    Sentence(english: 'I want to pay by card', arabic: '\u0623\u0628\u063A\u0649 \u0623\u062F\u0641\u0639 \u0628\u0627\u0644\u0628\u0637\u0627\u0642\u0629', audioFile: 'i_want_to_pay_by_card', level: 'B1'),
    Sentence(english: 'Where is the nearest ATM?', arabic: '\u0648\u064A\u0646 \u0623\u0642\u0631\u0628 \u0635\u0631\u0627\u0641\u061F', audioFile: 'where_is_the_nearest_atm', level: 'B1'),
    Sentence(english: 'I need to transfer money', arabic: '\u0623\u062D\u062A\u0627\u062C \u0623\u062D\u0648\u0644 \u0641\u0644\u0648\u0633', audioFile: 'i_need_to_transfer_money', level: 'B1'),
    Sentence(english: 'Is there a discount?', arabic: '\u0641\u064A\u0647 \u062E\u0635\u0645\u061F', audioFile: 'is_there_a_discount', level: 'B1'),
    Sentence(english: 'Call the police', arabic: '\u0627\u062A\u0635\u0644 \u0639\u0644\u0649 \u0627\u0644\u0634\u0631\u0637\u0629', audioFile: 'call_the_police', level: 'B1'),
    Sentence(english: 'There is an emergency', arabic: '\u0641\u064A\u0647 \u062D\u0627\u0644\u0629 \u0637\u0648\u0627\u0631\u0626', audioFile: 'there_is_an_emergency', level: 'B1'),
    Sentence(english: 'I need an ambulance', arabic: '\u0623\u062D\u062A\u0627\u062C \u0625\u0633\u0639\u0627\u0641', audioFile: 'i_need_an_ambulance', level: 'B1'),
    Sentence(english: 'Be careful', arabic: '\u0627\u0646\u062A\u0628\u0647', audioFile: 'be_careful', level: 'B1'),
    Sentence(english: 'What happened?', arabic: '\u0648\u0634 \u0635\u0627\u0631\u061F', audioFile: 'what_happened', level: 'B1'),
    Sentence(english: 'I have a problem', arabic: '\u0639\u0646\u062F\u064A \u0645\u0634\u0643\u0644\u0629', audioFile: 'i_have_a_problem', level: 'B1'),
    Sentence(english: 'What is the password?', arabic: '\u0648\u0634 \u0627\u0644\u0631\u0642\u0645 \u0627\u0644\u0633\u0631\u064A\u061F', audioFile: 'what_is_the_password', level: 'B1'),
    Sentence(english: 'Send me a message', arabic: '\u0623\u0631\u0633\u0644 \u0644\u064A \u0631\u0633\u0627\u0644\u0629', audioFile: 'send_me_a_message', level: 'B1'),
    Sentence(english: 'I saw it on the internet', arabic: '\u0634\u0641\u062A\u0647 \u0628\u0627\u0644\u0625\u0646\u062A\u0631\u0646\u062A', audioFile: 'i_saw_it_on_the_internet', level: 'B1'),
    Sentence(english: 'Take a photo', arabic: '\u0635\u0648\u0631 \u0635\u0648\u0631\u0629', audioFile: 'take_a_photo', level: 'B1'),
    Sentence(english: 'The battery is dead', arabic: '\u0627\u0644\u0628\u0637\u0627\u0631\u064A\u0629 \u062E\u0644\u0635\u062A', audioFile: 'the_battery_is_dead', level: 'B1'),
    Sentence(english: 'I always wake up early', arabic: '\u062F\u0627\u064A\u0645\u0627\u064B \u0623\u0635\u062D\u0649 \u0628\u062F\u0631\u064A', audioFile: 'i_always_wake_up_early', level: 'B1'),
    Sentence(english: 'I never eat fast food', arabic: '\u0623\u0628\u062F\u0627\u064B \u0645\u0627 \u0622\u0643\u0644 \u0641\u0627\u0633\u062A \u0641\u0648\u062F', audioFile: 'i_never_eat_fast_food', level: 'B1'),
    Sentence(english: 'We are together', arabic: '\u0625\u062D\u0646\u0627 \u0645\u0639 \u0628\u0639\u0636', audioFile: 'we_are_together', level: 'B1'),
    Sentence(english: 'Everything is ready', arabic: '\u0643\u0644 \u0634\u064A \u062C\u0627\u0647\u0632', audioFile: 'everything_is_ready', level: 'B1'),
    Sentence(english: 'Life is beautiful', arabic: '\u0627\u0644\u062D\u064A\u0627\u0629 \u062D\u0644\u0648\u0629', audioFile: 'life_is_beautiful', level: 'B1'),
  ];

  static List<Sentence> getByLevel(String level) {
    return allSentences.where((s) => s.level == level).toList();
  }

  static List<Sentence> getAll() {
    return allSentences;
  }
}
