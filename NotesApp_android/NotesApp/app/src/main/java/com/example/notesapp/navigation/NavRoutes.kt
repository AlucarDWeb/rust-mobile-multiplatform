package com.example.notesapp.navigation

sealed class NavRoutes(val route: String) {
    data object NotesList : NavRoutes("notes_list")
    data object CreateNote : NavRoutes("create_note")
    data object NoteDetail : NavRoutes("note_detail/{noteId}") {
        fun createRoute(noteId: String) = "note_detail/$noteId"
    }
}
