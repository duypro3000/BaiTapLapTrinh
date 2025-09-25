import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

class PersonalScreen extends StatefulWidget {
  const PersonalScreen({super.key});

  @override
  State<PersonalScreen> createState() => _PersonalScreenState();
}

class _PersonalScreenState extends State<PersonalScreen> {
  final TextEditingController _phoneController = TextEditingController(text: '0123456789');
  final TextEditingController _timeController = TextEditingController();
  late final stt.SpeechToText _speech;
  late final FlutterTts _tts;
  bool _isListening = false;
  String _lastHeard = '';

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _tts = FlutterTts();
    _initTts();
    _requestMicrophonePermission();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('vi-VN');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
  }

  Future<void> _requestMicrophonePermission() async {
    final bool granted = await _speech.hasPermission;
    print('Quyền micro: $granted');
    if (!granted) {
      final bool available = await _speech.initialize(onError: (e) {
        print('Lỗi khởi tạo speech_to_text: ${e.errorMsg}');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi mic: ${e.errorMsg}'),
            action: SnackBarAction(
              label: 'Mở Cài đặt',
              onPressed: () async {
                const AndroidIntent intent = AndroidIntent(
                  action: 'android.settings.APPLICATION_SETTINGS',
                );
                await intent.launch();
              },
            ),
          ),
        );
      });
      if (!available) {
        print('Speech recognition không khả dụng trên thiết bị');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Không có quyền Micro. Vui lòng cấp quyền trong Cài đặt.'),
            action: SnackBarAction(
              label: 'Mở Cài đặt',
              onPressed: () async {
                const AndroidIntent intent = AndroidIntent(
                  action: 'android.settings.APPLICATION_SETTINGS',
                );
                await intent.launch();
              },
            ),
          ),
        );
      }
    }
  }

  Future<void> _callPhoneNumber() async {
    final String phone = _phoneController.text.trim();
    final Uri uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không thể gọi số này')));
    }
  }

  Future<void> _openYouTubeApp() async {
    try {
      const AndroidIntent intent = AndroidIntent(
        action: 'action_view',
        data: 'vnd.youtube:',
      );
      await intent.launch();
    } catch (_) {
      final Uri url = Uri.parse('https://www.youtube.com');
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    }
  }

  Future<void> _toggleListenAndSetAlarm() async {
    if (!_isListening) {
      print('Bắt đầu khởi tạo speech_to_text');
      final bool available = await _speech.initialize(
        onStatus: (String s) {
          print('Trạng thái mic: $s');
        },
        onError: (e) {
          print('Lỗi speech_to_text: ${e.errorMsg}');
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi mic: ${e.errorMsg}'),
              action: SnackBarAction(
                label: 'Mở Cài đặt',
                onPressed: () async {
                  const AndroidIntent intent = AndroidIntent(
                    action: 'android.settings.APPLICATION_SETTINGS',
                  );
                  await intent.launch();
                },
              ),
            ),
          );
        },
      );
      if (!available) {
        print('Speech recognition không khả dụng');
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Speech recognition không khả dụng trên thiết bị.'),
            action: SnackBarAction(
              label: 'Mở Cài đặt',
              onPressed: () async {
                const AndroidIntent intent = AndroidIntent(
                  action: 'android.settings.APPLICATION_SETTINGS',
                );
                await intent.launch();
              },
            ),
          ),
        );
        return;
      }
      final bool granted = await _speech.hasPermission;
      print('Quyền micro sau khởi tạo: $granted');
      if (!granted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Không có quyền Micro. Vui lòng cấp quyền trong Cài đặt.'),
            action: SnackBarAction(
              label: 'Mở Cài đặt',
              onPressed: () async {
                const AndroidIntent intent = AndroidIntent(
                  action: 'android.settings.APPLICATION_SETTINGS',
                );
                await intent.launch();
              },
            ),
          ),
        );
        return;
      }
      setState(() => _isListening = true);
      final String localeId = await _bestLocaleId(targetLangCode: 'vi');
      print('Ngôn ngữ được chọn: $localeId');
      print('Bắt đầu lắng nghe');
      _speech.listen(
        localeId: localeId,
        onResult: (result) async {
          setState(() {
            _lastHeard = result.recognizedWords;
            print('Nhận diện giọng nói: $_lastHeard');
          });
        },
      );
    } else {
      print('Dừng lắng nghe');
      await _speech.stop();
      setState(() => _isListening = false);
      final TimeOfDay? time = _parseVietnameseTime(_lastHeard);
      if (time == null) {
        if (!mounted) return;
        await _tts.speak(
            'Không hiểu thời gian bạn nói. Vui lòng thử lại, ví dụ: "bảy giờ sáng", "mười lăm giờ ba mươi phút", hoặc "mười giờ kém mười lăm".');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Không hiểu thời gian: "$_lastHeard". Thử lại, ví dụ: "7 giờ sáng", "15:30", hoặc "10 giờ kém 15".'),
            duration: const Duration(seconds: 5),
          ),
        );
        return;
      }
      await _tts.speak('Báo thức được đặt lúc ${time.hour} giờ ${time.minute} phút');
      await _setAlarm(time);
    }
  }

  Future<String> _bestLocaleId({required String targetLangCode}) async {
    try {
      final List<stt.LocaleName> locales = await _speech.locales();
      print('Danh sách ngôn ngữ khả dụng: ${locales.map((l) => l.localeId).toList()}');
      if (locales.isEmpty) {
        print('Không tìm thấy ngôn ngữ nào trên thiết bị');
        return 'vi_VN';
      }
      final stt.LocaleName pick = locales.firstWhere(
            (ln) => ln.localeId.toLowerCase().startsWith('vi'),
        orElse: () => locales.firstWhere(
              (ln) => ln.localeId.toLowerCase().startsWith('en'),
          orElse: () => stt.LocaleName('vi_VN', 'Tiếng Việt'),
        ),
      );
      print('Ngôn ngữ được chọn: ${pick.localeId}');
      return pick.localeId;
    } catch (e) {
      print('Lỗi khi lấy ngôn ngữ: $e');
      return 'vi_VN';
    }
  }

  TimeOfDay? _parseVietnameseTime(String text) {
    String lower = text.toLowerCase().replaceAll('.', ':').trim();
    int sign = 1;
    if (lower.contains('kém') || lower.contains('trừ')) sign = -1;
    bool plusHalf = lower.contains('rưỡi') || lower.contains('nửa');
    bool isPM = lower.contains('chiều') || lower.contains('tối') || lower.contains('pm') || lower.contains('trưa');
    bool isAM = lower.contains('sáng') || lower.contains('am');

    // Thay thế các từ tiếng Việt
    lower = lower.replaceAll(RegExp(r'\bgiờ\b'), 'g');
    lower = lower.replaceAll(RegExp(r'\bphút\b'), 'p');
    lower = lower.replaceAll(RegExp(r'\btrưa\b'), '');

    // Xử lý các số từ "một" đến "mười chín" và các số lớn hơn
    final numberMap = {
      'một': '1',
      'hai': '2',
      'ba': '3',
      'bốn': '4',
      'năm': '5',
      'sáu': '6',
      'bảy': '7',
      'tám': '8',
      'chín': '9',
      'mười': '10',
      'mười một': '11',
      'mười hai': '12',
      'mười ba': '13',
      'mười bốn': '14',
      'mười lăm': '15',
      'mười sáu': '16',
      'mười bảy': '17',
      'mười tám': '18',
      'mười chín': '19',
      'chục': '10',
      'lăm': '5',
      'hai mươi': '20',
      'ba mươi': '30',
      'bốn mươi': '40',
      'năm mươi': '50',
    };
    for (var entry in numberMap.entries) {
      lower = lower.replaceAll(RegExp(r'\b' + entry.key + r'\b'), entry.value);
    }

    // Regex cho các định dạng thời gian
    final RegExp hhGioMm = RegExp(r'\b(\d{1,2})\s*g\s*(\d{1,2})?\s*p?\b');
    final RegExp hhColonMm = RegExp(r'\b(\d{1,2}):(\d{1,2})\b');
    final RegExp onlyHour = RegExp(r'\b(\d{1,2})\s*g?\b');

    RegExpMatch? m = hhGioMm.firstMatch(lower) ?? hhColonMm.firstMatch(lower);
    if (m != null) {
      int h = int.tryParse(m.group(1) ?? '0') ?? 0;
      int mm = int.tryParse(m.group(2) ?? '0') ?? 0;
      if (plusHalf) mm = 30;
      if (sign < 0 && mm > 0) {
        h = (h - 1 + 24) % 24;
        mm = 60 - mm;
      }
      if (isPM && h <= 12) h = (h % 12) + 12;
      if (isAM && h == 12) h = 0;
      if (h >= 0 && h <= 23 && mm >= 0 && mm <= 59) return TimeOfDay(hour: h, minute: mm);
    }

    m = onlyHour.firstMatch(lower);
    if (m != null) {
      int h = int.tryParse(m.group(1) ?? '0') ?? 0;
      if (isPM && h <= 12) h = (h % 12) + 12;
      if (isAM && h == 12) h = 0;
      if (h >= 0 && h <= 23) return TimeOfDay(hour: h, minute: plusHalf ? 30 : 0);
    }

    return null;
  }

  Future<void> _setAlarm(TimeOfDay time) async {
    final AndroidIntent intent = AndroidIntent(
      action: 'android.intent.action.SET_ALARM',
      arguments: <String, dynamic>{
        'android.intent.extra.alarm.HOUR': time.hour,
        'android.intent.extra.alarm.MINUTES': time.minute,
        'android.intent.extra.alarm.MESSAGE': 'Báo thức từ app',
        'android.intent.extra.alarm.SKIP_UI': false,
      },
    );
    try {
      await intent.launch();
      await _tts.speak('Đã đặt báo thức lúc ${time.hour} giờ ${time.minute} phút');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không thể đặt báo thức')));
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _phoneController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Cá nhân', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Số điện thoại',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _callPhoneNumber,
                  icon: const Icon(Icons.call),
                  label: const Text('Gọi điện'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _openYouTubeApp,
                  icon: const Icon(Icons.ondemand_video),
                  label: const Text('Mở YouTube'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Đặt báo thức bằng giọng nói', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _toggleListenAndSetAlarm,
                  icon: Icon(_isListening ? Icons.mic_off : Icons.mic),
                  label: Text(_isListening ? 'Dừng và đặt báo thức' : 'Nói giờ báo thức'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _timeController,
            decoration: const InputDecoration(
              labelText: 'Nhập thời gian (ví dụ: 7 giờ sáng)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () async {
              final TimeOfDay? time = _parseVietnameseTime(_timeController.text);
              if (time == null) {
                await _tts.speak(
                    'Không hiểu thời gian bạn nhập. Vui lòng thử lại, ví dụ: "bảy giờ sáng", "mười lăm giờ ba mươi phút".');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Không hiểu thời gian: "${_timeController.text}". Thử lại, ví dụ: "7 giờ sáng", "15:30".'),
                    duration: const Duration(seconds: 5),
                  ),
                );
                return;
              }
              await _tts.speak('Báo thức được đặt lúc ${time.hour} giờ ${time.minute} phút');
              await _setAlarm(time);
            },
            child: const Text('Đặt báo thức từ văn bản'),
          ),
          if (_lastHeard.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text('Bạn nói: $_lastHeard', style: const TextStyle(color: Colors.grey)),
          ],
        ],
      ),
    );
  }
}