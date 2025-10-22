import 'package:flutter/material.dart';
import 'package:noteapp/models/notes_database.dart';
import 'package:noteapp/theme/note_colors.dart';
import '../models/note.dart';

class NotesEdit extends StatefulWidget {
  final List args;

  const NotesEdit(this.args, {super.key});

  @override
  State<NotesEdit> createState() => _NotesEditState();
}

class _NotesEditState extends State<NotesEdit> {
  String noteTitle = "";
  String noteContent = "";
  String noteColor = "red";

  final TextEditingController _titleTextController = TextEditingController();
  final TextEditingController _contentTextController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Initialize note data
    noteTitle = (widget.args[0] == 'new') ? '' : widget.args[1]['title'];
    noteContent = (widget.args[0] == 'new') ? '' : widget.args[1]['content'];
    noteColor = (widget.args[0] == 'new') ? 'red' : widget.args[1]['noteColor'];

    _titleTextController.text = noteTitle;
    _contentTextController.text = noteContent;

    // Listen for text changes
    _titleTextController.addListener(() {
      setState(() {
        noteTitle = _titleTextController.text.trim();
      });
    });

    _contentTextController.addListener(() {
      setState(() {
        noteContent = _contentTextController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _titleTextController.dispose();
    _contentTextController.dispose();
    super.dispose();
  }

  // Insert new note
  Future<void> _insertNote(Note note) async {
    NotesDatabase notesdb = NotesDatabase();
    await notesdb.initDatabase();
    await notesdb.insertNote(note);
    await notesdb.closeDatabase();
  }

  // Update existing note
  Future<void> _updateNote(Note note) async {
    print(note.title);
    print(note.id);

    NotesDatabase notesdb = NotesDatabase();
    await notesdb.initDatabase();
    await notesdb.updateNote(note);
    await notesdb.closeDatabase();
  }

  // Color palette dialog
  void handleColor(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ColorPallete(parentContext: context),
    ).then((colorName) {
      if (colorName != null) {
        setState(() {
          noteColor = colorName;
        });
      }
    });
  }

  // Handle back button to save note
  Future<void> handleBackButton() async {
    // Auto-generate title if empty
    if (noteTitle.isEmpty && noteContent.isNotEmpty) {
      String title = noteContent.split('\n')[0];
      if (title.length > 31) title = title.substring(0, 31);
      setState(() {
        noteTitle = title;
      });
    }

    if (widget.args[0] == 'new') {
      if (noteTitle.isEmpty && noteContent.isEmpty) {
        Navigator.pop(context);
        return;
      }
      Note noteObj = Note(
        title: noteTitle,
        content: noteContent,
        noteColor: noteColor,
      );
      try {
        await _insertNote(noteObj);
      } catch (e) {
        print('Insert error: $e');
      } finally {
        Navigator.pop(context);
      }
    } else if (widget.args[0] == 'update') {
      Note noteObj = Note(
        id: widget.args[1]['id'],
        title: noteTitle,
        content: noteContent,
        noteColor: noteColor,
      );
      try {
        await _updateNote(noteObj);
      } catch (e) {
        print('Update error: $e');
      } finally {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await handleBackButton();
        return false;
      },
      child: Scaffold(
        backgroundColor: Color(NoteColors[noteColor]!['l']!),
        appBar: AppBar(
          backgroundColor: Color(NoteColors[noteColor]!['b']!),
          leading: IconButton(
            onPressed: () => handleBackButton(),
            icon: const Icon(Icons.arrow_back, color: Color(0xFFFDFFFC)),
            tooltip: 'Back',
          ),
          title: TextField(
            controller: _titleTextController,
            decoration: const InputDecoration(
              hintText: 'Enter title...',
              border: InputBorder.none,
            ),
            style: const TextStyle(color: Colors.white, fontSize: 20),
          ),
          actions: [
            IconButton(
              onPressed: () => handleColor(context),
              tooltip: 'Color Palette',
              icon: const Icon(Icons.color_lens, color: Color(0xFFFDFFFC)),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: TextField(
            controller: _contentTextController,
            decoration: const InputDecoration(
              hintText: 'Write your note here...',
              border: InputBorder.none,
            ),
            maxLines: null,
          ),
        ),
      ),
    );
  }
}

// Color palette widget
class ColorPallete extends StatelessWidget {
  final BuildContext parentContext;
  const ColorPallete({required this.parentContext, super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFFDFFFC),
      clipBehavior: Clip.hardEdge,
      insetPadding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.03),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Wrap(
          alignment: WrapAlignment.start,
          spacing: MediaQuery.of(context).size.width * 0.03,
          runSpacing: MediaQuery.of(context).size.width * 0.03,
          children: NoteColors.entries.map((entry) {
            return GestureDetector(
              onTap: () => Navigator.of(context).pop(entry.key),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.12,
                height: MediaQuery.of(context).size.width * 0.12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(MediaQuery.of(context).size.width * 0.06),
                  color: Color(entry.value['b']!),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
