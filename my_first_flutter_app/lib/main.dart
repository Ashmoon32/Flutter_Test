import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() =>
    runApp(MaterialApp(home: BookList(), debugShowCheckedModeBanner: false));

class BookList extends StatefulWidget {
  @override
  _BookListState createState() => _BookListState();
}

class _BookListState extends State<BookList> {
  List books = [];

  static const String baseUrl = "http://192.168.100.27/book_api";

  final titleController = TextEditingController();
  final authorController = TextEditingController();

  final Map<String, String> customHeaders = {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };

  // 1. READ
  Future getBooks() async {
    try {
      var response = await http.get(Uri.parse('$baseUrl/get.php'));
      if (response.statusCode == 200) {
        setState(() {
          books = json.decode(response.body);
        });
      }
    } catch (e) {
      print("GET ERROR: $e");
    }
  }

  // 2. CREATE
  Future addBook(String title, String author) async {
    try {
      var response = await http.post(
        Uri.parse('$baseUrl/add.php'),
        headers: customHeaders,
        body: jsonEncode({'title': title, 'author': author}),
      );
      print("Add Response: ${response.body}");
      getBooks();
    } catch (e) {
      print("ADD ERROR: $e");
    }
  }

  // 3. UPDATE
  Future updateBook(int id, String title, String author) async {
    try {
      var response = await http.post(
        Uri.parse('$baseUrl/update.php'),
        headers: customHeaders,
        body: jsonEncode({'id': id, 'title': title, 'author': author}),
      );
      print("Update Response: ${response.body}");
      getBooks();
    } catch (e) {
      print("UPDATE ERROR: $e");
    }
  }

  // 4. DELETE
  Future deleteBook(int id) async {
    try {
      var response = await http.post(
        Uri.parse('$baseUrl/delete.php'),
        headers: customHeaders,
        body: jsonEncode({'id': id}),
      );
      print("Delete Response: ${response.body}");
      getBooks();
    } catch (e) {
      print("DELETE ERROR: $e");
    }
  }

  void showBookDialog(int? id, String? currentTitle, String? currentAuthor) {
    titleController.text = currentTitle ?? "";
    authorController.text = currentAuthor ?? "";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(id == null ? "Add Book" : "Edit Book"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: authorController,
              decoration: InputDecoration(labelText: "Author"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (id == null) {
                addBook(titleController.text, authorController.text);
              } else {
                updateBook(id, titleController.text, authorController.text);
              }
              Navigator.pop(context);
            },
            child: Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    getBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Book Tracker (Full CRUD)")),
      body: books.isEmpty
          ? Center(child: Text("No data or connecting..."))
          : ListView.builder(
              itemCount: books.length,
              itemBuilder: (context, index) {
                final book = books[index];
                return ListTile(
                  title: Text(book['title'] ?? ""),
                  subtitle: Text(book['author'] ?? ""),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => showBookDialog(
                          int.parse(book['id'].toString()),
                          book['title'],
                          book['author'],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () =>
                            deleteBook(int.parse(book['id'].toString())),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showBookDialog(null, null, null),
        child: Icon(Icons.add),
      ),
    );
  }
}
