import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../services/book_service.dart';
import '../models/book_model.dart';
import 'login_screen.dart';
import 'statistics_screen.dart'; 
import 'settings_screen.dart';   

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final BookService _bookService = BookService();
  final Color _primaryColor = const Color(0xFF16439C);

  List<Book> _allBooks = [];
  List<Book> _filteredBooks = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _currentGenre = 'all';

  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _yearController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedGenre = 'Fiction';
  String? _base64Cover;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    setState(() => _isLoading = true);
    try {
      _allBooks = await _bookService.fetchBooks();
      _applyFilters();
    } catch (e) {
      _showSnackBar('Gagal memuat buku: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredBooks = _allBooks.where((book) {
        final matchGenre = _currentGenre == 'all' || book.genre == _currentGenre;
        final matchSearch = book.title.toLowerCase().contains(_searchQuery) ||
                            book.author.toLowerCase().contains(_searchQuery);
        return matchGenre && matchSearch;
      }).toList();
    });
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: isError ? Colors.red : Colors.green, behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() => _base64Cover = 'data:image/jpeg;base64,${base64Encode(bytes)}');
    }
  }

  void _showBookModal({Book? book}) {
    bool isEditing = book != null;
    if (isEditing) {
      _titleController.text = book.title;
      _authorController.text = book.author;
      _yearController.text = book.year?.toString() ?? '';
      _descriptionController.text = book.description ?? '';
      _selectedGenre = book.genre ?? 'Fiction';
      _base64Cover = book.coverImage;
    } else {
      _titleController.clear();
      _authorController.clear();
      _yearController.clear();
      _descriptionController.clear();
      _selectedGenre = 'Fiction';
      _base64Cover = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Provider.of<ThemeProvider>(context, listen: false).isDarkMode ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isDark = Provider.of<ThemeProvider>(context, listen: false).isDarkMode;
            final textColor = isDark ? Colors.white : Colors.black87;
            
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(isEditing ? 'Edit Book' : 'Add New Book', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 16),
                    Center(
                      child: GestureDetector(
                        onTap: () async {
                          await _pickImage();
                          setModalState(() {});
                        },
                        child: Container(
                          width: 100, height: 140,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0F172A) : Colors.grey,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey, style: BorderStyle.solid),
                            image: _base64Cover != null && _base64Cover!.isNotEmpty
                                ? DecorationImage(image: MemoryImage(base64Decode(_base64Cover!.split(',').last)), fit: BoxFit.cover)
                                : null,
                          ),
                          child: _base64Cover == null || _base64Cover!.isEmpty
                              ? const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_photo_alternate, color: Colors.grey, size: 32),
                                    Text('Cover', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(controller: _titleController, style: TextStyle(color: textColor), decoration: InputDecoration(labelText: 'Book Title', labelStyle: const TextStyle(color: Colors.grey), border: const OutlineInputBorder())),
                    const SizedBox(height: 12),
                    TextField(controller: _authorController, style: TextStyle(color: textColor), decoration: InputDecoration(labelText: 'Author', labelStyle: const TextStyle(color: Colors.grey), border: const OutlineInputBorder())),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _yearController, style: TextStyle(color: textColor), keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Year', labelStyle: const TextStyle(color: Colors.grey), border: const OutlineInputBorder()))),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedGenre,
                            dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(labelText: 'Genre', labelStyle: const TextStyle(color: Colors.grey), border: const OutlineInputBorder()),
                            items: ['Fiction', 'Non-Fiction', 'Science', 'Academic', 'Technology'].map((String value) {
                              return DropdownMenuItem<String>(value: value, child: Text(value));
                            }).toList(),
                            onChanged: (newValue) => setModalState(() => _selectedGenre = newValue!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(controller: _descriptionController, style: TextStyle(color: textColor), maxLines: 2, decoration: InputDecoration(labelText: 'Description', labelStyle: const TextStyle(color: Colors.grey), border: const OutlineInputBorder())),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity, height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, foregroundColor: Colors.white),
                        onPressed: () async {
                          final newBook = Book(
                            id: isEditing ? book.id : '',
                            title: _titleController.text,
                            author: _authorController.text,
                            year: int.tryParse(_yearController.text),
                            genre: _selectedGenre,
                            description: _descriptionController.text,
                            coverImage: _base64Cover,
                          );
                          Navigator.pop(context);
                          setState(() => _isLoading = true);
                          bool success = isEditing ? await _bookService.updateBook(book.id, newBook) : await _bookService.addBook(newBook);
                          if (success) {
                            _showSnackBar(isEditing ? 'Buku diperbarui!' : 'Buku ditambahkan!');
                            _loadBooks();
                          } else {
                            _showSnackBar('Terjadi kesalahan', isError: true);
                            setState(() => _isLoading = false);
                          }
                        },
                        child: Text(isEditing ? 'Update Book' : 'Save Book', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  void _deleteBook(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Buku?'),
        content: const Text('Data akan hilang permanen!'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              bool success = await _bookService.deleteBook(id);
              if (success) {
                _showSnackBar('Buku dihapus!');
                _loadBooks();
              } else {
                _showSnackBar('Gagal menghapus', isError: true);
                setState(() => _isLoading = false);
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF6F6F8);
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF16439C)),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.menu_book, color: Colors.white, size: 40),
                    const SizedBox(height: 10),
                    const Text('LibraTrack', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            ListTile(leading: const Icon(Icons.grid_view), title: const Text('Dashboard'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.bar_chart), title: const Text('Statistics'), onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const StatisticsScreen()))),
            ListTile(leading: const Icon(Icons.settings), title: const Text('Settings'), onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Row(
          children: [
            Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: _primaryColor, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.menu_book, color: Colors.white, size: 20)),
            const SizedBox(width: 8),
            Text('LibraTrack', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(backgroundColor: _primaryColor, onPressed: () => _showBookModal(), icon: const Icon(Icons.add, color: Colors.white), label: const Text('Add Book', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      body: Column(
        children: [
          Container(
            color: bgColor,
            padding: const EdgeInsets.all(16),
            child: TextField(
              style: TextStyle(color: textColor),
              onChanged: (val) {
                _searchQuery = val.toLowerCase();
                _applyFilters();
              },
              decoration: InputDecoration(
                hintText: 'Search your collection...',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          
          Container(
            height: 50,
            color: bgColor,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['all', 'Fiction', 'Non-Fiction', 'Science', 'Technology'].map((genre) {
                bool isSelected = _currentGenre == genre;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(genre == 'all' ? 'All Books' : genre),
                    selected: isSelected,
                    selectedColor: _primaryColor,
                    backgroundColor: cardColor,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : textColor, fontWeight: FontWeight.bold),
                    onSelected: (selected) => setState(() { _currentGenre = genre; _applyFilters(); }),
                  ),
                );
              }).toList(),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: _primaryColor.withOpacity(0.1))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.book, color: Color(0xFF16439C)),
                        const SizedBox(height: 8),
                        Text('${_filteredBooks.length}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor)),
                        const Text('Total Books', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: _primaryColor))
                : _filteredBooks.isEmpty
                    ? const Center(child: Text('Buku tidak ditemukan', style: TextStyle(color: Colors.grey)))
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.65, crossAxisSpacing: 16, mainAxisSpacing: 16),
                        itemCount: _filteredBooks.length,
                        itemBuilder: (context, index) {
                          final book = _filteredBooks[index];
                          final hasImage = book.coverImage != null && book.coverImage!.isNotEmpty;
                          
                          return Container(
                            decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), boxShadow: [if(!isDark) BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Stack(
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: isDark ? const Color(0xFF0F172A) : Colors.grey, 
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                          image: hasImage
                                              ? DecorationImage(image: MemoryImage(base64Decode(book.coverImage!.split(',').last)), fit: BoxFit.cover)
                                              : const DecorationImage(image: NetworkImage('https://images.unsplash.com/photo-1544947950-fa07a98d237f?auto=format&fit=crop&q=80&w=400'), fit: BoxFit.cover),
                                        ),
                                      ),
                                      Positioned(
                                        top: 8, right: 8,
                                        child: Column(
                                          children: [
                                            GestureDetector(onTap: () => _showBookModal(book: book), child: CircleAvatar(radius: 16, backgroundColor: Colors.white.withOpacity(0.9), child: Icon(Icons.edit, size: 16, color: _primaryColor))),
                                            const SizedBox(height: 8),
                                            GestureDetector(onTap: () => _deleteBook(book.id), child: CircleAvatar(radius: 16, backgroundColor: Colors.white.withOpacity(0.9), child: const Icon(Icons.delete, size: 16, color: Colors.red))),
                                          ],
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 8, left: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(color: _primaryColor, borderRadius: BorderRadius.circular(4)),
                                          child: Text(book.genre ?? 'Uncategorized', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)),
                                      const SizedBox(height: 4),
                                      Text(book.author, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}