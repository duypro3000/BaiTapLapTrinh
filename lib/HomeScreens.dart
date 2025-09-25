import 'package:flutter/material.dart';
import 'temperature_screen.dart';
import 'unit_converter_screen.dart';
import 'personal_screen.dart';
import 'translate_screen.dart';
import 'group_info_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final  List<Widget> _widgetOptions = <Widget>[
    TemperatureConverterScreen(),
    UnitConverterScreen(),
    PersonalScreen(),
    TranslateScreen(),
    GroupInfoScreen(),
  ];

  void _onItemTapped(int index) {// hàm chuyển đổi giữa các tab
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ứng dụng chuyển đổi'),
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.thermostat), label: 'Nhiệt độ'),
          BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'Đơn vị'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Cá nhân'),
          BottomNavigationBarItem(icon: Icon(Icons.translate), label: 'Dịch'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Nhóm'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        onTap: _onItemTapped,
      ),
    );
  }
}