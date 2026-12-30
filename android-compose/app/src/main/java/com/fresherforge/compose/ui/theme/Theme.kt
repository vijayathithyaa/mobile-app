package com.fresherforge.compose.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

// Shared FresherForge Material 3 tokens (mirrored from Flutter AppTheme).
val ForgeIndigoSeed = Color(0xFF2C4B7C)
val ForgeAmberAccent = Color(0xFFD97736)
val ForgeTealAccent = Color(0xFF1F7A6F)

private val LightColorScheme = lightColorScheme(
    primary = ForgeIndigoSeed,
    onPrimary = Color.White,
    primaryContainer = Color(0xFFD7E3F7),
    onPrimaryContainer = Color(0xFF0E203B),
    secondary = ForgeTealAccent,
    onSecondary = Color.White,
    tertiary = ForgeAmberAccent,
    background = Color(0xFFF6F7FB),
    surface = Color.White,
)

private val DarkColorScheme = darkColorScheme(
    primary = Color(0xFFA7C4F2),
    onPrimary = Color(0xFF0E203B),
    primaryContainer = Color(0xFF1F385E),
    onPrimaryContainer = Color(0xFFD7E3F7),
    secondary = Color(0xFF66C7BA),
    tertiary = Color(0xFFF2A46F),
    background = Color(0xFF0F131A),
    surface = Color(0xFF181E29),
)

@Composable
fun FresherForgeTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    content: @Composable () -> Unit,
) {
    MaterialTheme(
        colorScheme = if (darkTheme) DarkColorScheme else LightColorScheme,
        content = content,
    )
}
