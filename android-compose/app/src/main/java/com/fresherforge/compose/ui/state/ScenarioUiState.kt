package com.fresherforge.compose.ui.state

import com.fresherforge.compose.data.SituationGuide

/**
 * Shared UI state contract mirroring FresherForge's Situation Guides filters,
 * search query, active scenario detail sheet, and perspective lens.
 */
data class ScenarioUiState(
    val isLoading: Boolean = false,
    val guides: List<SituationGuide> = emptyList(),
    val searchQuery: String = "",
    val selectedCategory: String = "all",
    val selectedScenarioId: String? = null,
    val selectedPerspective: String = "fresher",
    val errorMessage: String? = null,
) {
    val filteredGuides: List<SituationGuide>
        get() {
            val query = searchQuery.trim().lowercase()
            return guides.filter { guide ->
                val matchesCategory = selectedCategory == "all" ||
                    guide.category.equals(selectedCategory, ignoreCase = true)
                val matchesQuery = query.isEmpty() ||
                    guide.title.lowercase().contains(query) ||
                    guide.summary.lowercase().contains(query) ||
                    guide.context.lowercase().contains(query) ||
                    guide.category.lowercase().contains(query)
                matchesCategory && matchesQuery
            }
        }

    val selectedScenario: SituationGuide?
        get() = selectedScenarioId?.let { id -> guides.firstOrNull { it.id == id } }
}
