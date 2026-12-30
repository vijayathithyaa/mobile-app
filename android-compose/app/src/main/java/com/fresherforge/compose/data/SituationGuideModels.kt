package com.fresherforge.compose.data

/**
 * Kotlin models mirroring Source-Code/assets/data/situation_guides.json so
 * both Flutter and Jetpack Compose consume identical content packs.
 */
data class RoleplayDraftOption(
    val label: String,
    val text: String,
    val isRecommended: Boolean,
    val feedback: String,
)

data class RoleplayData(
    val prompt: String,
    val speakerRole: String,
    val speakerCue: String,
    val recommendedTone: String,
    val estimatedSeconds: Int,
    val audioCueSteps: List<String>,
    val sampleScript: String,
    val draftOptions: List<RoleplayDraftOption>,
    val toneKeywords: List<String>,
)

data class SituationGuide(
    val id: String,
    val title: String,
    val category: String,
    val workModes: List<String>,
    val summary: String,
    val context: String,
    val rationale: String,
    val commonMistake: String,
    val betterResponse: String,
    val linkedChecklistId: String,
    val linkedChecklistLabel: String,
    val roleplay: RoleplayData,
)
