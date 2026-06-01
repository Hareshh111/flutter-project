import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/book.dart';
import '../../models/swap_request.dart';
import '../../providers/auth_provider.dart';
import '../../providers/book_provider.dart';
import '../../providers/request_provider.dart';
import '../chat_screen.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/empty_state_widget.dart';

class AdminScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const AdminScreen({super.key, required this.toggleTheme});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<BookProvider>().listenToAllBooks();
    context.read<RequestProvider>().listenToAllRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;
    final pendingCount = context.watch<RequestProvider>().pendingCount;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('Admin', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18)),
            Text(user.name, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w400, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 22),
            onPressed: widget.toggleTheme,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => context.read<AuthProvider>().signOut(),
              icon: Icon(Icons.logout_rounded, size: 18, color: Theme.of(context).colorScheme.primary),
              label: Text('Logout', style: GoogleFonts.poppins(fontSize: 13, color: Theme.of(context).colorScheme.primary)),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: isDark ? const Color(0xFF1C1F2E) : Colors.grey.shade100,
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.primary,
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
              unselectedLabelStyle: GoogleFonts.poppins(fontSize: 13),
              tabs: [
                const Tab(icon: Icon(Icons.library_books_rounded, size: 18), text: 'Books'),
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.swap_horiz_rounded, size: 18),
                      const SizedBox(width: 6),
                      const Text('Requests'),
                      if (pendingCount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6584),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('$pendingCount', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                _AdminBooksTab(),
                _AdminRequestsTab(),
              ],
            ),
          ),
          const _LiveStatsBar(),
        ],
      ),
    );
  }
}

class _LiveStatsBar extends StatelessWidget {
  const _LiveStatsBar();

  @override
  Widget build(BuildContext context) {
    final books = context.watch<BookProvider>().allBooks;
    final requests = context.watch<RequestProvider>().allRequests;
    final total = books.length;
    final available = books.where((b) => b.status == BookStatus.available).length;
    final completed = books.where((b) => b.status == BookStatus.completed).length;
    final pending = requests.where((r) => r.status == RequestStatus.pending).length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1C1F2E).withValues(alpha: 0.95)
            : Colors.white.withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.grey.withValues(alpha: 0.1),
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _StatItem('Total', '$total', const Color(0xFF6C63FF)),
            _StatItem('Available', '$available', const Color(0xFF00D9A6)),
            _StatItem('Completed', '$completed', const Color(0xFF8B83FF)),
            _StatItem('Pending', '$pending', const Color(0xFFFFB800)),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatItem(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: GoogleFonts.poppins(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: GoogleFonts.poppins(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4), fontSize: 11)),
      ],
    );
  }
}

// ─── BOOKS TAB ──────────────────────────────────────────────────────────────

class _AdminBooksTab extends StatelessWidget {
  const _AdminBooksTab();

  Color _statusColor(BookStatus s) {
    switch (s) {
      case BookStatus.available:
        return const Color(0xFF00D9A6);
      case BookStatus.pending:
        return const Color(0xFFFFB800);
      case BookStatus.completed:
        return const Color(0xFF6C63FF);
      case BookStatus.rejected:
        return const Color(0xFFFF6584);
    }
  }

