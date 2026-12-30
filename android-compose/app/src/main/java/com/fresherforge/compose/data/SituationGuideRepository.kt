package com.fresherforge.compose.data

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/**
 * Loads the shared Situation Guides JSON pack from assets/situation_guides.json.
 */
class SituationGuideRepository(private val context: Context) {

    fun loadGuides(): List<SituationGuide> {
        val raw = context.assets.open("situation_guides.json")
            .bufferedReader()
            .use { it.readText() }
        val array = JSONArray(raw)
        return buildList(array.length()) {
            for (i in 0 until array.length()) {
                add(parseGuide(array.getJSONObject(i)))
            }
        }
    }

    private fun parseGuide(obj: JSONObject): SituationGuide {
        val roleplayObj = obj.optJSONObject("roleplay") ?: JSONObject()
        return SituationGuide(
            id = obj.optString("id"),
            title = obj.optString("title"),
            category = obj.optString("category"),
            workModes = obj.optJSONArray("workModes").toStringList(),
            summary = obj.optString("summary"),
            context = obj.optString("context"),
            rationale = obj.optString("rationale"),
            commonMistake = obj.optString("commonMistake"),
            betterResponse = obj.optString("betterResponse"),
            linkedChecklistId = obj.optString("linkedChecklistId"),
            linkedChecklistLabel = obj.optString("linkedChecklistLabel"),
            roleplay = RoleplayData(
                prompt = roleplayObj.optString("prompt"),
                speakerRole = roleplayObj.optString("speakerRole", "Colleague"),
                speakerCue = roleplayObj.optString("speakerCue"),
                recommendedTone = roleplayObj.optString("recommendedTone"),
                estimatedSeconds = roleplayObj.optInt("estimatedSeconds", 20),
                audioCueSteps = roleplayObj.optJSONArray("audioCueSteps").toStringList(),
                sampleScript = roleplayObj.optString("sampleScript"),
                draftOptions = parseDrafts(roleplayObj.optJSONArray("draftOptions")),
                toneKeywords = roleplayObj.optJSONArray("toneKeywords").toStringList(),
            ),
        )
    }

    private fun parseDrafts(arr: JSONArray?): List<RoleplayDraftOption> {
        if (arr == null) return emptyList()
        return buildList(arr.length()) {
            for (i in 0 until arr.length()) {
                val item = arr.getJSONObject(i)
                add(
                    RoleplayDraftOption(
                        label = item.optString("label"),
                        text = item.optString("text"),
                        isRecommended = item.optBoolean("isRecommended"),
                        feedback = item.optString("feedback"),
                    ),
                )
            }
        }
    }

    private fun JSONArray?.toStringList(): List<String> {
        if (this == null) return emptyList()
        return buildList(length()) {
            for (i in 0 until length()) {
                add(optString(i))
            }
        }
    }
}
