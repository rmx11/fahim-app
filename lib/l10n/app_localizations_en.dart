// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Fahim';

  @override
  String get tabRooms => 'Rooms';

  @override
  String get tabPath => 'Learn';

  @override
  String get tabExams => 'Exams';

  @override
  String get tabProfile => 'Profile';

  @override
  String get voiceRooms => 'Voice Rooms';

  @override
  String get rooms => 'Rooms';

  @override
  String get messages => 'Messages';

  @override
  String get noRoomsYet =>
      'No rooms yet\nSign in and your room will be created automatically';

  @override
  String get errorLoadingRooms => 'Error loading rooms';

  @override
  String get liveRooms => 'live rooms';

  @override
  String get talkWithLearners => 'Talk with other learners';

  @override
  String get noOnlineNow => 'No one online right now';

  @override
  String connectedCount(Object count) {
    return '$count online';
  }

  @override
  String get enter => 'Join';

  @override
  String get empty => 'Empty';

  @override
  String get onMic => 'On Mic';

  @override
  String get listeners => 'Listeners';

  @override
  String get available => 'available';

  @override
  String get chat => 'Chat';

  @override
  String get writeComment => 'Write a comment...';

  @override
  String get leave => 'Leave';

  @override
  String get leaveRoom => 'Leave Room?';

  @override
  String get wantToLeave => 'Do you want to leave?';

  @override
  String get stay => 'Stay';

  @override
  String get requestMic => 'Request Mic';

  @override
  String get sitOnMic => 'Sit on Mic';

  @override
  String willSitOnSeat(Object seatNumber) {
    return 'You\'ll sit on seat $seatNumber';
  }

  @override
  String get stepDown => 'Step Down';

  @override
  String get backToListeners => 'You\'ll go back to listeners';

  @override
  String get stepDownBtn => 'Step Down';

  @override
  String get alreadyOnMic => 'You\'re already on mic';

  @override
  String get allSeatsFull => 'All seats are full';

  @override
  String get requestSent => 'Request sent — waiting for approval';

  @override
  String get alreadyRequested => 'Request already sent — wait for approval';

  @override
  String get micRequests => 'Mic Requests';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get roomSettings => 'Room Settings';

  @override
  String get roomName => 'Room Name';

  @override
  String get writeRoomName => 'Enter your room name';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get welcomeToRoom => 'Welcome to the room! 🎯';

  @override
  String joinedRoom(Object name) {
    return '$name joined';
  }

  @override
  String raisedHand(Object name) {
    return '$name raised their hand ✋';
  }

  @override
  String requestedMic(Object name) {
    return '$name requested mic 🎤';
  }

  @override
  String satOnSeat(Object name, Object seatNumber) {
    return '$name sat on seat $seatNumber 🎤';
  }

  @override
  String leftMic(Object name) {
    return '$name left the mic';
  }

  @override
  String requestRejected(Object name) {
    return 'Request from $name was rejected';
  }

  @override
  String get profile => 'Profile';

  @override
  String get addBioHint => 'Go to settings to add a bio';

  @override
  String get streak => 'Streak';

  @override
  String get lessons => 'Lessons';

  @override
  String get words => 'Words';

  @override
  String get profileVisitors => 'Profile Visitors';

  @override
  String get noVisitorsYet => 'No visitors yet';

  @override
  String get visitedRecently => 'visited recently';

  @override
  String get visitedYourProfile => 'Visited your profile';

  @override
  String get achievements => 'Achievements';

  @override
  String achievementsCount(Object count) {
    return '$count of 8 achieved';
  }

  @override
  String get achieved => '✅ Achieved!';

  @override
  String get notAchieved => '🔒 Not achieved yet';

  @override
  String get settings => 'Settings';

  @override
  String get settingsSubtitle => 'Name, photo, bio';

  @override
  String get logout => 'Log Out';

  @override
  String get login => 'Log In';

  @override
  String get editName => 'Edit Name';

  @override
  String get changePhoto => 'Change Photo';

  @override
  String get editBio => 'Edit Bio';

  @override
  String get aboutApp => 'About App';

  @override
  String get resetProgress => 'Reset Progress';

  @override
  String get writeNewName => 'Enter your new name';

  @override
  String get writeBio => 'Write a short bio...';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get account => 'Account';

  @override
  String get app => 'App';

  @override
  String get dangerZone => 'Danger Zone';

  @override
  String get resetConfirm => 'Reset Progress?';

  @override
  String get resetWarning =>
      'This will delete all your progress, points and achievements';

  @override
  String get typeDeleteConfirm => 'Type \"delete\" to confirm:';

  @override
  String get typeHere => 'Type here...';

  @override
  String get deleteAll => 'Delete All';

  @override
  String get learnEnglishEasy => 'Learn English the easy way';

  @override
  String get appDescription => '450 questions • 3 levels • voice rooms';

  @override
  String get version => 'Version 2.2.0';

  @override
  String get sendMessage => 'Send Message';

  @override
  String get visitRoom => 'Visit Room';

  @override
  String get learnerInFahim => 'Learner on Fahim';

  @override
  String messageRequest(Object name) {
    return 'Message to $name';
  }

  @override
  String writeFirstMessage(Object name) {
    return 'Write your first message — $name needs to accept your request.';
  }

  @override
  String get messageHint => 'E.g.: Hi! I want to practice English with you';

  @override
  String get send => 'Send';

  @override
  String requestSentTo(Object name) {
    return 'Message request sent to $name ✓';
  }

  @override
  String get conversationExists => 'You already have a conversation';

  @override
  String get newLearner => 'New Learner';

  @override
  String get explorer => 'Explorer';

  @override
  String get activeLearner => 'Active Learner';

  @override
  String get hardWorker => 'Hard Worker';

  @override
  String get englishChamp => 'English Champion';

  @override
  String get langExpert => 'Language Expert';

  @override
  String get firstLesson => 'First Lesson';

  @override
  String get firstLessonDesc => 'Complete your first lesson';

  @override
  String get fiveComplete => 'Five!';

  @override
  String get fiveCompleteDesc => 'Complete 5 lessons';

  @override
  String get halfWay => 'Halfway';

  @override
  String get halfWayDesc => 'Complete 15 lessons';

  @override
  String get completedAll => 'Done!';

  @override
  String get completedAllDesc => 'Complete all levels';

  @override
  String get persistent => 'Persistent';

  @override
  String get persistentDesc => '7 days in a row';

  @override
  String get addicted => 'Learning Addict';

  @override
  String get addictedDesc => '30 days in a row';

  @override
  String get pointCollector => 'Point Collector';

  @override
  String get pointCollectorDesc => 'Collect 500 XP';

  @override
  String get legend => 'Legend';

  @override
  String get legendDesc => 'Collect 2000 XP';

  @override
  String get level => 'Level';

  @override
  String levelLabel(Object level) {
    return 'Level $level';
  }

  @override
  String get beginner => 'Beginner';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get now => 'Now';

  @override
  String minutesAgo(Object count) {
    return '${count}m ago';
  }

  @override
  String hoursAgo(Object count) {
    return '${count}h ago';
  }

  @override
  String daysAgo(Object count) {
    return '${count}d ago';
  }

  @override
  String weeksAgo(Object count) {
    return '${count}w ago';
  }

  @override
  String get online => 'Online';

  @override
  String get startConversation => 'Start chatting!';

  @override
  String get recording => 'Recording';

  @override
  String get uploading => 'Uploading...';

  @override
  String get writeMessage => 'Write a message...';

  @override
  String get voiceMsg => 'Voice';

  @override
  String get recordingError => 'Recording error';

  @override
  String get error => 'Error';

  @override
  String get dailyChallenge => 'Daily Challenge';

  @override
  String get dailyChallengeDesc =>
      '10 questions • 8 minutes\nTest your knowledge and get the highest score!';

  @override
  String get startChallenge => 'Start Challenge 🔥';

  @override
  String questionOf(Object current, Object total) {
    return 'Question $current of $total';
  }

  @override
  String get nextQuestion => 'Next Question';

  @override
  String get finishExam => 'Finish Exam';

  @override
  String get exitExam => 'Exit Exam?';

  @override
  String get loseProgress => 'Your current progress will be lost.';

  @override
  String get continueBtn => 'Continue';

  @override
  String get exams => 'Exams';

  @override
  String get quickTest => 'Quick Test';

  @override
  String get fiveQuestions => '5 questions';

  @override
  String get threeMinutes => '3 minutes';

  @override
  String get random => 'Random';

  @override
  String get grammarTest => 'Grammar Test';

  @override
  String get thirtyQuestions => '30 questions';

  @override
  String get twentyMinutes => '20 minutes';

  @override
  String get allLevels => 'All levels and types';

  @override
  String get ieltsTests => 'IELTS Tests';

  @override
  String get ieltsCenter => 'IELTS Center';

  @override
  String get ieltsReading => 'Reading Test';

  @override
  String get ieltsListening => 'Listening Test';

  @override
  String get startTest => 'Start Test';

  @override
  String get startTestEmoji => 'Start Test 📝';

  @override
  String get showResult => 'Show Result';

  @override
  String get tenQuestionsNew => '10 new questions • 8 minutes';

  @override
  String get startChallengeArrow => 'Start Challenge →';

  @override
  String get ieltsReadingSub => 'IELTS Academic Reading';

  @override
  String get ieltsListeningSub => 'IELTS Listening';

  @override
  String get ieltsInfo =>
      'Practice tests simulating real IELTS\nDifficulty: Medium → Hard';

  @override
  String get readingDetails => 'Reading 45 questions • Listening coming soon';

  @override
  String get comingSoon => 'Coming Soon';

  @override
  String get comingSoonAudio => 'Coming Soon — needs audio files';

  @override
  String get topics => 'Topics:';

  @override
  String get questionTypes => 'Question Types:';

  @override
  String get examTips => 'Exam Tips';

  @override
  String get tip1 => 'Read the questions first, then search the text';

  @override
  String get tip2 => 'Don\'t spend too long on one question';

  @override
  String get tip3 => 'In True/False/NG — look for keywords';

  @override
  String get tip4 => 'Review your answers if time remains';

  @override
  String get tip5 => 'Practice time management between passages';

  @override
  String get fillBlank => 'Fill in the blank';

  @override
  String get findError => 'Find the error';

  @override
  String get correctSentence => 'Correct sentence';

  @override
  String get grammar => 'Grammar';

  @override
  String get levels => 'Levels';

  @override
  String get learnEnglish => 'Learn English';

  @override
  String get word => 'Word';

  @override
  String get lesson => 'Lesson';

  @override
  String get levelOne => 'Level One';

  @override
  String get beginnerLevel => 'Beginner';

  @override
  String get levelTwo => 'Level Two';

  @override
  String get aboveBeginner => 'Elementary';

  @override
  String get levelThree => 'Level Three';

  @override
  String get intermediate => 'Intermediate';

  @override
  String get startLearning => 'Start Learning →';

  @override
  String get continueLearning => 'Continue Learning →';

  @override
  String get completed => 'Completed ✓';

  @override
  String get todayTip => 'Tip of the Day';

  @override
  String get tipText => 'Learn 5 new words every day = 1,825 words a year!';

  @override
  String get audioNotFound => 'Audio file not found';

  @override
  String get writeYourAnswer => 'Write your answer...';

  @override
  String get submitExam => 'Submit Exam';

  @override
  String get submitExamQ => 'Submit Exam?';

  @override
  String get submit => 'Submit';

  @override
  String get review => 'Review';

  @override
  String answeredOf(Object answered, Object total) {
    return 'You answered $answered of $total questions.';
  }

  @override
  String get loseAllAnswers => 'All your answers will be lost.';

  @override
  String get section => 'Section';

  @override
  String get audioSections => '4 audio sections';

  @override
  String get sixtyQuestions => '60 questions';

  @override
  String get thirtyMinutes => '30 minutes';

  @override
  String get progressiveDifficulty => 'Progressive difficulty';

  @override
  String get connectHeadphones => 'Make sure headphones are connected';

  @override
  String get startTestHeadphones => 'Start Test 🎧';

  @override
  String get dailyConversation => 'Daily Conversation';

  @override
  String get campusTour => 'Campus Tour';

  @override
  String get academicDiscussion => 'Academic Discussion';

  @override
  String get lecture => 'Lecture';

  @override
  String get passageText => 'Passage';

  @override
  String get questions => 'Questions';

  @override
  String get passage => 'Passage';

  @override
  String get readingPassages => '3 reading passages';

  @override
  String get fortyFiveQuestions => '45 questions';

  @override
  String get sixtyMinutes => '60 minutes';

  @override
  String get difficultyMedHard => 'Difficulty: Medium → Hard';

  @override
  String get canSwitchTextQ => 'You can switch between text and questions';

  @override
  String get startTestBook => 'Start Test 📖';

  @override
  String get hard => 'Hard';

  @override
  String get medium => 'Medium';

  @override
  String get writeAnswerHere => 'Write your answer here...';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get completedCheck => 'Completed ✅';

  @override
  String get retakeLesson => 'Retake Lesson 🔄';

  @override
  String get startLessonEmoji => 'Start Lesson 🚀';

  @override
  String get noContent => 'No content available';

  @override
  String get tapToTranslate => 'Tap to see translation 🔍';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get startExamEmoji => 'Start Quiz 🎯';

  @override
  String get excellentNext => 'Excellent! Next ➜';

  @override
  String get nextArrow => 'Next ➜';

  @override
  String get finishLesson => 'Finish Lesson';

  @override
  String get trueAnswer => '✅ True';

  @override
  String get falseAnswer => '❌ False';

  @override
  String get correctAnswerMsg => 'Correct! 🎉';

  @override
  String get theCorrectAnswer => 'Correct answer:';

  @override
  String get writeAnswer => 'Write your answer...';

  @override
  String get checkAnswer => 'Check ✓';

  @override
  String get correctEmoji => '🎉 Correct!';

  @override
  String get wrongEmoji => '❌ Wrong!';

  @override
  String get listenAndChoose => 'Listen and choose 🎧';

  @override
  String get showQuestion => 'Show question';

  @override
  String get typeFill => '✏️ Fill in the blank';

  @override
  String get typeCorrect => '✅ Choose correct';

  @override
  String get typeSituation => '🎭 What do you say?';

  @override
  String get typeMeaning => '📖 Word meaning';

  @override
  String get typeError => '🔍 Fix the error';

  @override
  String get typeTrueFalse => '⚡ True or False';

  @override
  String get typeWrite => '⌨️ Type answer';

  @override
  String get typeQuestion => '❓ Question';

  @override
  String get excellent => 'Excellent!';

  @override
  String get wellDone => 'Well done!';

  @override
  String get tryAgain => 'Try again';

  @override
  String get percentage => 'Score';

  @override
  String get correctLabel => 'Correct';

  @override
  String get goBack => 'Go Back 🏠';

  @override
  String get wantToExit => 'Do you want to exit?';

  @override
  String get progressLost => 'Your progress will be lost';

  @override
  String get continueLesson => 'Continue';

  @override
  String get back => 'Back';

  @override
  String lessonsCompleteOf(Object done, Object total) {
    return '$done of $total lessons completed';
  }

  @override
  String get startFirstLesson => 'Start your first lesson!';

  @override
  String remainingLessons(Object count) {
    return 'Keep learning! $count lessons left';
  }

  @override
  String get completedAllLessons => 'You completed all lessons! 🎉';

  @override
  String questionCount(Object count) {
    return '$count questions';
  }

  @override
  String get test => 'Test';

  @override
  String get completeAllFirst => 'Complete all lessons first';

  @override
  String completedLevelTitle(Object title) {
    return 'You completed $title!';
  }

  @override
  String get nextLabel => 'Next';

  @override
  String get section2 => 'Section 2';

  @override
  String get section3 => 'Section 3';

  @override
  String get basic => 'Basic';

  @override
  String get jumpHere => 'Jump here?';

  @override
  String get completeCurrentToUnlock => 'Complete current section to unlock 🔒';

  @override
  String get completedAllLevelsMsg => 'You completed all levels!';

  @override
  String get completeToBeChamp => 'Complete this level to become a champion!';

  @override
  String get learnDailySentences => 'Learn sentences for daily life';

  @override
  String get advancedConversations => 'Advanced conversations and more grammar';

  @override
  String testOf(Object level) {
    return '$level Test';
  }

  @override
  String get readyForChallenge =>
      'Ready for the challenge? I believe in you! 🔥';

  @override
  String questionsLabel(Object count) {
    return '$count questions';
  }

  @override
  String needCorrect(Object count) {
    return 'You need $count correct answers';
  }

  @override
  String get xpOnSuccess => '+100 XP on success';

  @override
  String get openChest => 'Open the chest! 🗝️';

  @override
  String get later => 'Later';

  @override
  String get nextQuestionArrow => 'Next Question ➜';

  @override
  String get congratulations => 'Congratulations! 🎉';

  @override
  String passedTestOf(Object name) {
    return 'You passed the $name test!';
  }

  @override
  String get correctAnswersLabel => 'correct answers';

  @override
  String get didNotPass => 'You didn\'t pass this time';

  @override
  String get dontBeSad => 'Don\'t worry! Try again! 💪';

  @override
  String needToPass(Object count) {
    return 'You need $count to pass';
  }

  @override
  String get continueRocket => 'Continue 🚀';

  @override
  String get backToReview => 'Back to Review';

  @override
  String get retakeTest => 'Retake Test 🔄';

  @override
  String get signInApple => 'Sign in with Apple';

  @override
  String get signInGoogle => 'Sign in with Google';

  @override
  String get signInPhone => 'Sign in with Phone';

  @override
  String get skipLogin => 'Skip Login →';

  @override
  String get loginFailed => 'Login failed';

  @override
  String get enterOtp => 'Enter verification code';

  @override
  String get enterPhone => 'Enter your phone number';

  @override
  String get sentCode => 'We sent a code to your number';

  @override
  String get willSendCode => 'We will send you a verification code';

  @override
  String get verify => 'Verify';

  @override
  String get sendCode => 'Send Code';

  @override
  String get wrongOtp => 'Wrong verification code';

  @override
  String get connectWithLearners => 'Connect with learners';

  @override
  String get request => 'Request';

  @override
  String get messageRequests => 'Message Requests';

  @override
  String get waitingForReply => 'Waiting for reply';

  @override
  String get conversations => 'Conversations';

  @override
  String get noMessagesYet =>
      'No messages yet\nJoin a room and meet other learners!';

  @override
  String get loginToSeeMessages => 'Log in to see your messages';

  @override
  String get errorLoadingMessages => 'Error loading messages';

  @override
  String get requestAccepted => 'Request accepted ✓';

  @override
  String get requestRejectedMsg => 'Request rejected';

  @override
  String get waitingForReplyDots => 'Waiting for reply...';

  @override
  String get skip => 'Skip';

  @override
  String get letsStart => 'Let\'s Start! 🚀';

  @override
  String get onboard1Title => 'Learn English';

  @override
  String get onboard1Sub =>
      'From words to conversations, step by step with Falcon!';

  @override
  String get onboard1Falcon =>
      'Hello! I\'m Falcon, your guide to learning English!';

  @override
  String get onboard2Title => 'Fun Learning Path';

  @override
  String get onboard2Sub =>
      'Follow the path, complete lessons, and pass tests to unlock new levels!';

  @override
  String get onboard2Falcon => 'Every lesson is a new adventure! Let\'s go!';

  @override
  String get onboard3Title => 'Tests & Challenges';

  @override
  String get onboard3Sub =>
      'Test your skills at the end of each level and earn the golden trophy!';

  @override
  String get onboard3Falcon => 'Collect points and test yourself! 💪';

  @override
  String get placementTest => 'Placement Test';

  @override
  String get easy => 'Easy';

  @override
  String get yourLevelIs => 'Your level is:';

  @override
  String startFrom(Object level) {
    return 'Start from $level 🚀';
  }

  @override
  String get quickTestDesc =>
      '5 random questions • 3 minutes\nPerfect for a quick review!';

  @override
  String get startQuick => 'Start ⚡';

  @override
  String get nextArrowLeft => 'Next ←';

  @override
  String get whatDoesItMean => 'What does this word mean?';

  @override
  String get whatInEnglish => 'What\'s the word in English?';

  @override
  String completedLessonSuccess(Object name) {
    return 'You completed \"$name\" successfully!';
  }

  @override
  String get needToReview => 'You need to review the words';

  @override
  String get backToMain => 'Back to Home 🏠';

  @override
  String roomOf(Object name) {
    return '$name\'s Room';
  }

  @override
  String get learner => 'Learner';

  @override
  String get a1Beginner => 'A1 — Beginner';

  @override
  String get user => 'User';
}
