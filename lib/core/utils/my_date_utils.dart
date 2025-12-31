class MyDateUtils {
  static bool checkTime({int start = 6, int end = 12}) {
    final now = DateTime.now().toLocal();

    // ၁။ ပိတ်ရက်ဖြစ်ပါက false ပြန်မည်
    if (now.weekday == DateTime.saturday || now.weekday == DateTime.sunday) {
      return false;
    }
    // ၂။ လက်ရှိအချိန်ကို စက္ကန့်အဖြစ် ပြောင်းလဲခြင်း
    final int current = (now.hour * 3600) + (now.minute * 60) + now.second;
    // int startTime = (start * 3600) + (1 * 60) + 0;
    // int endTime = (end * 3600) + (1 * 60) + 5;
    return current >= start && current <= end;
  }

  static bool checkIfIsMorning({int start = 6, int end = 12}) {
    final now = DateTime.now().toLocal();

    // ၁။ ပိတ်ရက်ဖြစ်ပါက false ပြန်မည်
    if (now.weekday == DateTime.saturday || now.weekday == DateTime.sunday) {
      return false;
    }

    // ၂။ လက်ရှိအချိန်ကို စက္ကန့်အဖြစ် ပြောင်းလဲခြင်း
    final int current = (now.hour * 3600) + (now.minute * 60) + now.second;

    // ၃။ Morning Session: 9:30:00 AM - 12:01:05 PM
    const int morningStart = (6 * 3600) + (1 * 60) + 0;
    const int morningEnd = (12 * 3600) + (1 * 60) + 5;

    // သတ်မှတ်အချိန်အတွင်း ရှိမရှိ စစ်ဆေးခြင်း
    return current >= morningStart && current <= morningEnd;
  }

  static bool checkIfIsEvening() {
    final now = DateTime.now().toLocal();

    // ၂။ လက်ရှိအချိန်ကို စက္ကန့်အဖြစ် ပြောင်းလဲခြင်း
    final int current = (now.hour * 3600) + (now.minute * 60) + now.second;
    // ၃။ Morning Session: 9:30:00 AM - 12:01:05 PM
    const int eveningStart = (12 * 3600) + (1 * 60) + 0;
    const int eveningEnd = (23 * 3600) + (1 * 60) + 5;
    // သတ်မှတ်အချိန်အတွင်း ရှိမရှိ စစ်ဆေးခြင်း
    return current >= eveningStart && current <= eveningEnd;
  }
}
