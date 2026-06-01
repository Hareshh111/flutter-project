import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/book.dart';
import '../../models/swap_request.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../providers/request_provider.dart';
import '../../widgets/modern_book_card.dart';
import '../../widgets/empty_state_widget.dart';
import '../book_detail_screen.dart';

class BrowseTab extends StatefulWidget {
  const BrowseTab({super.key});

  @override
  State<BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends State<BrowseTab> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;

  final _categories = [
    {'label': 'All', 'icon': Icons.explore_rounded},
    {'label': 'Sale', 'icon': Icons.attach_money_rounded},
    {'label': 'Swap', 'icon': Icons.swap_horiz_rounded},
    {'label': 'Both', 'icon': Icons.all_inclusive_rounded},
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Book> _filterBooks(List<Book> books) {
    var list = books;
    if (_searchQuery.isNotEmpty) {
      list = list.where((b) =>
        b.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        b.author.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        b.description.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    if (_selectedCategory != null && _selectedCategory != 'All') {
      BookType? type;
      if (_selectedCategory == 'Sale') type = BookType.sale;
      if (_selectedCategory == 'Swap') type = BookType.swap;
      if (_selectedCategory == 'Both') type = BookType.both;
      if (type != null) list = list.where((b) => b.type == type).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final books = context.watch<BookProvider>().availableBooks;
    final user = context.read<AuthProvider>().currentUser!;
    final allBooks = books.where((b) => b.ownerId != user.id).toList();
    final filtered = _filterBooks(allBooks);

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search books...',
              prefixIcon: Icon(Icons.search_rounded, size: 22, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
            ),
          ),
        ),
        // Category chips
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _categories.length,
            itemBuilder: (_, i) {
              final cat = _categories[i];
              final selected = (cat['label'] == _selectedCategory) || (cat['label'] == 'All' && _selectedCategory == null);
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat['label'] as String?),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.transparent,
                      border: Border.all(
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          cat['icon'] as IconData,
                          size: 16,
                          color: selected
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cat['label'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                            color: selected
                                ? Colors.white
                                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // Book list
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.search_off_rounded,
                  title: _searchQuery.isNotEmpty ? 'No results found' : 'No books available',
                  subtitle: _searchQuery.isNotEmpty
                      ? 'Try a different search term'
                      : 'Check back later for new listings',
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: filtered.length + 1,
                  itemBuilder: (_, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12, top: 4),
                        child: Text(
                          '${filtered.length} book${filtered.length > 1 ? 's' : ''} available',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                          ),
                        ),
                      );
                    }
                    final book = filtered[i - 1];
                    return ModernBookCard(
                      book: book,
                      onSwap: () {
                        context.read<RequestProvider>().sendRequest(
                          bookId: book.id,
                          bookTitle: book.title,
                          requesterId: user.id,
                          requesterName: user.name,
                          ownerId: book.ownerId,
                          type: RequestType.swap,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Swap request sent!'),
                            backgroundColor: const Color(0xFF6C63FF),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      },
                      onBuy: () {
                        context.read<RequestProvider>().sendRequest(
                          bookId: book.id,
                          bookTitle: book.title,
                          requesterId: user.id,
                          requesterName: user.name,
                          ownerId: book.ownerId,
                          type: RequestType.buy,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Buy request sent!'),
                            backgroundColor: const Color(0xFF00D9A6),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      },
                      onChat: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BookDetailScreen(),
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookDetailScreen(book: book),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
