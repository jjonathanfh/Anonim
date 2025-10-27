// lib/home_page.dart
import 'package:flutter/material.dart';
import 'package:lowongan_pekerjaan/pages/favorites_page.dart';
import 'package:lowongan_pekerjaan/pages/job_list_page.dart';
import 'package:lowongan_pekerjaan/pages/live_feed_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // Daftar halaman/tab sesuai progress Anda
  static final List<Widget> _pages = <Widget>[
    const LiveFeedPage(), // Progress 1: Stream
    const JobListPage(), // Progress 3: API
    const FavoritesPage(), // Progress 2: SQFlite
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: _pages.elementAt(_selectedIndex)),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.stream),
            label: 'Live Feed', // Progress 1
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Cari Lowongan', // Progress 3
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorit', // Progress 2
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blueAccent,
        onTap: _onItemTapped,
      ),
    );
  }
}
