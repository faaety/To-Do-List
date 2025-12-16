import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'models/class_TodoItem.dart';
import 'task_detail_page.dart';
import 'package:intl/intl.dart';

class CategoryPage extends StatefulWidget {
  final String categoryName;

  const CategoryPage({
    super.key,
    required this.categoryName,
  });

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  List<Todo> categoryTodos = [];
  File? profileImage;

  @override
  void initState() {
    super.initState();
    loadCategoryData();
    loadProfileImage();
  }


  Future<void> loadCategoryData() async {
    final prefs = await SharedPreferences.getInstance();
    String today = DateFormat('dd-MM-yyyy').format(DateTime.now());


    if (widget.categoryName.toLowerCase() == "today") {
      final allKeys = [
        "todos_personal",
        "todos_work",
        "todos_shopping",
        "todos_planned",
      ];

      List<Todo> all = [];

      for (var key in allKeys) {
        final rawList = prefs.getStringList(key) ?? [];

        all.addAll(
          rawList
              .map((e) => Todo.fromMap(jsonDecode(e)))
              .where((t) => (t.tanggal ?? "") == today)
              .toList(),
        );
      }

      setState(() => categoryTodos = all);
      return;
    }


    String key = "todos_${widget.categoryName.toLowerCase()}";
    List<String>? jsonList = prefs.getStringList(key);

    if (jsonList != null) {
      categoryTodos =
          jsonList.map((item) => Todo.fromMap(jsonDecode(item))).toList();
    }

    setState(() {});
  }


  Future<void> saveCategoryData() async {
    final prefs = await SharedPreferences.getInstance();

    // Hari "Today" TIDAK PUNYA KEY → tidak disave
    if (widget.categoryName.toLowerCase() == "today") return;

    String key = "todos_${widget.categoryName.toLowerCase()}";
    List<String> jsonList =
    categoryTodos.map((t) => jsonEncode(t.toMap())).toList();

    await prefs.setStringList(key, jsonList);
    setState(() {});
  }


  Future<void> loadProfileImage() async {
    if (widget.categoryName != "Personal") return;

    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString("personal_profile");

    if (path != null && path.isNotEmpty) {
      setState(() => profileImage = File(path));
    }
  }

  Future<void> pickImage() async {
    if (widget.categoryName != "Personal") return;

    final picker = ImagePicker();
    final XFile? file =
    await picker.pickImage(source: ImageSource.gallery);

    if (file != null) {
      profileImage = File(file.path);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("personal_profile", file.path);
      setState(() {});
    }
  }


  void showWarning(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Peringatan"),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }


  void showDeleteConfirm(Todo todo) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Task?"),
        content: Text("Yakin ingin menghapus \"${todo.title}\"?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteTodo(todo);
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }


  void deleteTodo(Todo todo) async {
    categoryTodos.removeWhere((t) => t.id == todo.id);

    await saveCategoryData();
    setState(() {});
  }


  void openTaskSheet({required bool isEdit, Todo? todo}) {
    final titleController =
    TextEditingController(text: isEdit ? todo!.title : "");
    final noteController =
    TextEditingController(text: isEdit ? (todo!.note ?? "") : "");
    String? selectedDate = isEdit ? todo!.tanggal : null;
    String priority = isEdit ? (todo!.priority ?? "Low") : "Low";

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: SingleChildScrollView(
            child: Column(
              children: [
                Text(
                  isEdit ? "Edit Task" : "Add Task",
                  style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                // TITLE
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: "Task Name",
                  ),
                ),
                const SizedBox(height: 10),

                // DATE PICKER
                GestureDetector(
                  onTap: () async {
                    DateTime? d = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2030),
                    );

                    if (d != null) {
                      selectedDate =
                          DateFormat('dd-MM-yyyy').format(d);
                      setState(() {});
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10)),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today),
                        const SizedBox(width: 10),
                        Text(selectedDate ?? "Pick Date"),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // PRIORITY
                DropdownButtonFormField(
                  value: priority,
                  decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: "Priority"),
                  items: const [
                    DropdownMenuItem(value: "Low", child: Text("Low")),
                    DropdownMenuItem(value: "Medium", child: Text("Medium")),
                    DropdownMenuItem(value: "High", child: Text("High")),
                  ],
                  onChanged: (v) => priority = v!,
                ),
                const SizedBox(height: 10),

                // NOTE
                TextField(
                  controller: noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                      border: OutlineInputBorder(), labelText: "Note"),
                ),

                const SizedBox(height: 20),

                // BUTTON
                ElevatedButton(
                  onPressed: () async {
                    if (titleController.text.isEmpty) {
                      showWarning("Nama task tidak boleh kosong.");
                      return;
                    }
                    if (selectedDate == null) {
                      showWarning("Tanggal harus dipilih.");
                      return;
                    }

                    if (isEdit) {
                      todo!.title = titleController.text;
                      todo.tanggal = selectedDate;
                      todo.priority = priority;
                      todo.note = noteController.text;
                    } else {
                      categoryTodos.add(Todo(
                        id: DateTime.now().millisecondsSinceEpoch,
                        title: titleController.text,
                        tanggal: selectedDate,
                        category: widget.categoryName,
                        priority: priority,
                        note: noteController.text,
                      ));
                    }

                    await saveCategoryData();
                    Navigator.pop(context);
                  },
                  child: Text(isEdit ? "Save Changes" : "Add Task"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, categoryTodos),
        ),
        actions: [
          if (widget.categoryName == "Personal")
            IconButton(
              icon: const Icon(Icons.camera_alt),
              onPressed: pickImage,
            ),
        ],
      ),

      floatingActionButton:
      widget.categoryName.toLowerCase() == "today"
          ? null
          : FloatingActionButton(
        onPressed: () => openTaskSheet(isEdit: false),
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          if (widget.categoryName == "Personal")
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: CircleAvatar(
                  radius: 55,
                  backgroundImage:
                  profileImage != null ? FileImage(profileImage!) : null,
                  child: profileImage == null
                      ? const Icon(Icons.person, size: 55)
                      : null,
                ),
              ),
            ),

          Expanded(
            child: categoryTodos.isEmpty
                ? const Center(child: Text("No tasks in this category"))
                : ListView.builder(
              itemCount: categoryTodos.length,
              itemBuilder: (_, i) {
                final item = categoryTodos[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TaskDetailPage(todo: item),
                        ),
                      );
                    },
                    leading: Checkbox(
                      value: item.isDone,
                      onChanged: (v) async {
                        item.isDone = v ?? false;
                        await saveCategoryData();
                        setState(() {});
                      },
                    ),
                    title: Text(
                      item.title,
                      style: TextStyle(
                        decoration: item.isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                        "Tanggal: ${item.tanggal} | Priority: ${item.priority}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.categoryName.toLowerCase() != "today")
                          IconButton(
                            icon: const Icon(Icons.edit,
                                color: Colors.blue),
                            onPressed: () =>
                                openTaskSheet(isEdit: true, todo: item),
                          ),
                        if (widget.categoryName.toLowerCase() != "today")
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red),
                            onPressed: () => showDeleteConfirm(item),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
