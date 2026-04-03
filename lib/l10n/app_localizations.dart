import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'فهيم'**
  String get appName;

  /// No description provided for @tabRooms.
  ///
  /// In ar, this message translates to:
  /// **'الغرف'**
  String get tabRooms;

  /// No description provided for @tabPath.
  ///
  /// In ar, this message translates to:
  /// **'المسار'**
  String get tabPath;

  /// No description provided for @tabExams.
  ///
  /// In ar, this message translates to:
  /// **'اختبارات'**
  String get tabExams;

  /// No description provided for @tabProfile.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get tabProfile;

  /// No description provided for @voiceRooms.
  ///
  /// In ar, this message translates to:
  /// **'الغرف الصوتية'**
  String get voiceRooms;

  /// No description provided for @rooms.
  ///
  /// In ar, this message translates to:
  /// **'غرف'**
  String get rooms;

  /// No description provided for @messages.
  ///
  /// In ar, this message translates to:
  /// **'رسائل'**
  String get messages;

  /// No description provided for @noRoomsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد غرف بعد\nسجل دخولك وغرفتك تتنشأ تلقائياً'**
  String get noRoomsYet;

  /// No description provided for @errorLoadingRooms.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في تحميل الغرف'**
  String get errorLoadingRooms;

  /// No description provided for @liveRooms.
  ///
  /// In ar, this message translates to:
  /// **'غرفة مباشرة'**
  String get liveRooms;

  /// No description provided for @talkWithLearners.
  ///
  /// In ar, this message translates to:
  /// **'تحدث مع متعلمين آخرين'**
  String get talkWithLearners;

  /// No description provided for @noOnlineNow.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد متصلين حالياً'**
  String get noOnlineNow;

  /// No description provided for @connectedCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} متصل'**
  String connectedCount(Object count);

  /// No description provided for @enter.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get enter;

  /// No description provided for @empty.
  ///
  /// In ar, this message translates to:
  /// **'فاضية'**
  String get empty;

  /// No description provided for @onMic.
  ///
  /// In ar, this message translates to:
  /// **'على المايك'**
  String get onMic;

  /// No description provided for @listeners.
  ///
  /// In ar, this message translates to:
  /// **'المستمعين'**
  String get listeners;

  /// No description provided for @available.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get available;

  /// No description provided for @chat.
  ///
  /// In ar, this message translates to:
  /// **'المحادثة'**
  String get chat;

  /// No description provided for @writeComment.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تعليق...'**
  String get writeComment;

  /// No description provided for @leave.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get leave;

  /// No description provided for @leaveRoom.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة الغرفة؟'**
  String get leaveRoom;

  /// No description provided for @wantToLeave.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد الخروج؟'**
  String get wantToLeave;

  /// No description provided for @stay.
  ///
  /// In ar, this message translates to:
  /// **'البقاء'**
  String get stay;

  /// No description provided for @requestMic.
  ///
  /// In ar, this message translates to:
  /// **'طلب مايك'**
  String get requestMic;

  /// No description provided for @sitOnMic.
  ///
  /// In ar, this message translates to:
  /// **'اجلس على المايك'**
  String get sitOnMic;

  /// No description provided for @willSitOnSeat.
  ///
  /// In ar, this message translates to:
  /// **'بتجلس على المقعد {seatNumber}'**
  String willSitOnSeat(Object seatNumber);

  /// No description provided for @stepDown.
  ///
  /// In ar, this message translates to:
  /// **'نزول من المايك'**
  String get stepDown;

  /// No description provided for @backToListeners.
  ///
  /// In ar, this message translates to:
  /// **'بترجع للمستمعين'**
  String get backToListeners;

  /// No description provided for @stepDownBtn.
  ///
  /// In ar, this message translates to:
  /// **'نزول'**
  String get stepDownBtn;

  /// No description provided for @alreadyOnMic.
  ///
  /// In ar, this message translates to:
  /// **'أنت بالفعل على المايك'**
  String get alreadyOnMic;

  /// No description provided for @allSeatsFull.
  ///
  /// In ar, this message translates to:
  /// **'كل المقاعد ممتلئة'**
  String get allSeatsFull;

  /// No description provided for @requestSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الطلب — بانتظار الموافقة'**
  String get requestSent;

  /// No description provided for @alreadyRequested.
  ///
  /// In ar, this message translates to:
  /// **'طلبك مرسل — انتظر الموافقة'**
  String get alreadyRequested;

  /// No description provided for @micRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات مايك'**
  String get micRequests;

  /// No description provided for @approve.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get reject;

  /// No description provided for @roomSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الغرفة'**
  String get roomSettings;

  /// No description provided for @roomName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الغرفة'**
  String get roomName;

  /// No description provided for @writeRoomName.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم غرفتك'**
  String get writeRoomName;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get ok;

  /// No description provided for @welcomeToRoom.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بك في الغرفة! 🎯'**
  String get welcomeToRoom;

  /// No description provided for @joinedRoom.
  ///
  /// In ar, this message translates to:
  /// **'انضم {name}'**
  String joinedRoom(Object name);

  /// No description provided for @raisedHand.
  ///
  /// In ar, this message translates to:
  /// **'{name} رفع يده ✋'**
  String raisedHand(Object name);

  /// No description provided for @requestedMic.
  ///
  /// In ar, this message translates to:
  /// **'{name} طلب مايك 🎤'**
  String requestedMic(Object name);

  /// No description provided for @satOnSeat.
  ///
  /// In ar, this message translates to:
  /// **'{name} جلس على المقعد {seatNumber} 🎤'**
  String satOnSeat(Object name, Object seatNumber);

  /// No description provided for @leftMic.
  ///
  /// In ar, this message translates to:
  /// **'{name} نزل من المايك'**
  String leftMic(Object name);

  /// No description provided for @requestRejected.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض طلب {name}'**
  String requestRejected(Object name);

  /// No description provided for @profile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profile;

  /// No description provided for @addBioHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الإعدادات لإضافة نبذة'**
  String get addBioHint;

  /// No description provided for @streak.
  ///
  /// In ar, this message translates to:
  /// **'سلسلة'**
  String get streak;

  /// No description provided for @lessons.
  ///
  /// In ar, this message translates to:
  /// **'دروس'**
  String get lessons;

  /// No description provided for @words.
  ///
  /// In ar, this message translates to:
  /// **'كلمات'**
  String get words;

  /// No description provided for @profileVisitors.
  ///
  /// In ar, this message translates to:
  /// **'زوار البروفايل'**
  String get profileVisitors;

  /// No description provided for @noVisitorsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد زوار بعد'**
  String get noVisitorsYet;

  /// No description provided for @visitedRecently.
  ///
  /// In ar, this message translates to:
  /// **'زاروك مؤخراً'**
  String get visitedRecently;

  /// No description provided for @visitedYourProfile.
  ///
  /// In ar, this message translates to:
  /// **'زار بروفايلك'**
  String get visitedYourProfile;

  /// No description provided for @achievements.
  ///
  /// In ar, this message translates to:
  /// **'الإنجازات'**
  String get achievements;

  /// No description provided for @achievementsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} من 8 محققة'**
  String achievementsCount(Object count);

  /// No description provided for @achieved.
  ///
  /// In ar, this message translates to:
  /// **'✅ محقق!'**
  String get achieved;

  /// No description provided for @notAchieved.
  ///
  /// In ar, this message translates to:
  /// **'🔒 لم يتحقق بعد'**
  String get notAchieved;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @settingsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'الاسم، الصورة، النبذة'**
  String get settingsSubtitle;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل خروج'**
  String get logout;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دخول'**
  String get login;

  /// No description provided for @editName.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الاسم'**
  String get editName;

  /// No description provided for @changePhoto.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الصورة'**
  String get changePhoto;

  /// No description provided for @editBio.
  ///
  /// In ar, this message translates to:
  /// **'تعديل النبذة'**
  String get editBio;

  /// No description provided for @aboutApp.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get aboutApp;

  /// No description provided for @resetProgress.
  ///
  /// In ar, this message translates to:
  /// **'إعادة التقدم'**
  String get resetProgress;

  /// No description provided for @writeNewName.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمك الجديد'**
  String get writeNewName;

  /// No description provided for @writeBio.
  ///
  /// In ar, this message translates to:
  /// **'اكتب نبذة قصيرة عنك...'**
  String get writeBio;

  /// No description provided for @camera.
  ///
  /// In ar, this message translates to:
  /// **'كاميرا'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In ar, this message translates to:
  /// **'معرض'**
  String get gallery;

  /// No description provided for @account.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get account;

  /// No description provided for @app.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق'**
  String get app;

  /// No description provided for @dangerZone.
  ///
  /// In ar, this message translates to:
  /// **'منطقة الخطر'**
  String get dangerZone;

  /// No description provided for @resetConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إعادة التقدم؟'**
  String get resetConfirm;

  /// No description provided for @resetWarning.
  ///
  /// In ar, this message translates to:
  /// **'سيتم مسح كل تقدمك ونقاطك وإنجازاتك'**
  String get resetWarning;

  /// No description provided for @typeDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'اكتب \"مسح\" للتأكيد:'**
  String get typeDeleteConfirm;

  /// No description provided for @typeHere.
  ///
  /// In ar, this message translates to:
  /// **'اكتب هنا...'**
  String get typeHere;

  /// No description provided for @deleteAll.
  ///
  /// In ar, this message translates to:
  /// **'مسح الكل'**
  String get deleteAll;

  /// No description provided for @learnEnglishEasy.
  ///
  /// In ar, this message translates to:
  /// **'تعلّم الإنجليزي بسهولة'**
  String get learnEnglishEasy;

  /// No description provided for @appDescription.
  ///
  /// In ar, this message translates to:
  /// **'450 سؤال • 3 مستويات • غرف صوتية'**
  String get appDescription;

  /// No description provided for @version.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار 2.2.0'**
  String get version;

  /// No description provided for @sendMessage.
  ///
  /// In ar, this message translates to:
  /// **'أرسل رسالة'**
  String get sendMessage;

  /// No description provided for @visitRoom.
  ///
  /// In ar, this message translates to:
  /// **'زيارة غرفته'**
  String get visitRoom;

  /// No description provided for @learnerInFahim.
  ///
  /// In ar, this message translates to:
  /// **'متعلم في فهيم'**
  String get learnerInFahim;

  /// No description provided for @messageRequest.
  ///
  /// In ar, this message translates to:
  /// **'رسالة لـ {name}'**
  String messageRequest(Object name);

  /// No description provided for @writeFirstMessage.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسالتك الأولى — {name} يحتاج يقبل طلبك.'**
  String writeFirstMessage(Object name);

  /// No description provided for @messageHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: Hi! I want to practice English with you'**
  String get messageHint;

  /// No description provided for @send.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get send;

  /// No description provided for @requestSentTo.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب الرسالة لـ {name} ✓'**
  String requestSentTo(Object name);

  /// No description provided for @conversationExists.
  ///
  /// In ar, this message translates to:
  /// **'فيه محادثة موجودة بينكم'**
  String get conversationExists;

  /// No description provided for @newLearner.
  ///
  /// In ar, this message translates to:
  /// **'متعلم جديد'**
  String get newLearner;

  /// No description provided for @explorer.
  ///
  /// In ar, this message translates to:
  /// **'مستكشف'**
  String get explorer;

  /// No description provided for @activeLearner.
  ///
  /// In ar, this message translates to:
  /// **'طالب نشيط'**
  String get activeLearner;

  /// No description provided for @hardWorker.
  ///
  /// In ar, this message translates to:
  /// **'متعلم مجتهد'**
  String get hardWorker;

  /// No description provided for @englishChamp.
  ///
  /// In ar, this message translates to:
  /// **'بطل الإنجليزي'**
  String get englishChamp;

  /// No description provided for @langExpert.
  ///
  /// In ar, this message translates to:
  /// **'خبير اللغة'**
  String get langExpert;

  /// No description provided for @firstLesson.
  ///
  /// In ar, this message translates to:
  /// **'أول درس'**
  String get firstLesson;

  /// No description provided for @firstLessonDesc.
  ///
  /// In ar, this message translates to:
  /// **'أكمل أول درس'**
  String get firstLessonDesc;

  /// No description provided for @fiveComplete.
  ///
  /// In ar, this message translates to:
  /// **'خمسة!'**
  String get fiveComplete;

  /// No description provided for @fiveCompleteDesc.
  ///
  /// In ar, this message translates to:
  /// **'أكمل 5 دروس'**
  String get fiveCompleteDesc;

  /// No description provided for @halfWay.
  ///
  /// In ar, this message translates to:
  /// **'نصف الطريق'**
  String get halfWay;

  /// No description provided for @halfWayDesc.
  ///
  /// In ar, this message translates to:
  /// **'أكمل 15 درس'**
  String get halfWayDesc;

  /// No description provided for @completedAll.
  ///
  /// In ar, this message translates to:
  /// **'ختمتها!'**
  String get completedAll;

  /// No description provided for @completedAllDesc.
  ///
  /// In ar, this message translates to:
  /// **'أكمل كل المستويات'**
  String get completedAllDesc;

  /// No description provided for @persistent.
  ///
  /// In ar, this message translates to:
  /// **'مثابر'**
  String get persistent;

  /// No description provided for @persistentDesc.
  ///
  /// In ar, this message translates to:
  /// **'7 أيام متواصلة'**
  String get persistentDesc;

  /// No description provided for @addicted.
  ///
  /// In ar, this message translates to:
  /// **'مدمن تعلم'**
  String get addicted;

  /// No description provided for @addictedDesc.
  ///
  /// In ar, this message translates to:
  /// **'30 يوم متواصل'**
  String get addictedDesc;

  /// No description provided for @pointCollector.
  ///
  /// In ar, this message translates to:
  /// **'جامع نقاط'**
  String get pointCollector;

  /// No description provided for @pointCollectorDesc.
  ///
  /// In ar, this message translates to:
  /// **'اجمع 500 XP'**
  String get pointCollectorDesc;

  /// No description provided for @legend.
  ///
  /// In ar, this message translates to:
  /// **'أسطورة'**
  String get legend;

  /// No description provided for @legendDesc.
  ///
  /// In ar, this message translates to:
  /// **'اجمع 2000 XP'**
  String get legendDesc;

  /// No description provided for @level.
  ///
  /// In ar, this message translates to:
  /// **'المستوى'**
  String get level;

  /// No description provided for @levelLabel.
  ///
  /// In ar, this message translates to:
  /// **'المستوى {level}'**
  String levelLabel(Object level);

  /// No description provided for @beginner.
  ///
  /// In ar, this message translates to:
  /// **'مبتدئ'**
  String get beginner;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @now.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get now;

  /// No description provided for @minutesAgo.
  ///
  /// In ar, this message translates to:
  /// **'من {count} د'**
  String minutesAgo(Object count);

  /// No description provided for @hoursAgo.
  ///
  /// In ar, this message translates to:
  /// **'من {count} س'**
  String hoursAgo(Object count);

  /// No description provided for @daysAgo.
  ///
  /// In ar, this message translates to:
  /// **'من {count} ي'**
  String daysAgo(Object count);

  /// No description provided for @weeksAgo.
  ///
  /// In ar, this message translates to:
  /// **'من {count} أسبوع'**
  String weeksAgo(Object count);

  /// No description provided for @online.
  ///
  /// In ar, this message translates to:
  /// **'متصل'**
  String get online;

  /// No description provided for @startConversation.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ المحادثة!'**
  String get startConversation;

  /// No description provided for @recording.
  ///
  /// In ar, this message translates to:
  /// **'جاري التسجيل'**
  String get recording;

  /// No description provided for @uploading.
  ///
  /// In ar, this message translates to:
  /// **'جاري الرفع...'**
  String get uploading;

  /// No description provided for @writeMessage.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسالة...'**
  String get writeMessage;

  /// No description provided for @voiceMsg.
  ///
  /// In ar, this message translates to:
  /// **'صوتي'**
  String get voiceMsg;

  /// No description provided for @recordingError.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في التسجيل'**
  String get recordingError;

  /// No description provided for @error.
  ///
  /// In ar, this message translates to:
  /// **'خطأ'**
  String get error;

  /// No description provided for @dailyChallenge.
  ///
  /// In ar, this message translates to:
  /// **'تحدي اليوم'**
  String get dailyChallenge;

  /// No description provided for @dailyChallengeDesc.
  ///
  /// In ar, this message translates to:
  /// **'10 أسئلة • 8 دقائق\nاختبر معلوماتك وحقق أعلى نتيجة!'**
  String get dailyChallengeDesc;

  /// No description provided for @startChallenge.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التحدي 🔥'**
  String get startChallenge;

  /// No description provided for @questionOf.
  ///
  /// In ar, this message translates to:
  /// **'السؤال {current} من {total}'**
  String questionOf(Object current, Object total);

  /// No description provided for @nextQuestion.
  ///
  /// In ar, this message translates to:
  /// **'السؤال التالي'**
  String get nextQuestion;

  /// No description provided for @finishExam.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء الاختبار'**
  String get finishExam;

  /// No description provided for @exitExam.
  ///
  /// In ar, this message translates to:
  /// **'الخروج من الاختبار؟'**
  String get exitExam;

  /// No description provided for @loseProgress.
  ///
  /// In ar, this message translates to:
  /// **'سيتم فقدان تقدمك الحالي.'**
  String get loseProgress;

  /// No description provided for @continueBtn.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueBtn;

  /// No description provided for @exams.
  ///
  /// In ar, this message translates to:
  /// **'الاختبارات'**
  String get exams;

  /// No description provided for @quickTest.
  ///
  /// In ar, this message translates to:
  /// **'اختبار سريع'**
  String get quickTest;

  /// No description provided for @fiveQuestions.
  ///
  /// In ar, this message translates to:
  /// **'5 أسئلة'**
  String get fiveQuestions;

  /// No description provided for @threeMinutes.
  ///
  /// In ar, this message translates to:
  /// **'3 دقائق'**
  String get threeMinutes;

  /// No description provided for @random.
  ///
  /// In ar, this message translates to:
  /// **'عشوائي'**
  String get random;

  /// No description provided for @grammarTest.
  ///
  /// In ar, this message translates to:
  /// **'اختبار القرامر'**
  String get grammarTest;

  /// No description provided for @thirtyQuestions.
  ///
  /// In ar, this message translates to:
  /// **'30 سؤال'**
  String get thirtyQuestions;

  /// No description provided for @twentyMinutes.
  ///
  /// In ar, this message translates to:
  /// **'20 دقيقة'**
  String get twentyMinutes;

  /// No description provided for @allLevels.
  ///
  /// In ar, this message translates to:
  /// **'كل المستويات والأنواع'**
  String get allLevels;

  /// No description provided for @ieltsTests.
  ///
  /// In ar, this message translates to:
  /// **'اختبارات IELTS'**
  String get ieltsTests;

  /// No description provided for @ieltsCenter.
  ///
  /// In ar, this message translates to:
  /// **'مركز IELTS'**
  String get ieltsCenter;

  /// No description provided for @ieltsReading.
  ///
  /// In ar, this message translates to:
  /// **'اختبار القراءة'**
  String get ieltsReading;

  /// No description provided for @ieltsListening.
  ///
  /// In ar, this message translates to:
  /// **'اختبار الاستماع'**
  String get ieltsListening;

  /// No description provided for @startTest.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الاختبار'**
  String get startTest;

  /// No description provided for @startTestEmoji.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الاختبار 📝'**
  String get startTestEmoji;

  /// No description provided for @showResult.
  ///
  /// In ar, this message translates to:
  /// **'عرض النتيجة'**
  String get showResult;

  /// No description provided for @tenQuestionsNew.
  ///
  /// In ar, this message translates to:
  /// **'10 أسئلة جديدة • 8 دقائق'**
  String get tenQuestionsNew;

  /// No description provided for @startChallengeArrow.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التحدي →'**
  String get startChallengeArrow;

  /// No description provided for @ieltsReadingSub.
  ///
  /// In ar, this message translates to:
  /// **'IELTS Academic Reading'**
  String get ieltsReadingSub;

  /// No description provided for @ieltsListeningSub.
  ///
  /// In ar, this message translates to:
  /// **'IELTS Listening'**
  String get ieltsListeningSub;

  /// No description provided for @ieltsInfo.
  ///
  /// In ar, this message translates to:
  /// **'اختبارات محاكية لاختبار IELTS الحقيقي\nالصعوبة: متوسطة → صعبة'**
  String get ieltsInfo;

  /// No description provided for @readingDetails.
  ///
  /// In ar, this message translates to:
  /// **'القراءة 45 سؤال • الاستماع قريباً'**
  String get readingDetails;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get comingSoon;

  /// No description provided for @comingSoonAudio.
  ///
  /// In ar, this message translates to:
  /// **'قريباً — يحتاج ملفات صوتية'**
  String get comingSoonAudio;

  /// No description provided for @topics.
  ///
  /// In ar, this message translates to:
  /// **'المواضيع:'**
  String get topics;

  /// No description provided for @questionTypes.
  ///
  /// In ar, this message translates to:
  /// **'أنواع الأسئلة:'**
  String get questionTypes;

  /// No description provided for @examTips.
  ///
  /// In ar, this message translates to:
  /// **'نصائح للاختبار'**
  String get examTips;

  /// No description provided for @tip1.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الأسئلة أولاً ثم ابحث في النص'**
  String get tip1;

  /// No description provided for @tip2.
  ///
  /// In ar, this message translates to:
  /// **'لا تقضِ وقتاً طويلاً على سؤال واحد'**
  String get tip2;

  /// No description provided for @tip3.
  ///
  /// In ar, this message translates to:
  /// **'في True/False/NG — ابحث عن الكلمات المفتاحية'**
  String get tip3;

  /// No description provided for @tip4.
  ///
  /// In ar, this message translates to:
  /// **'راجع إجاباتك إذا تبقى وقت'**
  String get tip4;

  /// No description provided for @tip5.
  ///
  /// In ar, this message translates to:
  /// **'تدرّب على إدارة الوقت بين القطع'**
  String get tip5;

  /// No description provided for @fillBlank.
  ///
  /// In ar, this message translates to:
  /// **'إكمال الفراغ'**
  String get fillBlank;

  /// No description provided for @findError.
  ///
  /// In ar, this message translates to:
  /// **'تصحيح الخطأ'**
  String get findError;

  /// No description provided for @correctSentence.
  ///
  /// In ar, this message translates to:
  /// **'الجملة الصحيحة'**
  String get correctSentence;

  /// No description provided for @grammar.
  ///
  /// In ar, this message translates to:
  /// **'قواعد'**
  String get grammar;

  /// No description provided for @levels.
  ///
  /// In ar, this message translates to:
  /// **'المستويات'**
  String get levels;

  /// No description provided for @learnEnglish.
  ///
  /// In ar, this message translates to:
  /// **'تعلّم الإنجليزية'**
  String get learnEnglish;

  /// No description provided for @word.
  ///
  /// In ar, this message translates to:
  /// **'كلمة'**
  String get word;

  /// No description provided for @lesson.
  ///
  /// In ar, this message translates to:
  /// **'درس'**
  String get lesson;

  /// No description provided for @levelOne.
  ///
  /// In ar, this message translates to:
  /// **'المستوى الأول'**
  String get levelOne;

  /// No description provided for @beginnerLevel.
  ///
  /// In ar, this message translates to:
  /// **'المبتدئ'**
  String get beginnerLevel;

  /// No description provided for @levelTwo.
  ///
  /// In ar, this message translates to:
  /// **'المستوى الثاني'**
  String get levelTwo;

  /// No description provided for @aboveBeginner.
  ///
  /// In ar, this message translates to:
  /// **'فوق المبتدئ'**
  String get aboveBeginner;

  /// No description provided for @levelThree.
  ///
  /// In ar, this message translates to:
  /// **'المستوى الثالث'**
  String get levelThree;

  /// No description provided for @intermediate.
  ///
  /// In ar, this message translates to:
  /// **'المتوسط'**
  String get intermediate;

  /// No description provided for @startLearning.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التعلم →'**
  String get startLearning;

  /// No description provided for @continueLearning.
  ///
  /// In ar, this message translates to:
  /// **'واصل التعلم →'**
  String get continueLearning;

  /// No description provided for @completed.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل ✓'**
  String get completed;

  /// No description provided for @todayTip.
  ///
  /// In ar, this message translates to:
  /// **'نصيحة اليوم'**
  String get todayTip;

  /// No description provided for @tipText.
  ///
  /// In ar, this message translates to:
  /// **'تعلّم 5 كلمات جديدة كل يوم = 1,825 كلمة في السنة!'**
  String get tipText;

  /// No description provided for @audioNotFound.
  ///
  /// In ar, this message translates to:
  /// **'ملف الصوت غير موجود'**
  String get audioNotFound;

  /// No description provided for @writeYourAnswer.
  ///
  /// In ar, this message translates to:
  /// **'اكتب إجابتك...'**
  String get writeYourAnswer;

  /// No description provided for @submitExam.
  ///
  /// In ar, this message translates to:
  /// **'تسليم الاختبار'**
  String get submitExam;

  /// No description provided for @submitExamQ.
  ///
  /// In ar, this message translates to:
  /// **'تسليم الاختبار؟'**
  String get submitExamQ;

  /// No description provided for @submit.
  ///
  /// In ar, this message translates to:
  /// **'تسليم'**
  String get submit;

  /// No description provided for @review.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get review;

  /// No description provided for @answeredOf.
  ///
  /// In ar, this message translates to:
  /// **'أجبت على {answered} من {total} سؤال.'**
  String answeredOf(Object answered, Object total);

  /// No description provided for @loseAllAnswers.
  ///
  /// In ar, this message translates to:
  /// **'سيتم فقدان جميع إجاباتك.'**
  String get loseAllAnswers;

  /// No description provided for @section.
  ///
  /// In ar, this message translates to:
  /// **'القسم'**
  String get section;

  /// No description provided for @audioSections.
  ///
  /// In ar, this message translates to:
  /// **'4 أقسام صوتية'**
  String get audioSections;

  /// No description provided for @sixtyQuestions.
  ///
  /// In ar, this message translates to:
  /// **'60 سؤال'**
  String get sixtyQuestions;

  /// No description provided for @thirtyMinutes.
  ///
  /// In ar, this message translates to:
  /// **'30 دقيقة'**
  String get thirtyMinutes;

  /// No description provided for @progressiveDifficulty.
  ///
  /// In ar, this message translates to:
  /// **'صعوبة تصاعدية'**
  String get progressiveDifficulty;

  /// No description provided for @connectHeadphones.
  ///
  /// In ar, this message translates to:
  /// **'تأكد من وصل السماعات'**
  String get connectHeadphones;

  /// No description provided for @startTestHeadphones.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الاختبار 🎧'**
  String get startTestHeadphones;

  /// No description provided for @dailyConversation.
  ///
  /// In ar, this message translates to:
  /// **'محادثة يومية'**
  String get dailyConversation;

  /// No description provided for @campusTour.
  ///
  /// In ar, this message translates to:
  /// **'جولة جامعية'**
  String get campusTour;

  /// No description provided for @academicDiscussion.
  ///
  /// In ar, this message translates to:
  /// **'نقاش أكاديمي'**
  String get academicDiscussion;

  /// No description provided for @lecture.
  ///
  /// In ar, this message translates to:
  /// **'محاضرة'**
  String get lecture;

  /// No description provided for @passageText.
  ///
  /// In ar, this message translates to:
  /// **'النص'**
  String get passageText;

  /// No description provided for @questions.
  ///
  /// In ar, this message translates to:
  /// **'الأسئلة'**
  String get questions;

  /// No description provided for @passage.
  ///
  /// In ar, this message translates to:
  /// **'القطعة'**
  String get passage;

  /// No description provided for @readingPassages.
  ///
  /// In ar, this message translates to:
  /// **'3 قطع قراءة'**
  String get readingPassages;

  /// No description provided for @fortyFiveQuestions.
  ///
  /// In ar, this message translates to:
  /// **'45 سؤال'**
  String get fortyFiveQuestions;

  /// No description provided for @sixtyMinutes.
  ///
  /// In ar, this message translates to:
  /// **'60 دقيقة'**
  String get sixtyMinutes;

  /// No description provided for @difficultyMedHard.
  ///
  /// In ar, this message translates to:
  /// **'صعوبة: متوسط → صعب'**
  String get difficultyMedHard;

  /// No description provided for @canSwitchTextQ.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك التنقل بين النص والأسئلة'**
  String get canSwitchTextQ;

  /// No description provided for @startTestBook.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الاختبار 📖'**
  String get startTestBook;

  /// No description provided for @hard.
  ///
  /// In ar, this message translates to:
  /// **'صعب'**
  String get hard;

  /// No description provided for @medium.
  ///
  /// In ar, this message translates to:
  /// **'متوسط'**
  String get medium;

  /// No description provided for @writeAnswerHere.
  ///
  /// In ar, this message translates to:
  /// **'اكتب إجابتك هنا...'**
  String get writeAnswerHere;

  /// No description provided for @areYouSure.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد؟'**
  String get areYouSure;

  /// No description provided for @completedCheck.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل ✅'**
  String get completedCheck;

  /// No description provided for @retakeLesson.
  ///
  /// In ar, this message translates to:
  /// **'أعد الدرس 🔄'**
  String get retakeLesson;

  /// No description provided for @startLessonEmoji.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الدرس 🚀'**
  String get startLessonEmoji;

  /// No description provided for @noContent.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد محتوى'**
  String get noContent;

  /// No description provided for @tapToTranslate.
  ///
  /// In ar, this message translates to:
  /// **'اضغط عشان تشوف الترجمة 🔍'**
  String get tapToTranslate;

  /// No description provided for @previous.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @startExamEmoji.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الاختبار 🎯'**
  String get startExamEmoji;

  /// No description provided for @excellentNext.
  ///
  /// In ar, this message translates to:
  /// **'ممتاز! التالي ➜'**
  String get excellentNext;

  /// No description provided for @nextArrow.
  ///
  /// In ar, this message translates to:
  /// **'التالي ➜'**
  String get nextArrow;

  /// No description provided for @finishLesson.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء الدرس'**
  String get finishLesson;

  /// No description provided for @trueAnswer.
  ///
  /// In ar, this message translates to:
  /// **'✅ صح'**
  String get trueAnswer;

  /// No description provided for @falseAnswer.
  ///
  /// In ar, this message translates to:
  /// **'❌ غلط'**
  String get falseAnswer;

  /// No description provided for @correctAnswerMsg.
  ///
  /// In ar, this message translates to:
  /// **'إجابة صحيحة! 🎉'**
  String get correctAnswerMsg;

  /// No description provided for @theCorrectAnswer.
  ///
  /// In ar, this message translates to:
  /// **'الإجابة الصحيحة:'**
  String get theCorrectAnswer;

  /// No description provided for @writeAnswer.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الإجابة...'**
  String get writeAnswer;

  /// No description provided for @checkAnswer.
  ///
  /// In ar, this message translates to:
  /// **'تحقق ✓'**
  String get checkAnswer;

  /// No description provided for @correctEmoji.
  ///
  /// In ar, this message translates to:
  /// **'🎉 صحيح!'**
  String get correctEmoji;

  /// No description provided for @wrongEmoji.
  ///
  /// In ar, this message translates to:
  /// **'❌ غلط!'**
  String get wrongEmoji;

  /// No description provided for @listenAndChoose.
  ///
  /// In ar, this message translates to:
  /// **'اسمع واختر 🎧'**
  String get listenAndChoose;

  /// No description provided for @showQuestion.
  ///
  /// In ar, this message translates to:
  /// **'اعرض السؤال'**
  String get showQuestion;

  /// No description provided for @typeFill.
  ///
  /// In ar, this message translates to:
  /// **'✏️ أكمل الفراغ'**
  String get typeFill;

  /// No description provided for @typeCorrect.
  ///
  /// In ar, this message translates to:
  /// **'✅ اختر الصحيحة'**
  String get typeCorrect;

  /// No description provided for @typeSituation.
  ///
  /// In ar, this message translates to:
  /// **'🎭 وش تقول؟'**
  String get typeSituation;

  /// No description provided for @typeMeaning.
  ///
  /// In ar, this message translates to:
  /// **'📖 معنى الكلمة'**
  String get typeMeaning;

  /// No description provided for @typeError.
  ///
  /// In ar, this message translates to:
  /// **'🔍 صحح الغلط'**
  String get typeError;

  /// No description provided for @typeTrueFalse.
  ///
  /// In ar, this message translates to:
  /// **'⚡ صح أو غلط'**
  String get typeTrueFalse;

  /// No description provided for @typeWrite.
  ///
  /// In ar, this message translates to:
  /// **'⌨️ اكتب الإجابة'**
  String get typeWrite;

  /// No description provided for @typeQuestion.
  ///
  /// In ar, this message translates to:
  /// **'❓ سؤال'**
  String get typeQuestion;

  /// No description provided for @excellent.
  ///
  /// In ar, this message translates to:
  /// **'ممتاز!'**
  String get excellent;

  /// No description provided for @wellDone.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت!'**
  String get wellDone;

  /// No description provided for @tryAgain.
  ///
  /// In ar, this message translates to:
  /// **'حاول مرة ثانية'**
  String get tryAgain;

  /// No description provided for @percentage.
  ///
  /// In ar, this message translates to:
  /// **'النسبة'**
  String get percentage;

  /// No description provided for @correctLabel.
  ///
  /// In ar, this message translates to:
  /// **'صحيح'**
  String get correctLabel;

  /// No description provided for @goBack.
  ///
  /// In ar, this message translates to:
  /// **'الرجوع 🏠'**
  String get goBack;

  /// No description provided for @wantToExit.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد الخروج؟'**
  String get wantToExit;

  /// No description provided for @progressLost.
  ///
  /// In ar, this message translates to:
  /// **'سيضيع تقدمك'**
  String get progressLost;

  /// No description provided for @continueLesson.
  ///
  /// In ar, this message translates to:
  /// **'إكمال'**
  String get continueLesson;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @lessonsCompleteOf.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} درس مكتمل'**
  String lessonsCompleteOf(Object done, Object total);

  /// No description provided for @startFirstLesson.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ أول درس!'**
  String get startFirstLesson;

  /// No description provided for @remainingLessons.
  ///
  /// In ar, this message translates to:
  /// **'واصل التعلم! باقي {count} دروس'**
  String remainingLessons(Object count);

  /// No description provided for @completedAllLessons.
  ///
  /// In ar, this message translates to:
  /// **'أكملت كل الدروس! 🎉'**
  String get completedAllLessons;

  /// No description provided for @questionCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} سؤال'**
  String questionCount(Object count);

  /// No description provided for @test.
  ///
  /// In ar, this message translates to:
  /// **'اختبار'**
  String get test;

  /// No description provided for @completeAllFirst.
  ///
  /// In ar, this message translates to:
  /// **'أكمل كل الدروس أولاً'**
  String get completeAllFirst;

  /// No description provided for @completedLevelTitle.
  ///
  /// In ar, this message translates to:
  /// **'أكملت {title}!'**
  String completedLevelTitle(Object title);

  /// No description provided for @nextLabel.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get nextLabel;

  /// No description provided for @section2.
  ///
  /// In ar, this message translates to:
  /// **'القسم 2'**
  String get section2;

  /// No description provided for @section3.
  ///
  /// In ar, this message translates to:
  /// **'القسم 3'**
  String get section3;

  /// No description provided for @basic.
  ///
  /// In ar, this message translates to:
  /// **'الأساسي'**
  String get basic;

  /// No description provided for @jumpHere.
  ///
  /// In ar, this message translates to:
  /// **'القفز إلى هنا؟'**
  String get jumpHere;

  /// No description provided for @completeCurrentToUnlock.
  ///
  /// In ar, this message translates to:
  /// **'أكمل القسم الحالي للفتح 🔒'**
  String get completeCurrentToUnlock;

  /// No description provided for @completedAllLevelsMsg.
  ///
  /// In ar, this message translates to:
  /// **'أكملت كل المستويات!'**
  String get completedAllLevelsMsg;

  /// No description provided for @completeToBeChamp.
  ///
  /// In ar, this message translates to:
  /// **'أكمل هذا المستوى لتصبح بطل!'**
  String get completeToBeChamp;

  /// No description provided for @learnDailySentences.
  ///
  /// In ar, this message translates to:
  /// **'تعلّم جمل وعبارات للحياة اليومية'**
  String get learnDailySentences;

  /// No description provided for @advancedConversations.
  ///
  /// In ar, this message translates to:
  /// **'محادثات متقدمة وقواعد أكثر'**
  String get advancedConversations;

  /// No description provided for @testOf.
  ///
  /// In ar, this message translates to:
  /// **'اختبار {level}'**
  String testOf(Object level);

  /// No description provided for @readyForChallenge.
  ///
  /// In ar, this message translates to:
  /// **'جاهز للتحدي؟ أنا واثق فيك! 🔥'**
  String get readyForChallenge;

  /// No description provided for @questionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} أسئلة'**
  String questionsLabel(Object count);

  /// No description provided for @needCorrect.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج {count} إجابات صحيحة'**
  String needCorrect(Object count);

  /// No description provided for @xpOnSuccess.
  ///
  /// In ar, this message translates to:
  /// **'+100 XP عند النجاح'**
  String get xpOnSuccess;

  /// No description provided for @openChest.
  ///
  /// In ar, this message translates to:
  /// **'افتح الصندوق! 🗝️'**
  String get openChest;

  /// No description provided for @later.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get later;

  /// No description provided for @nextQuestionArrow.
  ///
  /// In ar, this message translates to:
  /// **'السؤال التالي ➜'**
  String get nextQuestionArrow;

  /// No description provided for @congratulations.
  ///
  /// In ar, this message translates to:
  /// **'مبروك! 🎉'**
  String get congratulations;

  /// No description provided for @passedTestOf.
  ///
  /// In ar, this message translates to:
  /// **'اجتزت اختبار {name}!'**
  String passedTestOf(Object name);

  /// No description provided for @correctAnswersLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجابة صحيحة'**
  String get correctAnswersLabel;

  /// No description provided for @didNotPass.
  ///
  /// In ar, this message translates to:
  /// **'لم تنجح هذه المرة'**
  String get didNotPass;

  /// No description provided for @dontBeSad.
  ///
  /// In ar, this message translates to:
  /// **'لا تحزن! حاول مرة ثانية! 💪'**
  String get dontBeSad;

  /// No description provided for @needToPass.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج {count} للنجاح'**
  String needToPass(Object count);

  /// No description provided for @continueRocket.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة 🚀'**
  String get continueRocket;

  /// No description provided for @backToReview.
  ///
  /// In ar, this message translates to:
  /// **'العودة للمراجعة'**
  String get backToReview;

  /// No description provided for @retakeTest.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الاختبار 🔄'**
  String get retakeTest;

  /// No description provided for @signInApple.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل بحساب Apple'**
  String get signInApple;

  /// No description provided for @signInGoogle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل بحساب قوقل'**
  String get signInGoogle;

  /// No description provided for @signInPhone.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل برقم الجوال'**
  String get signInPhone;

  /// No description provided for @skipLogin.
  ///
  /// In ar, this message translates to:
  /// **'تخطي التسجيل →'**
  String get skipLogin;

  /// No description provided for @loginFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل تسجيل الدخول'**
  String get loginFailed;

  /// No description provided for @enterOtp.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز التحقق'**
  String get enterOtp;

  /// No description provided for @enterPhone.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم جوالك'**
  String get enterPhone;

  /// No description provided for @sentCode.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رمز لرقمك'**
  String get sentCode;

  /// No description provided for @willSendCode.
  ///
  /// In ar, this message translates to:
  /// **'بنرسل لك رمز تحقق'**
  String get willSendCode;

  /// No description provided for @verify.
  ///
  /// In ar, this message translates to:
  /// **'تحقق'**
  String get verify;

  /// No description provided for @sendCode.
  ///
  /// In ar, this message translates to:
  /// **'أرسل الرمز'**
  String get sendCode;

  /// No description provided for @wrongOtp.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق غلط'**
  String get wrongOtp;

  /// No description provided for @connectWithLearners.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع المتعلمين'**
  String get connectWithLearners;

  /// No description provided for @request.
  ///
  /// In ar, this message translates to:
  /// **'طلب'**
  String get request;

  /// No description provided for @messageRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الرسائل'**
  String get messageRequests;

  /// No description provided for @waitingForReply.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار الرد'**
  String get waitingForReply;

  /// No description provided for @conversations.
  ///
  /// In ar, this message translates to:
  /// **'المحادثات'**
  String get conversations;

  /// No description provided for @noMessagesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد رسائل بعد\nادخل غرفة وتعرف على متعلمين!'**
  String get noMessagesYet;

  /// No description provided for @loginToSeeMessages.
  ///
  /// In ar, this message translates to:
  /// **'سجل دخولك عشان تشوف رسائلك'**
  String get loginToSeeMessages;

  /// No description provided for @errorLoadingMessages.
  ///
  /// In ar, this message translates to:
  /// **'خطأ في تحميل الرسائل'**
  String get errorLoadingMessages;

  /// No description provided for @requestAccepted.
  ///
  /// In ar, this message translates to:
  /// **'تم قبول الطلب ✓'**
  String get requestAccepted;

  /// No description provided for @requestRejectedMsg.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الطلب'**
  String get requestRejectedMsg;

  /// No description provided for @waitingForReplyDots.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار الرد...'**
  String get waitingForReplyDots;

  /// No description provided for @skip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get skip;

  /// No description provided for @letsStart.
  ///
  /// In ar, this message translates to:
  /// **'يلا نبدأ! 🚀'**
  String get letsStart;

  /// No description provided for @onboard1Title.
  ///
  /// In ar, this message translates to:
  /// **'تعلّم الإنجليزية'**
  String get onboard1Title;

  /// No description provided for @onboard1Sub.
  ///
  /// In ar, this message translates to:
  /// **'من الكلمات إلى المحادثات، خطوة بخطوة مع صقر!'**
  String get onboard1Sub;

  /// No description provided for @onboard1Falcon.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً! أنا صقر، مرشدك لتعلّم الإنجليزية!'**
  String get onboard1Falcon;

  /// No description provided for @onboard2Title.
  ///
  /// In ar, this message translates to:
  /// **'مسار تعليمي ممتع'**
  String get onboard2Title;

  /// No description provided for @onboard2Sub.
  ///
  /// In ar, this message translates to:
  /// **'اتبع المسار، أكمل الدروس، واجتز الاختبارات لفتح مستويات جديدة!'**
  String get onboard2Sub;

  /// No description provided for @onboard2Falcon.
  ///
  /// In ar, this message translates to:
  /// **'كل درس مغامرة جديدة! يلا!'**
  String get onboard2Falcon;

  /// No description provided for @onboard3Title.
  ///
  /// In ar, this message translates to:
  /// **'اختبارات وتحديات'**
  String get onboard3Title;

  /// No description provided for @onboard3Sub.
  ///
  /// In ar, this message translates to:
  /// **'اختبر مهاراتك في نهاية كل مستوى واحصل على الكأس الذهبية!'**
  String get onboard3Sub;

  /// No description provided for @onboard3Falcon.
  ///
  /// In ar, this message translates to:
  /// **'اجمع النقاط واختبر نفسك! 💪'**
  String get onboard3Falcon;

  /// No description provided for @placementTest.
  ///
  /// In ar, this message translates to:
  /// **'اختبار تحديد المستوى'**
  String get placementTest;

  /// No description provided for @easy.
  ///
  /// In ar, this message translates to:
  /// **'سهل'**
  String get easy;

  /// No description provided for @yourLevelIs.
  ///
  /// In ar, this message translates to:
  /// **'مستواك هو:'**
  String get yourLevelIs;

  /// No description provided for @startFrom.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من {level} 🚀'**
  String startFrom(Object level);

  /// No description provided for @quickTestDesc.
  ///
  /// In ar, this message translates to:
  /// **'5 أسئلة عشوائية • 3 دقائق\nمثالي للمراجعة السريعة!'**
  String get quickTestDesc;

  /// No description provided for @startQuick.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ ⚡'**
  String get startQuick;

  /// No description provided for @nextArrowLeft.
  ///
  /// In ar, this message translates to:
  /// **'التالي ←'**
  String get nextArrowLeft;

  /// No description provided for @whatDoesItMean.
  ///
  /// In ar, this message translates to:
  /// **'وش معنى هالكلمة؟'**
  String get whatDoesItMean;

  /// No description provided for @whatInEnglish.
  ///
  /// In ar, this message translates to:
  /// **'وش الكلمة بالإنجليزي؟'**
  String get whatInEnglish;

  /// No description provided for @completedLessonSuccess.
  ///
  /// In ar, this message translates to:
  /// **'أكملت درس \"{name}\" بنجاح!'**
  String completedLessonSuccess(Object name);

  /// No description provided for @needToReview.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج تراجع الكلمات'**
  String get needToReview;

  /// No description provided for @backToMain.
  ///
  /// In ar, this message translates to:
  /// **'الرجوع للرئيسية 🏠'**
  String get backToMain;

  /// No description provided for @roomOf.
  ///
  /// In ar, this message translates to:
  /// **'غرفة {name}'**
  String roomOf(Object name);

  /// No description provided for @learner.
  ///
  /// In ar, this message translates to:
  /// **'متعلم'**
  String get learner;

  /// No description provided for @a1Beginner.
  ///
  /// In ar, this message translates to:
  /// **'A1 — مبتدئ'**
  String get a1Beginner;

  /// No description provided for @user.
  ///
  /// In ar, this message translates to:
  /// **'مستخدم'**
  String get user;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
