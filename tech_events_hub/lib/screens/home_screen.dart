import 'package:flutter/material.dart';
import 'event_list_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _pages = [
    EventListScreen(),
    Center(child: Text("Màn hình cá nhân (Đang cập nhật)")),
    Center(child: Text("Cài đặt (Đang cập nhật)")),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Tech-Events Hub"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: IndexedStack( // Giữ trạng thái của trang khi chuyển tab
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.blueAccent,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.event), label: "Sự kiện"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Cá nhân"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Cài đặt"),
        ],
      ),
    );
  }
}