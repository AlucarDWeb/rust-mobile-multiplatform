uniffi::setup_scaffolding!();
mod error;
mod manager;
mod models;
mod utils;

pub use error::NotesError;
pub use manager::NotesManager;
pub use models::{CreateNoteInput, Note, UpdateNoteInput};
