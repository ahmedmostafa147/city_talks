String formatMessageTime(DateTime messageTime) {
  final DateTime now = DateTime.now();
  final Duration difference = now.difference(messageTime);

  // اليوم نفسه
  if (isSameDay(messageTime, now)) {
    return formatTime(messageTime); // الوقت بتنسيق ساعة:دقيقة
  }

  // البارحة
  if (isYesterday(messageTime, now)) {
    return "الأمس";
  }

  // خلال الأسبوع الحالي
  if (difference.inDays < 7) {
    return getWeekDay(messageTime); // اسم اليوم في الأسبوع
  }

  // هذا العام
  if (messageTime.year == now.year) {
    return formatDateWithoutYear(messageTime); // التنسيق: يوم/شهر
  }

  // السنوات السابقة
  return formatFullDate(messageTime); // التنسيق: يوم/شهر/سنة
}

// دالة للتحقق من أن التاريخين في نفس اليوم
bool isSameDay(DateTime date1, DateTime date2) {
  return date1.day == date2.day &&
      date1.month == date2.month &&
      date1.year == date2.year;
}

// دالة للتحقق من أن التاريخ هو البارحة
bool isYesterday(DateTime date, DateTime now) {
  final DateTime yesterday = now.subtract(const Duration(days: 1));
  return date.day == yesterday.day &&
      date.month == yesterday.month &&
      date.year == yesterday.year;
}

// دالة لتنسيق الوقت (ساعة:دقيقة)
String formatTime(DateTime date) {
  return "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
}

// دالة للحصول على اسم اليوم في الأسبوع
String getWeekDay(DateTime date) {
  const List<String> weekDays = [
    "الإثنين",
    "الثلاثاء",
    "الأربعاء",
    "الخميس",
    "الجمعة",
    "السبت",
    "الأحد"
  ];
  return weekDays[date.weekday - 1];
}

// دالة لتنسيق التاريخ بدون سنة (يوم/شهر)
String formatDateWithoutYear(DateTime date) {
  return "${date.day}/${date.month}";
}

// دالة لتنسيق التاريخ الكامل (يوم/شهر/سنة)
String formatFullDate(DateTime date) {
  return "${date.day}/${date.month}/${date.year}";
}

String createChatId(String currentUserUid, String receiverUid) {
  List<String> sortedUids = [currentUserUid, receiverUid]..sort();
  return "${sortedUids[0]}_${sortedUids[1]}";
}