  @override
  Widget build(BuildContext context) {
    final books = context.watch<BookProvider>().allBooks;
    if (books.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.menu_book_rounded,
        title: 'No books listed',
        subtitle: 'Users can list books from the app',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      itemCount: books.length,
      itemBuilder: (_, i) {
        final book = books[i];
        final sc = _statusColor(book.status);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassContainer(
            borderRadius: 16,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48, height: 64,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(colors: [sc.withValues(alpha: 0.2), sc.withValues(alpha: 0.05)]),
                      ),
                      child: Icon(Icons.menu_book_rounded, size: 24, color: sc.withValues(alpha: 0.5)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(book.title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 2),
                          Text('by ${book.author}  •  ${book.ownerName}', style: GoogleFonts.poppins(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: sc.withValues(alpha: 0.1)),
                      child: Text(book.status.name.toUpperCase(), style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: sc)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(book.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _TypeBadge(book.type),
                    if (book.type != BookType.swap) ...[
                      const SizedBox(width: 8),
                      Text('Rs ${book.price.toStringAsFixed(0)}', style: GoogleFonts.poppins(color: const Color(0xFF00D9A6), fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                    const Spacer(),
                    _CircleButton(icon: Icons.chat_bubble_outline_rounded, color: const Color(0xFF6C63FF), onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chatId: book.id, chatTitle: book.title)));
                    }),
                    const SizedBox(width: 6),
                    if (book.status != BookStatus.available)
                      _CircleButton(icon: Icons.check_circle_outline_rounded, color: const Color(0xFF00D9A6), onTap: () {
                        context.read<BookProvider>().updateBookStatus(book.id, BookStatus.available);
                      }),
                    const SizedBox(width: 6),
                    _CircleButton(icon: Icons.delete_outline_rounded, color: const Color(0xFFFF6584), onTap: () {
                      showDialog(context: context, builder: (_) => AlertDialog(
                        title: Text('Delete Book?', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                        content: Text('"${book.title}" will be removed.', style: GoogleFonts.poppins()),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.poppins())),
                          ElevatedButton(
                            onPressed: () { context.read<BookProvider>().deleteBook(book.id); Navigator.pop(context); },
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6584)),
                            child: Text('Delete', style: GoogleFonts.poppins(color: Colors.white)),
                          ),
                        ],
                      ));
                    }),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── REQUESTS TAB ───────────────────────────────────────────────────────────

class _AdminRequestsTab extends StatelessWidget {
  const _AdminRequestsTab();

  Color _statusColor(RequestStatus s) {
    switch (s) {
      case RequestStatus.pending:
        return const Color(0xFFFFB800);
      case RequestStatus.approved:
        return const Color(0xFF00D9A6);
      case RequestStatus.rejected:
        return const Color(0xFFFF6584);
    }
  }

  @override
  Widget build(BuildContext context) {
    final requests = context.watch<RequestProvider>().allRequests;
    if (requests.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.inbox_rounded,
        title: 'No requests yet',
        subtitle: 'Swap/Buy requests will appear here',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      itemCount: requests.length,
      itemBuilder: (_, i) {
        final r = requests[i];
        final sc = _statusColor(r.status);
        final isPending = r.status == RequestStatus.pending;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassContainer(
            borderRadius: 16,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: sc.withValues(alpha: 0.1)),
                      child: Icon(r.type == RequestType.swap ? Icons.swap_horiz_rounded : Icons.shopping_cart_rounded, color: sc, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.bookTitle, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
                          Text('From: ${r.requesterName}  •  ${r.type.name.toUpperCase()}', style: GoogleFonts.poppins(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: sc.withValues(alpha: 0.1)),
                      child: Text(r.status.name.toUpperCase(), style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: sc)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _CircleButton(icon: Icons.chat_bubble_outline_rounded, color: const Color(0xFF6C63FF), onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chatId: r.bookId, chatTitle: r.bookTitle)));
                    }),
                    const Spacer(),
                    if (isPending) ...[
                      _ActionChip(label: 'Reject', color: const Color(0xFFFF6584), onTap: () {
                        context.read<RequestProvider>().rejectRequest(r.id);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Request rejected'), backgroundColor: const Color(0xFFFF6584), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
                      }),
                      const SizedBox(width: 8),
                      _ActionChip(label: 'Approve', color: const Color(0xFF00D9A6), onTap: () {
                        context.read<RequestProvider>().approveRequest(r.id, r.bookId);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Request approved!'), backgroundColor: const Color(0xFF00D9A6), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))));
                      }),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── SHARED WIDGETS ─────────────────────────────────────────────────────────

class _TypeBadge extends StatelessWidget {
  final BookType type;
  const _TypeBadge(this.type);

  Color get _color {
    switch (type) {
      case BookType.sale:
        return const Color(0xFF00D9A6);
      case BookType.swap:
        return const Color(0xFF6C63FF);
      case BookType.both:
        return const Color(0xFFFF6584);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: _color.withValues(alpha: 0.1)),
      child: Text(type.name.toUpperCase(), style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w700, color: _color, letterSpacing: 0.5)),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _CircleButton({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.1)),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionChip({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: color, boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))]),
        child: Text(label, style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
