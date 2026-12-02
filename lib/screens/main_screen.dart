import 'package:flutter/material.dart';
import 'package:flutter_wisata_candi_2627_51/screens/favorite_screen.dart';
import 'package:flutter_wisata_candi_2627_51/screens/home_screen.dart';
import 'package:flutter_wisata_candi_2627_51/screens/profile_screen.dart';
import 'package:flutter_wisata_candi_2627_51/screens/search_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  //Todo 1 Variabel
  int _currentindex = 0;
  final List<Widget> _children = [
    HomeScreen(),
    SearchScreen(),
    FavoriteScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //Todo 2
      body: _children[_currentindex],
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(canvasColor: Colors.deepPurple[50]),

        child: BottomNavigationBar(
          currentIndex: _currentindex,
          onTap: (value) {
            setState(() {
              _currentindex = value;
            });
          },
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home, color: Colors.deepPurple),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search, color: Colors.deepPurple),
              label: "Search",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite, color: Colors.deepPurple),
              label: "Favorite",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person, color: Colors.deepPurple),
              label: "Person",
            ),
          ],
          selectedItemColor: Colors.deepPurple,
          unselectedItemColor: Colors.deepPurple[100],
          showUnselectedLabels: true,
        ),
      ),
      //Todo 3

      //Todo 4
    );
  }
}
