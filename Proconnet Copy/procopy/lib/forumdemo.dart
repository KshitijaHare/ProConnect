import 'dart:developer';
import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:procopy/features/company%20dashboard/c_dashboard_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ForumApp());
}

class ForumApp extends StatelessWidget {
  const ForumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Community Forum',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        scaffoldBackgroundColor: Colors.grey.shade100,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
        ),
      ),
      home: const ForumScreen(),
    );
  }
}

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});

  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen>
    with SingleTickerProviderStateMixin {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child(
    'posts',
  );
  String? userId;
  String searchQuery = "";
  bool isPosting = false;

  // Animation controller for list staggered effect
  late AnimationController _listController;

  @override
  void initState() {
    super.initState();
    _loadOrCreateUserId();
    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  Future<void> _loadOrCreateUserId() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getString('userId');
    if (userId == null) {
      userId = const Uuid().v4();
      await prefs.setString('userId', userId!);
    }
    setState(() {});
  }

  void _openNewPostSheet() {
    // We'll keep the same functionality as your previous dialog,
    // but present it as a modern bottom sheet with same fields.
    final titleController = TextEditingController();
    final contentController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: const [
                    Icon(Icons.question_answer, color: Colors.teal),
                    SizedBox(width: 10),
                    Text(
                      "Ask a Question",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Question Title',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contentController,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Details',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('Cancel'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade200,
                          foregroundColor: Colors.black87,
                        ),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.send),
                        label: const Text('Post'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                        ),
                        onPressed: () {
                          final title = titleController.text.trim();
                          final content = contentController.text.trim();
                          if (title.isEmpty || content.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please fill both fields'),
                              ),
                            );
                            return;
                          }
                          // same DB write as before
                          _dbRef.push().set({
                            'title': title,
                            'content': content,
                            'userId': userId,
                            'timestamp':
                                DateTime.now()
                                    .millisecondsSinceEpoch, // keep exact same
                          });
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Helper to start staggered animation when list length changes
  void _playListAnimation(int itemCount) {
    // Restart and play
    _listController.reset();
    // shorten duration a little depending on length
    final desired = Duration(milliseconds: min(900, 300 + itemCount * 40));
    _listController.duration = desired;
    _listController.forward();
  }

  @override
  Widget build(BuildContext context) {
    // header height
    const double headerHeight = 190;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Community Forum"),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
            tooltip: 'Refresh',
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed:
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => CompanyDashboardScreen(
                        username: '',
                        onDarkModeChanged: (bool value) {},
                      ),
                ),
              ),
          // ✅ returns safely to forum
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewPostSheet,
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.add_comment_rounded),
        label: const Text("Ask"),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF00838F), Color(0xFF02464A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top banner with illustration
              SizedBox(
                height: headerHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.12),
                              Colors.white.withOpacity(0.06),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.06),
                          ),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  SizedBox(height: 8),
                                  Text(
                                    "Ask, Discuss & Learn",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 20,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "A friendly place to ask questions, help others and grow together.",
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Decorative illustration (network image)
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Image.network(
                                'https://cdn-icons-png.flaticon.com/512/2910/2910763.png',
                                height: 86,
                                width: 86,
                                fit: BoxFit.contain,
                                // fallback builder
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return SizedBox(
                                    height: 86,
                                    width: 86,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        value:
                                            progress.expectedTotalBytes != null
                                                ? progress
                                                        .cumulativeBytesLoaded /
                                                    progress.expectedTotalBytes!
                                                : null,
                                        color: Colors.white70,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Search bar overlapping the bottom of banner
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 0,
                      child: Material(
                        elevation: 6,
                        borderRadius: BorderRadius.circular(28),
                        color: Colors.white,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: "Search questions...",
                              border: InputBorder.none,
                              prefixIcon: const Icon(Icons.search),
                              hintStyle: TextStyle(color: Colors.grey[600]),
                            ),
                            onChanged: (value) {
                              setState(() {
                                searchQuery = value.trim().toLowerCase();
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 36), // space for overlapping search bar
              // Expanded list area
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(18),
                    ),
                  ),
                  child: StreamBuilder(
                    stream: _dbRef.orderByChild('timestamp').onValue,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.teal),
                        );
                      }

                      if (!snapshot.hasData ||
                          (snapshot.data! as DatabaseEvent).snapshot.value ==
                              null) {
                        // nothing
                        _playListAnimation(0);
                        return const Center(
                          child: Text(
                            "No questions yet.\nBe the first to ask something!",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        );
                      }

                      final raw =
                          (snapshot.data! as DatabaseEvent).snapshot.value;
                      final data = Map<dynamic, dynamic>.from(
                        raw as Map<dynamic, dynamic>,
                      );

                      // Convert to list and sort descending by timestamp
                      final posts =
                          data.entries.toList()..sort(
                            (a, b) => b.value['timestamp'].compareTo(
                              a.value['timestamp'],
                            ),
                          );

                      // Apply search filter
                      final filtered =
                          posts.where((entry) {
                            final title =
                                entry.value['title']
                                    ?.toString()
                                    .toLowerCase() ??
                                '';
                            final content =
                                entry.value['content']
                                    ?.toString()
                                    .toLowerCase() ??
                                '';
                            return title.contains(searchQuery) ||
                                content.contains(searchQuery);
                          }).toList();

                      // start the staggered animation
                      _playListAnimation(filtered.length);

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 18, top: 8),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final postKey = filtered[index].key as String;
                          final post = filtered[index].value as Map;

                          // build a staggered slide & fade using an Interval
                          final int itemCount = max(1, filtered.length);
                          final double start = (index / itemCount) * 0.6;
                          final double end = min(start + 0.5, 1.0);
                          final animation = CurvedAnimation(
                            parent: _listController,
                            curve: Interval(start, end, curve: Curves.easeOut),
                          );

                          return AnimatedBuilder(
                            animation: animation,
                            builder: (context, child) {
                              final double translateY =
                                  40 * (1.0 - animation.value);
                              final double opacity = animation.value;
                              return Opacity(
                                opacity: opacity,
                                child: Transform.translate(
                                  offset: Offset(0, translateY),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                      horizontal: 6,
                                    ),
                                    child: QuestionCardModern(
                                      postKey: postKey,
                                      post: post,
                                      isMe: post['userId'] == userId,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Modern question card that keeps original expand-to-ViewReplies behavior,
/// but polished with nicer styles and animated expansion.
class QuestionCardModern extends StatelessWidget {
  final String postKey;
  final Map post;
  final bool isMe;

  const QuestionCardModern({
    super.key,
    required this.postKey,
    required this.post,
    required this.isMe,
  });

  String _formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('MMM d, yyyy – hh:mm a').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final title = post['title'] ?? '';
    final content = post['content'] ?? '';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: ExpansionTile(
          collapsedBackgroundColor: Colors.white,
          tilePadding: const EdgeInsets.symmetric(
            vertical: 10.0,
            horizontal: 16.0,
          ),
          childrenPadding: const EdgeInsets.symmetric(
            vertical: 12.0,
            horizontal: 16.0,
          ),
          leading: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: isMe ? Colors.teal.shade50 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.help_outline,
              color: isMe ? Colors.teal : Colors.grey[700],
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Text(
            content,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black87),
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _formatTime(post['timestamp']),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => ReplyScreen(postKey: postKey, post: post),
                      ),
                    );
                  },
                  icon: const Icon(Icons.forum_outlined, color: Colors.teal),
                  label: const Text("View Replies"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Reply screen (keeps the same DB structure and functionality)
class ReplyScreen extends StatefulWidget {
  final String postKey;
  final Map post;

  const ReplyScreen({super.key, required this.postKey, required this.post});

  @override
  State<ReplyScreen> createState() => _ReplyScreenState();
}

class _ReplyScreenState extends State<ReplyScreen>
    with SingleTickerProviderStateMixin {
  final DatabaseReference _replyRef = FirebaseDatabase.instance.ref().child(
    'replies',
  );
  final TextEditingController replyController = TextEditingController();
  String? userId;
  late AnimationController _bubbleController;

  @override
  void initState() {
    super.initState();
    _loadUserId();
    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _bubbleController.forward();
  }

  @override
  void dispose() {
    replyController.dispose();
    _bubbleController.dispose();
    super.dispose();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getString('userId');
    setState(() {});
  }

  void _postReply() {
    final text = replyController.text.trim();
    if (text.isNotEmpty) {
      _replyRef.child(widget.postKey).push().set({
        'reply': text,
        'userId': userId,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
      replyController.clear();
      // small confirmation
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reply posted')));
    }
  }

  String _formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('MMM d, yyyy – hh:mm a').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Discussion"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.teal.shade50,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.comment, color: Colors.teal),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post['title'] ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        post['content'] ?? '',
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 0),
          Expanded(
            child: StreamBuilder(
              stream:
                  _replyRef
                      .child(widget.postKey)
                      .orderByChild('timestamp')
                      .onValue,
              builder: (context, snapshot) {
                if (!snapshot.hasData ||
                    (snapshot.data as DatabaseEvent).snapshot.value == null) {
                  return const Center(
                    child: Text("No replies yet. Be the first to comment!"),
                  );
                }

                final raw =
                    (snapshot.data as DatabaseEvent).snapshot.value as Map;
                final data = Map<dynamic, dynamic>.from(raw);
                final replies =
                    data.entries.toList()..sort(
                      (a, b) =>
                          a.value['timestamp'].compareTo(b.value['timestamp']),
                    );

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: replies.length,
                  itemBuilder: (context, index) {
                    final reply = replies[index].value;
                    final isMe = reply['userId'] == userId;
                    // entrance animation for each bubble using a slight stagger
                    final animValue = CurvedAnimation(
                      parent: _bubbleController,
                      curve: Interval(
                        min(1.0, 0.1 + index * 0.06),
                        1.0,
                        curve: Curves.easeOut,
                      ),
                    );
                    return SizeTransition(
                      sizeFactor: animValue,
                      axisAlignment: 0.0,
                      child: Align(
                        alignment:
                            isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.8,
                          ),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color:
                                  isMe
                                      ? Colors.teal.shade100
                                      : Colors.grey.shade200,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(12),
                                topRight: const Radius.circular(12),
                                bottomLeft: Radius.circular(isMe ? 12 : 2),
                                bottomRight: Radius.circular(isMe ? 2 : 12),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(reply['reply'] ?? ''),
                                const SizedBox(height: 6),
                                Text(
                                  _formatTime(reply['timestamp']),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: replyController,
                    decoration: InputDecoration(
                      hintText: "Write a reply...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedBuilder(
                  animation: _bubbleController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + 0.02 * sin(_bubbleController.value * pi * 2),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.teal),
                        onPressed: _postReply,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
