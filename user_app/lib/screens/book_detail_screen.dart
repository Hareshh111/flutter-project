import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../models/swap_request.dart';
import '../providers/auth_provider.dart';
import '../providers/request_provider.dart';
import '../widgets/glass_container.dart';
import 'chat_screen.dart';

class BookDetailScreen extends StatelessWidget {
  final Book? book;

  const BookDetailScreen({super.key, this.book});

  @override
  Widget build(BuildContext context) {
    if (book == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Book Details')),
        body: const Center(child: Text('No book selected')),
      );
    }

    final b = book!;
    final user = context.read<AuthProvider>().currentUser!;

    Color typeColor;
    switch (b.type) {
      case BookType.sale:
        typeColor = const Color(0xFF00D9A6);
      case BookType.swap:
        typeColor = const Color(0xFF6C63FF);
      case BookType.both:
        typeColor = const Color(0xFFFF6584);
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: typeColor.withValues(alpha: 0.8),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [typeColor.withValues(alpha: 0.6), typeColor.withValues(alpha: 0.1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Hero(
                    tag: 'book_${b.id}',
                    child: Icon(Icons.menu_book_rounded, size: 100, color: Colors.white.withValues(alpha: 0.6)),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassContainer(
                    borderRadius: 16,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.title,
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.person_outline, size: 16, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)),
                            const SizedBox(width: 6),
                            Text(
                              b.ownerName,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: typeColor,
                              ),
                              child: Text(
                                b.type.name.toUpperCase(),
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            if (b.type != BookType.swap)
                              Text(
                                'Rs ${b.price.toStringAsFixed(0)}',
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF00D9A6),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Description',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          b.description,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            height: 1.6,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      if (b.type == BookType.swap || b.type == BookType.both)
                        Expanded(
                          child: _DetailButton(
                            label: 'Request Swap',
                            color: const Color(0xFF6C63FF),
                            onTap: () {
                              context.read<RequestProvider>().sendRequest(
                                bookId: b.id,
                                bookTitle: b.title,
                                requesterId: user.id,
                                requesterName: user.name,
                                ownerId: b.ownerId,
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
                          ),
                        ),
                      if (b.type == BookType.both) const SizedBox(width: 12),
                      if (b.type == BookType.sale || b.type == BookType.both)
                        Expanded(
                          child: _DetailButton(
                            label: 'Buy Now',
                            color: const Color(0xFF00D9A6),
                            onTap: () {
                              context.read<RequestProvider>().sendRequest(
                                bookId: b.id,
                                bookTitle: b.title,
                                requesterId: user.id,
                                requesterName: user.name,
                                ownerId: b.ownerId,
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
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(chatId: b.id, chatTitle: b.title),
                          ),
                        );
                      },
                      icon: const Icon(Icons.chat_bubble_outline_rounded),
                      label: Text(
                        'Chat with ${b.ownerName}',
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.primary,
                        side: BorderSide(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _DetailButton({required this.label, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [color, color.withValues(alpha: 0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
