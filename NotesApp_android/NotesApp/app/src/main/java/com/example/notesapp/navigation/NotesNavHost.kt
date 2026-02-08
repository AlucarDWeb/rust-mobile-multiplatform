package com.example.notesapp.navigation

import androidx.compose.runtime.Composable
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.navArgument
import com.example.notesapp.ui.screens.CreateNoteScreen
import com.example.notesapp.ui.screens.NoteDetailScreen
import com.example.notesapp.ui.screens.NotesListScreen
import com.example.notesapp.viewmodel.NotesViewModel

@Composable
fun NotesNavHost(
    navController: NavHostController,
    viewModel: NotesViewModel = viewModel()
) {
    NavHost(
        navController = navController,
        startDestination = NavRoutes.NotesList.route
    ) {
        composable(NavRoutes.NotesList.route) {
            NotesListScreen(
                viewModel = viewModel,
                onNoteClick = { noteId ->
                    navController.navigate(NavRoutes.NoteDetail.createRoute(noteId))
                },
                onCreateNote = {
                    navController.navigate(NavRoutes.CreateNote.route)
                }
            )
        }

        composable(NavRoutes.CreateNote.route) {
            CreateNoteScreen(
                viewModel = viewModel,
                onNavigateBack = {
                    navController.popBackStack()
                }
            )
        }

        composable(
            route = NavRoutes.NoteDetail.route,
            arguments = listOf(
                navArgument("noteId") { type = NavType.StringType }
            )
        ) { backStackEntry ->
            val noteId = backStackEntry.arguments?.getString("noteId") ?: return@composable
            NoteDetailScreen(
                noteId = noteId,
                viewModel = viewModel,
                onNavigateBack = {
                    navController.popBackStack()
                }
            )
        }
    }
}
