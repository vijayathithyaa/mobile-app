package com.fresherforge.compose

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import com.fresherforge.compose.ui.screens.SituationGuideScreen
import com.fresherforge.compose.ui.theme.FresherForgeTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            FresherForgeTheme {
                SituationGuideScreen()
            }
        }
    }
}
