import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/book.dart';
import '../../models/swap_request.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../providers/request_provider.dart';
import '../chat_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final user = context.read<AuthProvider>().currentUser!;
    context.read<BookProvider>().listenToAvailableBooks();
    context.read<BookProvider>().listenToMyBooks(user.id);
    context.read<RequestProvider>().listenToSentRequests(user.id);
    context.read<RequestProvider>().listenToReceivedRequests(user.id);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.menu_book, size: 20),
            const SizedBox(width: 8),
            Text('BookSwap  •  ${user.name}'),
          ],
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.search), text: 'Browse'),
            Tab(icon: Icon(Icons.library_books), text: 'My Books'),
            Tab(icon: Icon(Icons.swap_horiz), text: 'Requests'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => context.read<AuthProvider>().signOut(),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _BrowseTab(),
          _MyBooksTab(),
          _RequestsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => const _AddBookSheet(),
        ),
        icon: const Icon(Icons.add),
        label: const Text('List Book'),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  BROWSE TAB - Shows available books from other users
// ══════════════════════════════════════════════════════════════════════════════
class _BrowseTab extends StatelessWidget {
  const _BrowseTab();

  @override
  Widget build(BuildContext context) {
    final books = context.watch<BookProvider>().availableBooks;
    final user = context.read<AuthProvider>().currentUser!;
    final list = books.where((b) => b.ownerId != user.id).toList();
    
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No books available right now.'),
            SizedBox(height: 8),
            Text(
              'Check back later!',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: list.length,
      itemBuilder: (_, i) => _BookCard(book: list[i]),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  MY BOOKS TAB - Shows user's listed books
// ══════════════════════════════════════════════════════════════════════════════
class _MyBooksTab extends StatelessWidget {
  const _MyBooksTab();

  @override
  Widget build(BuildContext context) {
    final myBooks = context.watch<BookProvider>().myBooks;
    
    if (myBooks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.book, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No listings yet.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Tap + to list a book!',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: myBooks.length,
      itemBuilder: (_, i) {
        final b = myBooks[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          elevation: 2,
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.menu_book,
                color: Colors.deepPurple.shade700,
              ),
            ),
            title: Text(
              b.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('by ${b.author}'),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _TypeBadge(b.type),
                    if (b.type != BookType.swap) ...[
                      const SizedBox(width: 8),
                      Text(
                        'Rs ${b.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            trailing: _StatusBadge(b.status),
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  REQUESTS TAB - Shows sent and received requests
// ══════════════════════════════════════════════════════════════════════════════
class _RequestsTab extends StatelessWidget {
  const _RequestsTab();

  @override
  Widget build(BuildContext context) {
    final sent = context.watch<RequestProvider>().sentRequests;
    final received = context.watch<RequestProvider>().receivedRequests;
    
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            labelColor: Colors.deepPurple,
            tabs: [
              Tab(text: 'Sent by Me'),
              Tab(text: 'On My Books'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _RequestList(requests: sent),
                _RequestList(requests: received, showRequester: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  ADD BOOK SHEET - Modal for listing a new book
// ══════════════════════════════════════════════════════════════════════════════
class _AddBookSheet extends StatefulWidget {
  const _AddBookSheet();

  @override
  State<_AddBookSheet> createState() => _AddBookSheetState();
}

class _AddBookSheetState extends State<_AddBookSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  BookType _type = BookType.sale;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<BookProvider>().isLoading;
    final user = context.read<AuthProvider>().currentUser!;
    
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.add_circle, color: Colors.deepPurple),
                  const SizedBox(width: 8),
                  const Text(
                    'List a Book',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SheetField(_titleCtrl, 'Title', required: true),
              _SheetField(_authorCtrl, 'Author', required: true),
              _SheetField(_descCtrl, 'Description', maxLines: 3),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Listing Type:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<BookType>(
                segments: const [
                  ButtonSegment(
                    value: BookType.sale,
                    label: Text('Sale'),
                    icon: Icon(Icons.attach_money),
                  ),
                  ButtonSegment(
                    value: BookType.swap,
                    label: Text('Swap'),
                    icon: Icon(Icons.swap_horiz),
                  ),
                  ButtonSegment(
                    value: BookType.both,
                    label: Text('Both'),
                    icon: Icon(Icons.all_inclusive),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (v) => setState(() => _type = v.first),
              ),
              if (_type != BookType.swap) ...[
                const SizedBox(height: 8),
                _SheetField(
                  _priceCtrl,
                  'Price (Rs)',
                  type: TextInputType.number,
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          await context.read<BookProvider>().addBook(
                                title: _titleCtrl.text.trim(),
                                author: _authorCtrl.text.trim(),
                                description: _descCtrl.text.trim(),
                                price: double.tryParse(_priceCtrl.text) ?? 0,
                                type: _type,
                                ownerId: user.id,
                                ownerName: user.name,
                              );
                          if (context.mounted) Navigator.pop(context);
                        },
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Submit', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool required;
  final int maxLines;
  final TextInputType? type;
  
  const _SheetField(
    this.controller,
    this.label, {
    this.required = false,
    this.maxLines = 1,
    this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? '$label is required' : null
            : null,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  BOOK CARD - Displays a book with Swap/Buy buttons and Chat icon
// ══════════════════════════════════════════════════════════════════════════════
class _BookCard extends StatelessWidget {
  final Book book;
  const _BookCard({required this.book});

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().currentUser!;
    
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    book.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _TypeBadge(book.type),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'by ${book.author}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Text(
              book.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (book.type != BookType.swap)
                  Text(
                    'Rs ${book.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                const Spacer(),
                // ── Chat Button ─────────────────────────────────────────
                IconButton(
                  icon: const Icon(Icons.chat_bubble_outline),
                  color: Colors.deepPurple,
                  tooltip: 'Chat with owner',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          chatId: book.id,
                          chatTitle: book.title,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                // ── Swap Button ─────────────────────────────────────────
                if (book.type == BookType.swap || book.type == BookType.both)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      context.read<RequestProvider>().sendRequest(
                            bookId: book.id,
                            bookTitle: book.title,
                            requesterId: user.id,
                            requesterName: user.name,
                            ownerId: book.ownerId,
                            type: RequestType.swap,
                          );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Swap request sent!')),
                      );
                    },
                    child: const Text('Swap'),
                  ),
                if (book.type == BookType.both) const SizedBox(width: 8),
                // ── Buy Button ──────────────────────────────────────────
                if (book.type == BookType.sale || book.type == BookType.both)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      context.read<RequestProvider>().sendRequest(
                            bookId: book.id,
                            bookTitle: book.title,
                            requesterId: user.id,
                            requesterName: user.name,
                            ownerId: book.ownerId,
                            type: RequestType.buy,
                          );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Buy request sent!')),
                      );
                    },
                    child: const Text('Buy'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  REQUEST LIST - Displays requests with chat integration
// ══════════════════════════════════════════════════════════════════════════════
class _RequestList extends StatelessWidget {
  final List<SwapRequest> requests;
  final bool showRequester;
  
  const _RequestList({
    required this.requests,
    this.showRequester = false,
  });

  Color _statusColor(RequestStatus s) {
    switch (s) {
      case RequestStatus.pending:
        return Colors.orange;
      case RequestStatus.approved:
        return Colors.green;
      case RequestStatus.rejected:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.inbox, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No requests yet.'),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: requests.length,
      itemBuilder: (_, i) {
        final r = requests[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Icon(
              r.type == RequestType.swap ? Icons.swap_horiz : Icons.shopping_cart,
              color: r.type == RequestType.swap ? Colors.blue : Colors.green,
            ),
            title: Text(r.bookTitle),
            subtitle: showRequester
                ? Text('From: ${r.requesterName}')
                : Text(r.type.name.toUpperCase()),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Chat Button ─────────────────────────────────────────
                IconButton(
                  icon: const Icon(Icons.chat_bubble_outline),
                  color: Colors.deepPurple,
                  tooltip: 'Open chat',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          chatId: r.bookId,
                          chatTitle: r.bookTitle,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                // ── Status Badge ────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(r.status).withValues(alpha: 0.12),
                    border: Border.all(color: _statusColor(r.status)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    r.status.name.toUpperCase(),
                    style: TextStyle(
                      color: _statusColor(r.status),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  BADGE WIDGETS
// ══════════════════════════════════════════════════════════════════════════════
class _StatusBadge extends StatelessWidget {
  final BookStatus status;
  const _StatusBadge(this.status);

  Color get _color {
    switch (status) {
      case BookStatus.available:
        return Colors.green;
      case BookStatus.pending:
        return Colors.orange;
      case BookStatus.completed:
        return Colors.blue;
      case BookStatus.rejected:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        border: Border.all(color: _color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(
          color: _color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final BookType type;
  const _TypeBadge(this.type);

  Color get _color {
    switch (type) {
      case BookType.sale:
        return Colors.green;
      case BookType.swap:
        return Colors.blue;
      case BookType.both:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        border: Border.all(color: _color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        type.name.toUpperCase(),
        style: TextStyle(
          color: _color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}