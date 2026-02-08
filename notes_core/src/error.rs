#[derive(Debug, thiserror::Error, uniffi::Error)]
pub enum NotesError {
    #[error("Note not found")]
    NoteNotFound,
    #[error("Invalid data")]
    InvalidData,
    #[error("Storage error")]
    StorageError,
}
