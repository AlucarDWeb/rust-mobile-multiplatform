#[derive(Clone, Debug, serde::Serialize, serde::Deserialize, uniffi::Record)]
pub struct Note {
    pub id: String,
    pub title: String,
    pub content: String,
    pub created_at: i64,
    pub updated_at: i64,
}

#[derive(Clone, Debug, uniffi::Record)]
pub struct CreateNoteInput {
    pub title: String,
    pub content: String,
}

#[derive(Clone, Debug, uniffi::Record)]
pub struct UpdateNoteInput {
    pub title: Option<String>,
    pub content: Option<String>,
}
