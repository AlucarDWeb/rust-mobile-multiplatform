use std::collections::HashMap;
use std::sync::Arc;
use tokio::sync::RwLock;
use uuid::Uuid;

use crate::error::NotesError;
use crate::models::{CreateNoteInput, Note, UpdateNoteInput};
use crate::utils::current_timestamp;

#[derive(uniffi::Object)]
pub struct NotesManager {
    notes: Arc<RwLock<HashMap<String, Note>>>,
}

impl Default for NotesManager {
    fn default() -> Self {
        Self {
            notes: Arc::new(RwLock::new(HashMap::new())),
        }
    }
}

#[uniffi::export]
impl NotesManager {
    #[uniffi::constructor]
    pub fn new() -> Arc<Self> {
        Arc::new(Self {
            notes: Arc::new(RwLock::new(HashMap::new())),
        })
    }

    pub async fn create_note(&self, input: CreateNoteInput) -> Result<Note, NotesError> {
        if input.title.trim().is_empty() {
            return Err(NotesError::InvalidData);
        }

        let now = current_timestamp();
        let note = Note {
            id: Uuid::new_v4().to_string(),
            title: input.title,
            content: input.content,
            created_at: now,
            updated_at: now,
        };

        let mut notes = self.notes.write().await;
        notes.insert(note.id.clone(), note.clone());

        Ok(note)
    }

    pub async fn get_note(&self, id: String) -> Result<Note, NotesError> {
        let notes = self.notes.read().await;
        notes.get(&id).cloned().ok_or(NotesError::NoteNotFound)
    }

    pub async fn list_notes(&self) -> Result<Vec<Note>, NotesError> {
        let notes = self.notes.read().await;
        let mut all_notes: Vec<Note> = notes.values().cloned().collect();

        all_notes.sort_by(|a, b| b.updated_at.cmp(&a.updated_at));

        Ok(all_notes)
    }

    pub async fn update_note(
        &self,
        id: String,
        input: UpdateNoteInput,
    ) -> Result<Note, NotesError> {
        let mut notes = self.notes.write().await;

        let note = notes.get_mut(&id).ok_or(NotesError::NoteNotFound)?;

        if let Some(title) = input.title {
            if title.trim().is_empty() {
                return Err(NotesError::InvalidData);
            }
            note.title = title;
        }

        if let Some(content) = input.content {
            note.content = content;
        }

        note.updated_at = current_timestamp();

        Ok(note.clone())
    }

    pub async fn delete_note(&self, id: String) -> Result<(), NotesError> {
        let mut notes = self.notes.write().await;
        notes.remove(&id).ok_or(NotesError::NoteNotFound)?;
        Ok(())
    }

    pub async fn search_notes(&self, query: String) -> Result<Vec<Note>, NotesError> {
        let notes = self.notes.read().await;
        let query_lower = query.to_lowercase();

        let mut results: Vec<Note> = notes
            .values()
            .filter(|note| {
                note.title.to_lowercase().contains(&query_lower)
                    || note.content.to_lowercase().contains(&query_lower)
            })
            .cloned()
            .collect();

        results.sort_by(|a, b| b.updated_at.cmp(&a.updated_at));

        Ok(results)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn test_create_note() {
        let manager = NotesManager::new();
        let result = manager
            .create_note(CreateNoteInput {
                title: "Test Note".to_string(),
                content: "This is a test".to_string(),
            })
            .await;

        assert!(result.is_ok());
        let note = result.unwrap();
        assert_eq!(note.title, "Test Note");
        assert_eq!(note.content, "This is a test");
    }

    #[tokio::test]
    async fn test_update_note() {
        let manager = NotesManager::new();
        let note = manager
            .create_note(CreateNoteInput {
                title: "Original".to_string(),
                content: "Content".to_string(),
            })
            .await
            .unwrap();

        let updated = manager
            .update_note(
                note.id.clone(),
                UpdateNoteInput {
                    title: Some("Updated".to_string()),
                    content: None,
                },
            )
            .await
            .unwrap();

        assert_eq!(updated.title, "Updated");
        assert_eq!(updated.content, "Content");
    }

    #[tokio::test]
    async fn test_search_notes() {
        let manager = NotesManager::new();
        manager
            .create_note(CreateNoteInput {
                title: "Rust by the way".to_string(),
                content: "Learning Rust".to_string(),
            })
            .await
            .unwrap();
        manager
            .create_note(CreateNoteInput {
                title: "Rust Guide".to_string(),
                content: "Learning Rust".to_string(),
            })
            .await
            .unwrap();

        let results = manager.search_notes("Rust".to_string()).await.unwrap();
        assert_eq!(results.len(), 2);

        let results = manager.search_notes("Guide".to_string()).await.unwrap();
        assert_eq!(results.len(), 1);
        assert_eq!(results[0].title, "Rust Guide");
    }
}
