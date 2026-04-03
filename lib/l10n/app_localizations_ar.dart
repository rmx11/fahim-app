// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'فهيم';

  @override
  String get tabRooms => 'الغرف';

  @override
  String get tabPath => 'المسار';

  @override
  String get tabExams => 'اختبارات';

  @override
  String get tabProfile => 'حسابي';

  @override
  String get voiceRooms => 'الغرف الصوتية';

  @override
  String get rooms => 'غرف';

  @override
  String get messages => 'رسائل';

  @override
  String get noRoomsYet => 'لا توجد غرف بعد\nسجل دخولك وغرفتك تتنشأ تلقائياً';

  @override
  String get errorLoadingRooms => 'خطأ في تحميل الغرف';

  @override
  String get liveRooms => 'غرفة مباشرة';

  @override
  String get talkWithLearners => 'تحدث مع متعلمين آخرين';

  @override
  String get noOnlineNow => 'لا يوجد متصلين حالياً';

  @override
  String connectedCount(Object count) {
    return '$count متصل';
  }

  @override
  String get enter => 'دخول';

  @override
  String get empty => 'فاضية';

  @override
  String get onMic => 'على المايك';

  @override
  String get listeners => 'المستمعين';

  @override
  String get available => 'متاح';

  @override
  String get chat => 'المحادثة';

  @override
  String get writeComment => 'اكتب تعليق...';

  @override
  String get leave => 'خروج';

  @override
  String get leaveRoom => 'مغادرة الغرفة؟';

  @override
  String get wantToLeave => 'هل تريد الخروج؟';

  @override
  String get stay => 'البقاء';

  @override
  String get requestMic => 'طلب مايك';

  @override
  String get sitOnMic => 'اجلس على المايك';

  @override
  String willSitOnSeat(Object seatNumber) {
    return 'بتجلس على المقعد $seatNumber';
  }

  @override
  String get stepDown => 'نزول من المايك';

  @override
  String get backToListeners => 'بترجع للمستمعين';

  @override
  String get stepDownBtn => 'نزول';

  @override
  String get alreadyOnMic => 'أنت بالفعل على المايك';

  @override
  String get allSeatsFull => 'كل المقاعد ممتلئة';

  @override
  String get requestSent => 'تم إرسال الطلب — بانتظار الموافقة';

  @override
  String get alreadyRequested => 'طلبك مرسل — انتظر الموافقة';

  @override
  String get micRequests => 'طلبات مايك';

  @override
  String get approve => 'قبول';

  @override
  String get reject => 'رفض';

  @override
  String get roomSettings => 'إعدادات الغرفة';

  @override
  String get roomName => 'اسم الغرفة';

  @override
  String get writeRoomName => 'اكتب اسم غرفتك';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get ok => 'تمام';

  @override
  String get welcomeToRoom => 'مرحباً بك في الغرفة! 🎯';

  @override
  String joinedRoom(Object name) {
    return 'انضم $name';
  }

  @override
  String raisedHand(Object name) {
    return '$name رفع يده ✋';
  }

  @override
  String requestedMic(Object name) {
    return '$name طلب مايك 🎤';
  }

  @override
  String satOnSeat(Object name, Object seatNumber) {
    return '$name جلس على المقعد $seatNumber 🎤';
  }

  @override
  String leftMic(Object name) {
    return '$name نزل من المايك';
  }

  @override
  String requestRejected(Object name) {
    return 'تم رفض طلب $name';
  }

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get addBioHint => 'اضغط على الإعدادات لإضافة نبذة';

  @override
  String get streak => 'سلسلة';

  @override
  String get lessons => 'دروس';

  @override
  String get words => 'كلمات';

  @override
  String get profileVisitors => 'زوار البروفايل';

  @override
  String get noVisitorsYet => 'لا يوجد زوار بعد';

  @override
  String get visitedRecently => 'زاروك مؤخراً';

  @override
  String get visitedYourProfile => 'زار بروفايلك';

  @override
  String get achievements => 'الإنجازات';

  @override
  String achievementsCount(Object count) {
    return '$count من 8 محققة';
  }

  @override
  String get achieved => '✅ محقق!';

  @override
  String get notAchieved => '🔒 لم يتحقق بعد';

  @override
  String get settings => 'الإعدادات';

  @override
  String get settingsSubtitle => 'الاسم، الصورة، النبذة';

  @override
  String get logout => 'تسجيل خروج';

  @override
  String get login => 'تسجيل دخول';

  @override
  String get editName => 'تعديل الاسم';

  @override
  String get changePhoto => 'تغيير الصورة';

  @override
  String get editBio => 'تعديل النبذة';

  @override
  String get aboutApp => 'عن التطبيق';

  @override
  String get resetProgress => 'إعادة التقدم';

  @override
  String get writeNewName => 'اكتب اسمك الجديد';

  @override
  String get writeBio => 'اكتب نبذة قصيرة عنك...';

  @override
  String get camera => 'كاميرا';

  @override
  String get gallery => 'معرض';

  @override
  String get account => 'الحساب';

  @override
  String get app => 'التطبيق';

  @override
  String get dangerZone => 'منطقة الخطر';

  @override
  String get resetConfirm => 'إعادة التقدم؟';

  @override
  String get resetWarning => 'سيتم مسح كل تقدمك ونقاطك وإنجازاتك';

  @override
  String get typeDeleteConfirm => 'اكتب \"مسح\" للتأكيد:';

  @override
  String get typeHere => 'اكتب هنا...';

  @override
  String get deleteAll => 'مسح الكل';

  @override
  String get learnEnglishEasy => 'تعلّم الإنجليزي بسهولة';

  @override
  String get appDescription => '450 سؤال • 3 مستويات • غرف صوتية';

  @override
  String get version => 'الإصدار 2.2.0';

  @override
  String get sendMessage => 'أرسل رسالة';

  @override
  String get visitRoom => 'زيارة غرفته';

  @override
  String get learnerInFahim => 'متعلم في فهيم';

  @override
  String messageRequest(Object name) {
    return 'رسالة لـ $name';
  }

  @override
  String writeFirstMessage(Object name) {
    return 'اكتب رسالتك الأولى — $name يحتاج يقبل طلبك.';
  }

  @override
  String get messageHint => 'مثلاً: Hi! I want to practice English with you';

  @override
  String get send => 'إرسال';

  @override
  String requestSentTo(Object name) {
    return 'تم إرسال طلب الرسالة لـ $name ✓';
  }

  @override
  String get conversationExists => 'فيه محادثة موجودة بينكم';

  @override
  String get newLearner => 'متعلم جديد';

  @override
  String get explorer => 'مستكشف';

  @override
  String get activeLearner => 'طالب نشيط';

  @override
  String get hardWorker => 'متعلم مجتهد';

  @override
  String get englishChamp => 'بطل الإنجليزي';

  @override
  String get langExpert => 'خبير اللغة';

  @override
  String get firstLesson => 'أول درس';

  @override
  String get firstLessonDesc => 'أكمل أول درس';

  @override
  String get fiveComplete => 'خمسة!';

  @override
  String get fiveCompleteDesc => 'أكمل 5 دروس';

  @override
  String get halfWay => 'نصف الطريق';

  @override
  String get halfWayDesc => 'أكمل 15 درس';

  @override
  String get completedAll => 'ختمتها!';

  @override
  String get completedAllDesc => 'أكمل كل المستويات';

  @override
  String get persistent => 'مثابر';

  @override
  String get persistentDesc => '7 أيام متواصلة';

  @override
  String get addicted => 'مدمن تعلم';

  @override
  String get addictedDesc => '30 يوم متواصل';

  @override
  String get pointCollector => 'جامع نقاط';

  @override
  String get pointCollectorDesc => 'اجمع 500 XP';

  @override
  String get legend => 'أسطورة';

  @override
  String get legendDesc => 'اجمع 2000 XP';

  @override
  String get level => 'المستوى';

  @override
  String levelLabel(Object level) {
    return 'المستوى $level';
  }

  @override
  String get beginner => 'مبتدئ';

  @override
  String get language => 'اللغة';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get now => 'الآن';

  @override
  String minutesAgo(Object count) {
    return 'من $count د';
  }

  @override
  String hoursAgo(Object count) {
    return 'من $count س';
  }

  @override
  String daysAgo(Object count) {
    return 'من $count ي';
  }

  @override
  String weeksAgo(Object count) {
    return 'من $count أسبوع';
  }

  @override
  String get online => 'متصل';

  @override
  String get startConversation => 'ابدأ المحادثة!';

  @override
  String get recording => 'جاري التسجيل';

  @override
  String get uploading => 'جاري الرفع...';

  @override
  String get writeMessage => 'اكتب رسالة...';

  @override
  String get voiceMsg => 'صوتي';

  @override
  String get recordingError => 'خطأ في التسجيل';

  @override
  String get error => 'خطأ';

  @override
  String get dailyChallenge => 'تحدي اليوم';

  @override
  String get dailyChallengeDesc =>
      '10 أسئلة • 8 دقائق\nاختبر معلوماتك وحقق أعلى نتيجة!';

  @override
  String get startChallenge => 'ابدأ التحدي 🔥';

  @override
  String questionOf(Object current, Object total) {
    return 'السؤال $current من $total';
  }

  @override
  String get nextQuestion => 'السؤال التالي';

  @override
  String get finishExam => 'إنهاء الاختبار';

  @override
  String get exitExam => 'الخروج من الاختبار؟';

  @override
  String get loseProgress => 'سيتم فقدان تقدمك الحالي.';

  @override
  String get continueBtn => 'متابعة';

  @override
  String get exams => 'الاختبارات';

  @override
  String get quickTest => 'اختبار سريع';

  @override
  String get fiveQuestions => '5 أسئلة';

  @override
  String get threeMinutes => '3 دقائق';

  @override
  String get random => 'عشوائي';

  @override
  String get grammarTest => 'اختبار القرامر';

  @override
  String get thirtyQuestions => '30 سؤال';

  @override
  String get twentyMinutes => '20 دقيقة';

  @override
  String get allLevels => 'كل المستويات والأنواع';

  @override
  String get ieltsTests => 'اختبارات IELTS';

  @override
  String get ieltsCenter => 'مركز IELTS';

  @override
  String get ieltsReading => 'اختبار القراءة';

  @override
  String get ieltsListening => 'اختبار الاستماع';

  @override
  String get startTest => 'ابدأ الاختبار';

  @override
  String get startTestEmoji => 'ابدأ الاختبار 📝';

  @override
  String get showResult => 'عرض النتيجة';

  @override
  String get tenQuestionsNew => '10 أسئلة جديدة • 8 دقائق';

  @override
  String get startChallengeArrow => 'ابدأ التحدي →';

  @override
  String get ieltsReadingSub => 'IELTS Academic Reading';

  @override
  String get ieltsListeningSub => 'IELTS Listening';

  @override
  String get ieltsInfo =>
      'اختبارات محاكية لاختبار IELTS الحقيقي\nالصعوبة: متوسطة → صعبة';

  @override
  String get readingDetails => 'القراءة 45 سؤال • الاستماع قريباً';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get comingSoonAudio => 'قريباً — يحتاج ملفات صوتية';

  @override
  String get topics => 'المواضيع:';

  @override
  String get questionTypes => 'أنواع الأسئلة:';

  @override
  String get examTips => 'نصائح للاختبار';

  @override
  String get tip1 => 'اقرأ الأسئلة أولاً ثم ابحث في النص';

  @override
  String get tip2 => 'لا تقضِ وقتاً طويلاً على سؤال واحد';

  @override
  String get tip3 => 'في True/False/NG — ابحث عن الكلمات المفتاحية';

  @override
  String get tip4 => 'راجع إجاباتك إذا تبقى وقت';

  @override
  String get tip5 => 'تدرّب على إدارة الوقت بين القطع';

  @override
  String get fillBlank => 'إكمال الفراغ';

  @override
  String get findError => 'تصحيح الخطأ';

  @override
  String get correctSentence => 'الجملة الصحيحة';

  @override
  String get grammar => 'قواعد';

  @override
  String get levels => 'المستويات';

  @override
  String get learnEnglish => 'تعلّم الإنجليزية';

  @override
  String get word => 'كلمة';

  @override
  String get lesson => 'درس';

  @override
  String get levelOne => 'المستوى الأول';

  @override
  String get beginnerLevel => 'المبتدئ';

  @override
  String get levelTwo => 'المستوى الثاني';

  @override
  String get aboveBeginner => 'فوق المبتدئ';

  @override
  String get levelThree => 'المستوى الثالث';

  @override
  String get intermediate => 'المتوسط';

  @override
  String get startLearning => 'ابدأ التعلم →';

  @override
  String get continueLearning => 'واصل التعلم →';

  @override
  String get completed => 'مكتمل ✓';

  @override
  String get todayTip => 'نصيحة اليوم';

  @override
  String get tipText => 'تعلّم 5 كلمات جديدة كل يوم = 1,825 كلمة في السنة!';

  @override
  String get audioNotFound => 'ملف الصوت غير موجود';

  @override
  String get writeYourAnswer => 'اكتب إجابتك...';

  @override
  String get submitExam => 'تسليم الاختبار';

  @override
  String get submitExamQ => 'تسليم الاختبار؟';

  @override
  String get submit => 'تسليم';

  @override
  String get review => 'مراجعة';

  @override
  String answeredOf(Object answered, Object total) {
    return 'أجبت على $answered من $total سؤال.';
  }

  @override
  String get loseAllAnswers => 'سيتم فقدان جميع إجاباتك.';

  @override
  String get section => 'القسم';

  @override
  String get audioSections => '4 أقسام صوتية';

  @override
  String get sixtyQuestions => '60 سؤال';

  @override
  String get thirtyMinutes => '30 دقيقة';

  @override
  String get progressiveDifficulty => 'صعوبة تصاعدية';

  @override
  String get connectHeadphones => 'تأكد من وصل السماعات';

  @override
  String get startTestHeadphones => 'ابدأ الاختبار 🎧';

  @override
  String get dailyConversation => 'محادثة يومية';

  @override
  String get campusTour => 'جولة جامعية';

  @override
  String get academicDiscussion => 'نقاش أكاديمي';

  @override
  String get lecture => 'محاضرة';

  @override
  String get passageText => 'النص';

  @override
  String get questions => 'الأسئلة';

  @override
  String get passage => 'القطعة';

  @override
  String get readingPassages => '3 قطع قراءة';

  @override
  String get fortyFiveQuestions => '45 سؤال';

  @override
  String get sixtyMinutes => '60 دقيقة';

  @override
  String get difficultyMedHard => 'صعوبة: متوسط → صعب';

  @override
  String get canSwitchTextQ => 'يمكنك التنقل بين النص والأسئلة';

  @override
  String get startTestBook => 'ابدأ الاختبار 📖';

  @override
  String get hard => 'صعب';

  @override
  String get medium => 'متوسط';

  @override
  String get writeAnswerHere => 'اكتب إجابتك هنا...';

  @override
  String get areYouSure => 'هل أنت متأكد؟';

  @override
  String get completedCheck => 'مكتمل ✅';

  @override
  String get retakeLesson => 'أعد الدرس 🔄';

  @override
  String get startLessonEmoji => 'ابدأ الدرس 🚀';

  @override
  String get noContent => 'لا يوجد محتوى';

  @override
  String get tapToTranslate => 'اضغط عشان تشوف الترجمة 🔍';

  @override
  String get previous => 'السابق';

  @override
  String get next => 'التالي';

  @override
  String get startExamEmoji => 'ابدأ الاختبار 🎯';

  @override
  String get excellentNext => 'ممتاز! التالي ➜';

  @override
  String get nextArrow => 'التالي ➜';

  @override
  String get finishLesson => 'إنهاء الدرس';

  @override
  String get trueAnswer => '✅ صح';

  @override
  String get falseAnswer => '❌ غلط';

  @override
  String get correctAnswerMsg => 'إجابة صحيحة! 🎉';

  @override
  String get theCorrectAnswer => 'الإجابة الصحيحة:';

  @override
  String get writeAnswer => 'اكتب الإجابة...';

  @override
  String get checkAnswer => 'تحقق ✓';

  @override
  String get correctEmoji => '🎉 صحيح!';

  @override
  String get wrongEmoji => '❌ غلط!';

  @override
  String get listenAndChoose => 'اسمع واختر 🎧';

  @override
  String get showQuestion => 'اعرض السؤال';

  @override
  String get typeFill => '✏️ أكمل الفراغ';

  @override
  String get typeCorrect => '✅ اختر الصحيحة';

  @override
  String get typeSituation => '🎭 وش تقول؟';

  @override
  String get typeMeaning => '📖 معنى الكلمة';

  @override
  String get typeError => '🔍 صحح الغلط';

  @override
  String get typeTrueFalse => '⚡ صح أو غلط';

  @override
  String get typeWrite => '⌨️ اكتب الإجابة';

  @override
  String get typeQuestion => '❓ سؤال';

  @override
  String get excellent => 'ممتاز!';

  @override
  String get wellDone => 'أحسنت!';

  @override
  String get tryAgain => 'حاول مرة ثانية';

  @override
  String get percentage => 'النسبة';

  @override
  String get correctLabel => 'صحيح';

  @override
  String get goBack => 'الرجوع 🏠';

  @override
  String get wantToExit => 'هل تريد الخروج؟';

  @override
  String get progressLost => 'سيضيع تقدمك';

  @override
  String get continueLesson => 'إكمال';

  @override
  String get back => 'رجوع';

  @override
  String lessonsCompleteOf(Object done, Object total) {
    return '$done من $total درس مكتمل';
  }

  @override
  String get startFirstLesson => 'ابدأ أول درس!';

  @override
  String remainingLessons(Object count) {
    return 'واصل التعلم! باقي $count دروس';
  }

  @override
  String get completedAllLessons => 'أكملت كل الدروس! 🎉';

  @override
  String questionCount(Object count) {
    return '$count سؤال';
  }

  @override
  String get test => 'اختبار';

  @override
  String get completeAllFirst => 'أكمل كل الدروس أولاً';

  @override
  String completedLevelTitle(Object title) {
    return 'أكملت $title!';
  }

  @override
  String get nextLabel => 'التالي';

  @override
  String get section2 => 'القسم 2';

  @override
  String get section3 => 'القسم 3';

  @override
  String get basic => 'الأساسي';

  @override
  String get jumpHere => 'القفز إلى هنا؟';

  @override
  String get completeCurrentToUnlock => 'أكمل القسم الحالي للفتح 🔒';

  @override
  String get completedAllLevelsMsg => 'أكملت كل المستويات!';

  @override
  String get completeToBeChamp => 'أكمل هذا المستوى لتصبح بطل!';

  @override
  String get learnDailySentences => 'تعلّم جمل وعبارات للحياة اليومية';

  @override
  String get advancedConversations => 'محادثات متقدمة وقواعد أكثر';

  @override
  String testOf(Object level) {
    return 'اختبار $level';
  }

  @override
  String get readyForChallenge => 'جاهز للتحدي؟ أنا واثق فيك! 🔥';

  @override
  String questionsLabel(Object count) {
    return '$count أسئلة';
  }

  @override
  String needCorrect(Object count) {
    return 'تحتاج $count إجابات صحيحة';
  }

  @override
  String get xpOnSuccess => '+100 XP عند النجاح';

  @override
  String get openChest => 'افتح الصندوق! 🗝️';

  @override
  String get later => 'لاحقاً';

  @override
  String get nextQuestionArrow => 'السؤال التالي ➜';

  @override
  String get congratulations => 'مبروك! 🎉';

  @override
  String passedTestOf(Object name) {
    return 'اجتزت اختبار $name!';
  }

  @override
  String get correctAnswersLabel => 'إجابة صحيحة';

  @override
  String get didNotPass => 'لم تنجح هذه المرة';

  @override
  String get dontBeSad => 'لا تحزن! حاول مرة ثانية! 💪';

  @override
  String needToPass(Object count) {
    return 'تحتاج $count للنجاح';
  }

  @override
  String get continueRocket => 'المتابعة 🚀';

  @override
  String get backToReview => 'العودة للمراجعة';

  @override
  String get retakeTest => 'إعادة الاختبار 🔄';

  @override
  String get signInApple => 'تسجيل بحساب Apple';

  @override
  String get signInGoogle => 'تسجيل بحساب قوقل';

  @override
  String get signInPhone => 'تسجيل برقم الجوال';

  @override
  String get skipLogin => 'تخطي التسجيل →';

  @override
  String get loginFailed => 'فشل تسجيل الدخول';

  @override
  String get enterOtp => 'أدخل رمز التحقق';

  @override
  String get enterPhone => 'أدخل رقم جوالك';

  @override
  String get sentCode => 'أرسلنا رمز لرقمك';

  @override
  String get willSendCode => 'بنرسل لك رمز تحقق';

  @override
  String get verify => 'تحقق';

  @override
  String get sendCode => 'أرسل الرمز';

  @override
  String get wrongOtp => 'رمز التحقق غلط';

  @override
  String get connectWithLearners => 'تواصل مع المتعلمين';

  @override
  String get request => 'طلب';

  @override
  String get messageRequests => 'طلبات الرسائل';

  @override
  String get waitingForReply => 'في انتظار الرد';

  @override
  String get conversations => 'المحادثات';

  @override
  String get noMessagesYet => 'لا توجد رسائل بعد\nادخل غرفة وتعرف على متعلمين!';

  @override
  String get loginToSeeMessages => 'سجل دخولك عشان تشوف رسائلك';

  @override
  String get errorLoadingMessages => 'خطأ في تحميل الرسائل';

  @override
  String get requestAccepted => 'تم قبول الطلب ✓';

  @override
  String get requestRejectedMsg => 'تم رفض الطلب';

  @override
  String get waitingForReplyDots => 'في انتظار الرد...';

  @override
  String get skip => 'تخطي';

  @override
  String get letsStart => 'يلا نبدأ! 🚀';

  @override
  String get onboard1Title => 'تعلّم الإنجليزية';

  @override
  String get onboard1Sub => 'من الكلمات إلى المحادثات، خطوة بخطوة مع صقر!';

  @override
  String get onboard1Falcon => 'مرحباً! أنا صقر، مرشدك لتعلّم الإنجليزية!';

  @override
  String get onboard2Title => 'مسار تعليمي ممتع';

  @override
  String get onboard2Sub =>
      'اتبع المسار، أكمل الدروس، واجتز الاختبارات لفتح مستويات جديدة!';

  @override
  String get onboard2Falcon => 'كل درس مغامرة جديدة! يلا!';

  @override
  String get onboard3Title => 'اختبارات وتحديات';

  @override
  String get onboard3Sub =>
      'اختبر مهاراتك في نهاية كل مستوى واحصل على الكأس الذهبية!';

  @override
  String get onboard3Falcon => 'اجمع النقاط واختبر نفسك! 💪';

  @override
  String get placementTest => 'اختبار تحديد المستوى';

  @override
  String get easy => 'سهل';

  @override
  String get yourLevelIs => 'مستواك هو:';

  @override
  String startFrom(Object level) {
    return 'ابدأ من $level 🚀';
  }

  @override
  String get quickTestDesc =>
      '5 أسئلة عشوائية • 3 دقائق\nمثالي للمراجعة السريعة!';

  @override
  String get startQuick => 'ابدأ ⚡';

  @override
  String get nextArrowLeft => 'التالي ←';

  @override
  String get whatDoesItMean => 'وش معنى هالكلمة؟';

  @override
  String get whatInEnglish => 'وش الكلمة بالإنجليزي؟';

  @override
  String completedLessonSuccess(Object name) {
    return 'أكملت درس \"$name\" بنجاح!';
  }

  @override
  String get needToReview => 'تحتاج تراجع الكلمات';

  @override
  String get backToMain => 'الرجوع للرئيسية 🏠';

  @override
  String roomOf(Object name) {
    return 'غرفة $name';
  }

  @override
  String get learner => 'متعلم';

  @override
  String get a1Beginner => 'A1 — مبتدئ';

  @override
  String get user => 'مستخدم';
}
