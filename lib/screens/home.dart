  import 'package:flutter/material.dart';
  import 'package:flutter/services.dart';
  import 'package:noteapp/models/notes_database.dart';
  import 'package:noteapp/theme/note_colors.dart';
  import './notes_edit.dart';
  const c1 = 0xFFFDFFFC, c2 = 0xFFFF595E, c3 = 0xFF374B4A, c4 = 0xFF00B1CC, c5 = 0xFFFFD65C, c6 = 0xFFB9CACA, c7 = 0x80374B4A, c8 = 0x3300B1CC, c9 = 0xCCFF595E;

  Future<List<Map<String , dynamic>>> readDatabase() async{
    try{
      NotesDatabase notesdb = NotesDatabase();
      await notesdb.initDatabase();
      List<Map> noteslist = await notesdb.getAllNotes();
      await notesdb.closeDatabase();
      List<Map<String , dynamic>> notesdata = List<Map<String,dynamic>>.from(noteslist);
      notesdata.sort((a,b) => a['title'].compareTo(b['title']));
      return notesdata;

    }catch(e){
      print("Error retrieving data from database");
      return [];
    }
  }

  class AllNotesLists extends StatelessWidget {
    final data;
    final selectedNoteIds;
    final afterNavigatorPop;
    final handleNoteListLongPress;
    final handleNoteListTapAfterSelect;

    AllNotesLists(
        this.data,
        this.selectedNoteIds,
        this.afterNavigatorPop,
        this.handleNoteListLongPress,
        this.handleNoteListTapAfterSelect,
        );


    @override
    Widget build(BuildContext context) {
      return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            dynamic item = data[index];
            return DisplayNotes(
              item,
              selectedNoteIds,
              (selectedNoteIds.contains(item['id']) == false? false: true),
              afterNavigatorPop,
              handleNoteListLongPress,
              handleNoteListTapAfterSelect,
            );
          }
      );
    }
  }



  class DisplayNotes extends StatelessWidget {
    final notesdata;
    final selectedNoteIds;
    final selectedNote;
    final callAfterNavigatorPop;
    final handleNoteListLongPress;
    final handleNoteListTapAfterSelect;
    DisplayNotes(
        this.notesdata,
        this.selectedNoteIds,
        this.selectedNote,
        this.callAfterNavigatorPop,
        this.handleNoteListLongPress,
        this.handleNoteListTapAfterSelect,
        );

    @override
    Widget build(BuildContext context) {
      return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0 , vertical: 2.0),
          child:Material(

            elevation: 1,
            color: (selectedNote == false ? Color(c1):Color(c8)),
            clipBehavior: Clip.hardEdge,
            borderRadius: BorderRadius.circular(5.0),
            child: InkWell(
              onTap: () async{
                if (selectedNote == false){
                  if(selectedNoteIds.length == 0){
                    await Navigator.push(
                     context,
                     MaterialPageRoute(builder: (context) => NotesEdit(["update", notesdata]))
                    );
                    callAfterNavigatorPop();
                  }else {
                    handleNoteListLongPress(notesdata['id']);
                  }

                }else{
                  handleNoteListTapAfterSelect(notesdata['id']);
                }

              },
              onLongPress:(){
                handleNoteListLongPress(notesdata['id']);
              },
              child: Container(
                width: MediaQuery.of(context).size.width,
                padding: const EdgeInsets.symmetric(horizontal: 8.0,vertical: 8.0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      flex: 1,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: (selectedNote == false ?
                                  Color(NoteColors[notesdata['noteColor']]?['b']?? c3):
                                    Color(c9)
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(10),
                                child: (
                                  selectedNote == false?
                                  Text(
                                    notesdata['title'][0],
                                    style: TextStyle(
                                      color: Color(c1),
                                      fontSize: 21,
                                    ),
                                  ):
                                  Icon(
                                        Icons.check,
                                        color:Color(c1),
                                        size: 21,
                                  )
                                ),
                              ),
                            )
                          ],
                        )
                    ),
                    Expanded(
                        flex : 5,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              notesdata['title'] != null? notesdata['title'] : "",
                              style: TextStyle(
                                color: Color(c3),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              height: 3,
                            ),
                            Text(
                              notesdata['content'] != null ? notesdata['content'].split("\n")[0] : "",
                              style: TextStyle(
                                color: Color(c7),
                                fontSize: 16,
                                fontWeight: FontWeight.w300,
                              ),
                            )
                          ],
                        )
                    )
                  ],
                ),
              ),

            )
          ),
      );
    }
  }

  class Home extends StatefulWidget{
    @override
    _Home createState() => _Home();

  }

  class _Home extends State<Home> {

    Future<List<Map<String, dynamic>>> _notesFuture = readDatabase();
    List<int> selectedNoteIds = [];

    @override
    void initState() {
      super.initState();
      _notesFuture = readDatabase();
    }

    // Refresh notes after returning from NotesEdit or after deletion
    void refreshNotes() {
      setState(() {
        _notesFuture = readDatabase();
      });
    }

    void handleNoteListLongPress(int id) {
      setState(() {
        if (!selectedNoteIds.contains(id)) {
          selectedNoteIds.add(id);
        }
      });
    }

    void handleNoteListTapAfterSelect(int id) {
      setState(() {
        if (selectedNoteIds.contains(id)) {
          selectedNoteIds.remove(id);
        }
      });
    }

    void handleDelete() async {
      try {
        NotesDatabase notesdb = NotesDatabase();
        await notesdb.initDatabase();
        for (int id in selectedNoteIds) {
          await notesdb.deleteNote(id);
        }
        await notesdb.closeDatabase();
      } catch (e) {
        print("Delete error: $e");
      } finally {
        setState(() {
          selectedNoteIds = [];
        });
        refreshNotes();
      }
    }

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Note App Mk1',
        home: Scaffold(
          backgroundColor: Color(c6),
          appBar: AppBar(
            backgroundColor: const Color(c2),
            automaticallyImplyLeading: false,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            title: const Text(
              'Note App Mk1',
              style: TextStyle(color: Colors.black),
            ),
            actions: [
              if (selectedNoteIds.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete, color: Color(c1)),
                  tooltip: 'Delete',
                  onPressed: handleDelete,
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: 'New Note',
            backgroundColor: const Color(c5),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => NotesEdit(["new", {}])),
              );
              refreshNotes(); // Refresh notes after returning
            },
            child: const Icon(Icons.add, color: Colors.black),
          ),
          body: FutureBuilder<List<Map<String, dynamic>>>(
            future: _notesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(
                      backgroundColor: Color(c3),
                    ));
              } else if (snapshot.hasError) {
                print("Error reading database: ${snapshot.error}");
                return const Center(
                  child: Text(
                    "Error loading notes",
                    style: TextStyle(color: Colors.red),
                  ),
                );
              } else if (snapshot.hasData) {
                List<Map<String, dynamic>> notesData = snapshot.data!;
                if (notesData.isEmpty) {
                  return const Center(child: Text("No notes found"));
                }
                return AllNotesLists(
                  notesData,
                  selectedNoteIds,
                  refreshNotes,
                  handleNoteListLongPress,
                  handleNoteListTapAfterSelect,
                );
              } else {
                return const Center(child: Text("No notes found"));
              }
            },
          ),
        ),
      );
    }
  }
