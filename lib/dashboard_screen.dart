import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'add_note_screen.dart';
import 'note_details_screen.dart';
import 'main.dart';

class NotesDashboardScreen extends StatefulWidget {
  const NotesDashboardScreen({super.key});

  @override
  State<NotesDashboardScreen> createState() => _NotesDashboardScreenState();
}

class _NotesDashboardScreenState extends State<NotesDashboardScreen> {
  final _notesBox = Hive.box('secure_notes_box');

  List<NoteItem> _myNotes = [];
  List<int> _noteKeys = [];

  @override
  void initState() {
    super.initState();
    _loadNotesFromDB();
  }

  void _loadNotesFromDB() {
    List<NoteItem> tempNotes = [];
    List<int> tempKeys = [];

    for (var key in _notesBox.keys) {
      final item = _notesBox.get(key);
      if (item != null) {
        tempNotes.add(NoteItem(
          category: item['category'] ?? 'General',
          content: item['content'] ?? '',
        ));
        tempKeys.add(key as int);
      }
    }

    setState(() {
      _myNotes = tempNotes.reversed.toList();
      _noteKeys = tempKeys.reversed.toList();
    });
  }

  void _addNoteToDB(NoteItem note) async {
    await _notesBox.add({
      'category': note.category,
      'content': note.content,
    });
    _loadNotesFromDB();
  }
  void _deleteNoteFromDB(int index) async {
    int dbKey = _noteKeys[index];
    await _notesBox.delete(dbKey);
    _loadNotesFromDB();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note deleted securely from DB!')),
    );
  }
  void _updateNoteInDB(int index, NoteItem updatedNote) async {
    int dbKey = _noteKeys[index];
    await _notesBox.put(dbKey, {
      'category': updatedNote.category,
      'content': updatedNote.content,
    });
    _loadNotesFromDB();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7FB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          tooltip: 'Back to Login',
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          },
        ),
        title: const Text(
            'My Notes',
            style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 24)
        ),
      ),
      body: _myNotes.isEmpty
          ? Center(
        child: Text(
          'No notes yet. Tap + to add one!',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 16),
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            childAspectRatio: 1.1,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: _myNotes.length,
          itemBuilder: (context, index) {
            final note = _myNotes[index];

            return GestureDetector(
              onTap: () async {
                final NoteItem? updatedNote = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NoteDetailsScreen(note: note),
                  ),
                );

                if (updatedNote != null) {
                  _updateNoteInDB(index, updatedNote);
                }
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4))
                  ],
                ),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0052FF).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            note.category,
                            style: const TextStyle(color: Color(0xFF0052FF), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _deleteNoteFromDB(index),
                          child: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Text(
                        note.content,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0052FF),
        shape: const CircleBorder(),
        onPressed: () async {
          final NoteItem? newNote = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddNoteScreen()),
          );

          if (newNote != null) {
            _addNoteToDB(newNote);
          }
        },
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}