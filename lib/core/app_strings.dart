import 'package:material_ui/material_ui.dart';

/// Every UI text as [Arabic, English].
const Map<String, List<String>> _strings = {
  'appName': ['أسترو ديلي', 'AstroDaily'],
  'tagline': ['الكون في صورة كل يوم', 'The universe, one picture a day'],
  'welcome': ['أهلاً بعودتك', 'Welcome back'],
  'welcomeBody': ['سماء اليوم في انتظارك.', "Tonight's sky is waiting for you."],
  'join': ['انضم إلى الرحلة', 'Join the journey'],
  'joinBody': ['احفظ الصور والأخبار التي تحبها.', 'Keep the pictures and stories you love.'],
  'emptySaved': ['اضغط القلب على أي صورة، أو العلامة على أي خبر، وستجده هنا.', 'Tap the heart on a picture or the bookmark on an article to keep it here.'],
  'save': ['حفظ', 'Save'],
  'unsave': ['إزالة من المحفوظات', 'Remove from saved'],
  'previousMonth': ['الشهر السابق', 'Previous month'],
  'nextMonth': ['الشهر التالي', 'Next month'],
  'on1t': ['كل يوم سماء مختلفة', 'A new sky every day'],
  'on1b': ['ناسا تختار صورة كل يوم، ومعها حكايتها بقلم عالم فلك.', 'NASA picks one picture a day, and an astronomer tells its story.'],
  'on2t': ['ارجع إلى أي ليلة', 'Go back to any night'],
  'on2b': ['الأرشيف يبدأ من عام 1995. جرّب يوم ميلادك.', 'The archive starts in 1995. Try your birthday.'],
  'on3t': ['تابع كل إطلاق', 'Follow every launch'],
  'on3b': ['أخبار الصواريخ والمهمات ورواد الفضاء في مكان واحد.', 'Rockets, missions and astronauts, all in one place.'],
  'skip': ['تخطي', 'Skip'],
  'next': ['التالي', 'Next'],
  'start': ['هيا ننطلق', 'Lift off'],
  'login': ['تسجيل الدخول', 'Log in'],
  'signup': ['إنشاء حساب', 'Create account'],
  'name': ['الاسم', 'Name'],
  'email': ['البريد الإلكتروني', 'Email'],
  'password': ['كلمة المرور', 'Password'],
  'confirmPassword': ['تأكيد كلمة المرور', 'Confirm password'],
  'forgot': ['نسيت كلمة المرور؟', 'Forgot password?'],
  'google': ['الدخول بحساب Google', 'Continue with Google'],
  'noAccount': ['جديد هنا؟ أنشئ حساباً', 'New here? Create an account'],
  'resetSent': ['أرسلنا رابط تغيير كلمة المرور إلى بريدك.', 'Check your email for the reset link.'],
  'verifyTitle': ['بقيت خطوة واحدة', 'One last step'],
  'verifyBody': ['أرسلنا رابط تفعيل إلى بريدك. افتحه ثم ارجع واضغط الزر.', 'We sent a link to your email. Open it, then come back and tap the button.'],
  'check': ['فعّلت بريدي', 'I verified my email'],
  'resend': ['أرسل الرابط مرة أخرى', 'Send the link again'],
  'notVerified': ['لم يتم تفعيل البريد بعد.', 'Your email is not verified yet.'],
  'sent': ['تم الإرسال', 'Sent'],
  'logout': ['تسجيل الخروج', 'Log out'],
  'vRequired': ['هذا الحقل مطلوب', 'This field is required'],
  'vEmail': ['بريد غير صحيح', 'Invalid email'],
  'vPassword': ['6 أحرف على الأقل', 'At least 6 characters'],
  'vMatch': ['كلمتا المرور غير متطابقتين', 'Passwords do not match'],
  'today': ['اليوم', 'Today'],
  'archive': ['الأرشيف', 'Archive'],
  'news': ['الأخبار', 'News'],
  'saved': ['المحفوظات', 'Saved'],
  'settings': ['الإعدادات', 'Settings'],
  'explanation': ['حكاية الصورة', 'The story'],
  'readMore': ['اقرأ الحكاية', 'Read the story'],
  'hd': ['شاهدها بأعلى جودة', 'See it in HD'],
  'video': ['شاهد الفيديو', 'Watch video'],
  'pickDate': ['اختر تاريخاً', 'Pick a date'],
  'month': ['الشهر', 'Month'],
  'favorites': ['الصور', 'Pictures'],
  'savedArticles': ['المقالات', 'Articles'],
  'articleDetails': ['الخبر', 'Article'],
  'openSource': ['افتح المصدر', 'Open the source'],
  'loadMore': ['أخبار أكثر', 'Show more'],
  'empty': ['لا يوجد شيء هنا بعد', 'Nothing here yet'],
  'retry': ['إعادة المحاولة', 'Retry'],
  'offline': ['أنت بلا اتصال. هذه آخر نسخة محفوظة.', 'You are offline. This is the last saved copy.'],
  'errNetwork': ['لا يوجد اتصال بالإنترنت. تأكد من الشبكة وحاول مرة أخرى.', 'No internet connection. Check your network and try again.'],
  'errServer': ['الخدمة لا ترد الآن. حاول بعد قليل.', 'The service is not answering. Try again in a moment.'],
  'errGeneric': ['حدث خطأ. حاول مرة أخرى.', 'Something went wrong. Try again.'],
  'errCredentials': ['البريد أو كلمة المرور غير صحيحة', 'Wrong email or password'],
  'errEmailUsed': ['البريد مستخدم بالفعل', 'This email is already in use'],
  'errWeak': ['كلمة المرور ضعيفة', 'Password is too weak'],
  'errTooMany': ['محاولات كثيرة، انتظر قليلاً', 'Too many attempts, wait a bit'],
  'language': ['اللغة', 'Language'],
  'theme': ['المظهر', 'Theme'],
  'system': ['النظام', 'System'],
  'light': ['فاتح', 'Light'],
  'dark': ['داكن', 'Dark'],
  'notifications': ['ذكّرني بصورة اليوم', 'Remind me about the daily picture'],
  'imageQuality': ['جودة الصور', 'Image quality'],
  'qualityHigh': ['عالية', 'High'],
  'qualitySaver': ['توفير البيانات', 'Data saver'],
  'errVideo': ['تعذر تشغيل الفيديو هنا', 'This video cannot be played here'],
  'about': ['عن التطبيق', 'About'],
  'credits': ['الصور من NASA APOD. الأخبار من Spaceflight News API.', 'Pictures by NASA APOD. News by Spaceflight News API.'],
};

extension Tr on BuildContext {
  String tr(String key) {
    final isArabic = Localizations.localeOf(this).languageCode == 'ar';
    return _strings[key]?[isArabic ? 0 : 1] ?? key;
  }

  /// Turns 2026-12-26 into a readable date in the current language.
  String niceDate(String isoDate) {
    final date = DateTime.tryParse(isoDate);
    return date == null ? isoDate : MaterialLocalizations.of(this).formatFullDate(date);
  }

  /// Day of the month, with Arabic digits when the app is in Arabic.
  String dayNumber(int day) => Localizations.localeOf(this).languageCode == 'ar'
      ? String.fromCharCodes('$day'.codeUnits.map((c) => c - 0x30 + 0x660))
      : '$day';
}
