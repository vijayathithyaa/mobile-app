package com.fresherforge.compose.ui.screens

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.SavedStateHandle
import com.fresherforge.compose.data.SituationGuideRepository
import com.fresherforge.compose.ui.state.ScenarioUiState
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update

/**
 * ViewModel preserving search, filter, selected scenario, and perspective lens
 * across configuration changes using SavedStateHandle.
 */
class SituationGuideViewModel(
    application: Application,
    private val savedStateHandle: SavedStateHandle,
) : AndroidViewModel(application) {

    private val repository = SituationGuideRepository(application.applicationContext)

    private val _uiState = MutableStateFlow(
        ScenarioUiState(
            isLoading = true,
            searchQuery = savedStateHandle[KEY_SEARCH] ?: "",
            selectedCategory = savedStateHandle[KEY_CATEGORY] ?: "all",
            selectedScenarioId = savedStateHandle[KEY_SCENARIO_ID],
            selectedPerspective = savedStateHandle[KEY_PERSPECTIVE] ?: "fresher",
        ),
    )
    val uiState: StateFlow<ScenarioUiState> = _uiState.asStateFlow()

    init {
        loadGuides()
    }

    private fun loadGuides() {
        runCatching { repository.loadGuides() }
            .onSuccess { list ->
                _uiState.update { it.copy(isLoading = false, guides = list, errorMessage = null) }
            }
            .onFailure { error ->
                _uiState.update {
                    it.copy(isLoading = false, errorMessage = error.message ?: "Failed to load guides")
                }
            }
    }

    fun onSearchQueryChanged(query: String) {
        savedStateHandle[KEY_SEARCH] = query
        _uiState.update { it.copy(searchQuery = query) }
    }

    fun onCategorySelected(category: String) {
        savedStateHandle[KEY_CATEGORY] = category
        _uiState.update { it.copy(selectedCategory = category) }
    }

    fun onScenarioSelected(id: String?) {
        savedStateHandle[KEY_SCENARIO_ID] = id
        _uiState.update { it.copy(selectedScenarioId = id) }
    }

    fun onPerspectiveSelected(perspective: String) {
        savedStateHandle[KEY_PERSPECTIVE] = perspective
        _uiState.update { it.copy(selectedPerspective = perspective) }
    }

    private companion object {
        const val KEY_SEARCH = "search_query"
        const val KEY_CATEGORY = "selected_category"
        const val KEY_SCENARIO_ID = "selected_scenario_id"
        const val KEY_PERSPECTIVE = "selected_perspective"
    }
}
