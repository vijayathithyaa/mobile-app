package com.fresherforge.compose.ui.screens

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material.icons.outlined.Search
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SegmentedButton
import androidx.compose.material3.SegmentedButtonDefaults
import androidx.compose.material3.SingleChoiceSegmentedButtonRow
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.fresherforge.compose.data.SituationGuide
import com.fresherforge.compose.ui.theme.ForgeAmberAccent
import com.fresherforge.compose.ui.theme.ForgeTealAccent

private val Categories = listOf(
    "all" to "All",
    "meetings" to "Meetings",
    "email" to "Email",
    "slack" to "Slack",
    "feedback" to "Feedback",
)

private val Perspectives = listOf(
    "fresher" to "Fresher",
    "manager" to "Manager",
    "buddy" to "Buddy",
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SituationGuideScreen(
    viewModel: SituationGuideViewModel = viewModel(),
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Text(
                        text = "Situation Guides",
                        fontWeight = FontWeight.ExtraBold,
                    )
                },
            )
        },
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding),
        ) {
            OutlinedTextField(
                value = state.searchQuery,
                onValueChange = viewModel::onSearchQueryChanged,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 20.dp),
                placeholder = { Text("Search meetings, emails, Slack, feedback...") },
                leadingIcon = { Icon(Icons.Outlined.Search, contentDescription = null) },
                trailingIcon = {
                    if (state.searchQuery.isNotEmpty()) {
                        IconButton(onClick = { viewModel.onSearchQueryChanged("") }) {
                            Icon(Icons.Outlined.Close, contentDescription = "Clear search")
                        }
                    }
                },
                singleLine = true,
                shape = RoundedCornerShape(16.dp),
            )

            LazyRow(
                contentPadding = PaddingValues(horizontal = 20.dp, vertical = 12.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                items(Categories, key = { it.first }) { (key, label) ->
                    FilterChip(
                        selected = state.selectedCategory == key,
                        onClick = { viewModel.onCategorySelected(key) },
                        label = { Text(label) },
                    )
                }
            }

            AnimatedContent(
                targetState = state.filteredGuides,
                transitionSpec = { fadeIn() togetherWith fadeOut() },
                label = "guide_list_transition",
            ) { guides ->
                LazyColumn(
                    contentPadding = PaddingValues(start = 20.dp, end = 20.dp, bottom = 28.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp),
                    modifier = Modifier.fillMaxSize(),
                ) {
                    items(guides, key = { it.id }) { guide ->
                        SituationGuideCard(
                            guide = guide,
                            onClick = { viewModel.onScenarioSelected(guide.id) },
                        )
                    }
                }
            }
        }
    }

    val selected = state.selectedScenario
    if (selected != null) {
        ModalBottomSheet(
            onDismissRequest = { viewModel.onScenarioSelected(null) },
            sheetState = sheetState,
        ) {
            ScenarioDetailSheet(
                guide = selected,
                selectedPerspective = state.selectedPerspective,
                onPerspectiveSelected = viewModel::onPerspectiveSelected,
            )
        }
    }
}

@Composable
private fun SituationGuideCard(
    guide: SituationGuide,
    onClick: () -> Unit,
) {
    Card(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick),
        shape = RoundedCornerShape(20.dp),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp),
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            AssistChip(
                onClick = onClick,
                label = { Text(guide.category.replaceFirstChar { it.uppercase() }) },
            )
            Spacer(Modifier.height(6.dp))
            Text(
                text = guide.title,
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold,
            )
            Spacer(Modifier.height(4.dp))
            Text(
                text = guide.summary,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun ScenarioDetailSheet(
    guide: SituationGuide,
    selectedPerspective: String,
    onPerspectiveSelected: (String) -> Unit,
) {
    val rationaleText = when (selectedPerspective) {
        "manager" -> "Manager lens: ${guide.rationale} Reliable habits reduce supervision overhead."
        "buddy" -> "Buddy lens: ${guide.betterResponse}"
        else -> guide.rationale
    }

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 20.dp, vertical = 12.dp),
    ) {
        Text(
            text = guide.title,
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.ExtraBold,
        )
        Spacer(Modifier.height(6.dp))
        Text(
            text = guide.context,
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        Spacer(Modifier.height(14.dp))

        SingleChoiceSegmentedButtonRow(modifier = Modifier.fillMaxWidth()) {
            Perspectives.forEachIndexed { index, (key, label) ->
                SegmentedButton(
                    selected = selectedPerspective == key,
                    onClick = { onPerspectiveSelected(key) },
                    shape = SegmentedButtonDefaults.itemShape(index, Perspectives.size),
                ) {
                    Text(label)
                }
            }
        }
        Spacer(Modifier.height(10.dp))
        AnimatedContent(
            targetState = rationaleText,
            transitionSpec = { fadeIn() togetherWith fadeOut() },
            label = "perspective_transition",
        ) { copy ->
            Text(
                text = copy,
                style = MaterialTheme.typography.bodyMedium,
            )
        }

        Spacer(Modifier.height(16.dp))
        ComparisonBox(
            title = "COMMON MISTAKE",
            text = guide.commonMistake,
            accent = ForgeAmberAccent,
        )
        Spacer(Modifier.height(10.dp))
        ComparisonBox(
            title = "BETTER RESPONSE",
            text = guide.betterResponse,
            accent = ForgeTealAccent,
        )
        Spacer(Modifier.height(24.dp))
    }
}

@Composable
private fun ComparisonBox(
    title: String,
    text: String,
    accent: androidx.compose.ui.graphics.Color,
) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = accent.copy(alpha = 0.12f)),
    ) {
        Row(modifier = Modifier.padding(14.dp)) {
            Column {
                Text(
                    text = title,
                    style = MaterialTheme.typography.labelSmall,
                    color = accent,
                    fontWeight = FontWeight.ExtraBold,
                )
                Spacer(Modifier.height(4.dp))
                Text(text = text, style = MaterialTheme.typography.bodySmall)
            }
        }
    }
}
