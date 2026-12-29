package com.trackmyworkouts.app

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

// Same palette and card metrics as the iOS app.
val Obsidian = Color(0xFF080707)
val CardElevated = Color(0xFF181415)
val CardSecondary = Color(0xFF292021)
val SignalRed = Color(0xFFF52B30)
val Coral = Color(0xFFFF7061)
val TextPrimary = Color(0xFFFFFFFF)
val TextSecondary = Color(0xD1FFFFFF)
val TextMuted = Color(0x99FFFFFF)
val BorderHairline = Color(0x1FFFFFFF)
val SuccessGreen = Color(0xFF33CC8C)
val AmberWarn = Color(0xFFFFAD2E)
val DangerRed = Color(0xFFFF665C)

val CardCorner = 18.dp
val CardPadding = 16.dp

private val TmwColorScheme = darkColorScheme(
    primary = SignalRed,
    onPrimary = Color.Black,
    secondary = Coral,
    onSecondary = Color.Black,
    background = Obsidian,
    onBackground = TextPrimary,
    surface = CardElevated,
    onSurface = TextPrimary,
    surfaceVariant = CardSecondary,
    onSurfaceVariant = TextSecondary,
    error = DangerRed,
    onError = Color.Black,
    outline = BorderHairline,
)

@Composable
fun TmwTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = TmwColorScheme, content = content)
}

@Composable
fun TmwCard(
    modifier: Modifier = Modifier,
    padding: PaddingValues = PaddingValues(CardPadding),
    content: @Composable ColumnScope.() -> Unit,
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(CardCorner),
        color = CardElevated,
        border = BorderStroke(1.dp, BorderHairline),
    ) {
        Column(modifier = Modifier.padding(padding), content = content)
    }
}

@Composable
fun SectionTitle(text: String, modifier: Modifier = Modifier) {
    Text(
        text = text,
        modifier = modifier,
        color = TextPrimary,
        fontSize = 15.sp,
        fontWeight = FontWeight.SemiBold,
    )
}

@Composable
fun EmptyStateCard(title: String, message: String, modifier: Modifier = Modifier) {
    TmwCard(modifier = modifier) {
        Text(title, color = TextPrimary, fontSize = 16.sp, fontWeight = FontWeight.SemiBold)
        Text(
            text = message,
            color = TextSecondary,
            fontSize = 13.sp,
            modifier = Modifier.padding(top = 6.dp),
        )
    }
}
