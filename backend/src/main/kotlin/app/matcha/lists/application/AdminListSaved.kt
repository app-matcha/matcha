package app.matcha.lists.application

data class AdminListSaved(
    val status: String,
    val issues: List<String>,
    val list: AdminListView,
)
