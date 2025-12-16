import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'category.dart';
import 'login_page.dart';
import 'models/class_TodoItem.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String username = "";
  String email = "";
  String? profileImageBase64;
  String searchQuery = "";
  final TextEditingController searchController = TextEditingController();


  Map<String, String> categoryKeys = {
    "personal": "todos_personal",
    "work": "todos_work",
    "shopping": "todos_shopping",
    "planned": "todos_planned",
  };

  List<Map<String, dynamic>> getCategoryList() {
    return [
      {
        "name": "Today",
        "icon": Icons.calendar_today,
        "color": Colors.blue,
        "count": todayCount,
      },
      {
        "name": "Planned",
        "icon": Icons.timeline,
        "color": Colors.orange,
        "count": plannedCount,
      },
      {
        "name": "Personal",
        "icon": Icons.person,
        "color": Colors.green,
        "count": personalCount,
      },
      {
        "name": "Work",
        "icon": Icons.work,
        "color": Colors.purple,
        "count": workCount,
      },
      {
        "name": "Shopping",
        "icon": Icons.shopping_bag,
        "color": Colors.red,
        "count": shoppingCount,
      },
    ];
  }


  /// INFO: HITUNG TODAY
  Future<int> countToday() async {
    final prefs = await SharedPreferences.getInstance();

    final allKeys = [
      "todos_personal",
      "todos_work",
      "todos_shopping",
      "todos_planned",
    ];

    String today = DateFormat('dd-MM-yyyy').format(DateTime.now());
    int count = 0;

    for (var key in allKeys) {
      final list = prefs.getStringList(key) ?? [];

      final todos = list
          .map((item) => Todo.fromMap(jsonDecode(item)))
          .where((t) => (t.tanggal ?? "") == today)
          .toList();

      count += todos.length;
    }

    return count;
  }

  /// INFO: HITUNG JUMLAH PER CATEGORY
  Future<int> countCategory(String name) async {
    final prefs = await SharedPreferences.getInstance();
    final key = "todos_${name.toLowerCase()}";
    final list = prefs.getStringList(key) ?? [];
    return list.length;
  }

  /// INFO: LOAD USER
  Future<void> loadUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString("activeUsername") ?? "User";
      email = prefs.getString("activeEmail") ?? "-";
      profileImageBase64 = prefs.getString("profileImage");
    });
  }

  /// INFO: PILIH FOTO PROFIL
  Future<void> pickProfileImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      File img = File(picked.path);
      List<int> bytes = await img.readAsBytes();
      String base64Img = base64Encode(bytes);

      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString("profileImage", base64Img);

      setState(() {
        profileImageBase64 = base64Img;
      });
    }
  }

  int todayCount = 0;
  int personalCount = 0;
  int workCount = 0;
  int shoppingCount = 0;
  int plannedCount = 0;

  @override
  void initState() {
    super.initState();
    loadUser();
    loadCounts();
  }

  Future<void> loadCounts() async {
    todayCount = await countToday();
    personalCount = await countCategory("personal");
    workCount = await countCategory("work");
    shoppingCount = await countCategory("shopping");
    plannedCount = await countCategory("planned");

    setState(() {});
  }

  Widget categoryCard(String name, IconData icon, Color color, int count) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryPage(categoryName: name),
          ),
        ).then((_) => loadCounts());
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        height: 85,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.3),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 18,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            )
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: const Color(0xFFFFD93D),
          elevation: 0,
          automaticallyImplyLeading: false,
          title: const Text(
            "To-Do List",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              onPressed: () async {
                SharedPreferences prefs =
                await SharedPreferences.getInstance();

                await prefs.setBool("isLogin", false);
                await prefs.remove("activeUsername");
                await prefs.remove("activeEmail");

                if (!mounted) return;

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
            )
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PROFILE
                Row(
                  children: [
                    GestureDetector(
                      onTap: pickProfileImage,
                      child: CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.grey.shade300,
                        backgroundImage: (profileImageBase64 != null)
                            ? MemoryImage(base64Decode(profileImageBase64!))
                            : null,
                        child: (profileImageBase64 == null)
                            ? const Icon(Icons.person,
                            size: 35, color: Colors.white)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Hello $username",
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          email,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: "Search categories...",
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.toLowerCase();
                    });
                  },
                ),

                const SizedBox(height: 20),

                const Text(
                  "Categories",
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 18),

                Expanded(
                  child: ListView(
                    children: getCategoryList()
                        .where((cat) => cat["name"].toLowerCase().contains(searchQuery))
                        .map((cat) {
                      return Column(
                        children: [
                          categoryCard(
                            cat["name"],
                            cat["icon"],
                            cat["color"],
                            cat["count"],
                          ),
                          const SizedBox(height: 14),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
