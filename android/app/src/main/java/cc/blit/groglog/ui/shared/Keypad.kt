package cc.blit.groglog.ui.shared

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.text.TextAutoSize
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.Backspace
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.Saver
import androidx.compose.runtime.saveable.listSaver
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import cc.blit.groglog.model.money
import cc.blit.groglog.ui.theme.GrogLogTheme
import java.text.NumberFormat
import java.util.Currency
import kotlin.math.pow

/** What a figure measures, which sets how the keypad takes it and how it is shown. */
sealed interface Quantity {
    data object Strength : Quantity

    /** Units of alcohol, up to as many as the drink could hold. */
    data class Units(val max: Double = 999.9) : Quantity

    data class DailyUnits(val canBeZero: Boolean) : Quantity
    data object Millilitres : Quantity

    /** An amount in a currency, by its code. */
    data class Money(val currency: String) : Quantity

    val decimals: Int
        get() = when (this) {
            Strength, is Units, is DailyUnits -> 1
            Millilitres -> 0
            // Two for pence and cents, none for yen and won, which have no minor unit.
            is Money -> runCatching { Currency.getInstance(currency).defaultFractionDigits }.getOrNull()?.coerceAtLeast(0) ?: 2
        }

    val maximum: Double
        get() = when (this) {
            Strength -> 100.0
            is Units -> max
            is DailyUnits -> 999.9
            Millilitres -> 9_999.0
            is Money -> 999_999_999 / scale
        }

    /** A drink can be free and a goal can be to stop, but a drink has a size and a strength. */
    val allowsZero: Boolean
        get() = when (this) {
            is Money -> true
            is DailyUnits -> canBeZero
            Strength, is Units, Millilitres -> false
        }

    /** Keypad steps per whole one: 100 for pounds in pence, 10 for tenths of a unit. */
    val scale: Double get() = 10.0.pow(decimals)

    /** The figure without its unit. Money carries its symbol, which goes before or after depending on the locale. */
    fun figure(value: Double): String = when (this) {
        is Money -> value.money(currency)
        else -> NumberFormat.getNumberInstance().apply {
            minimumFractionDigits = decimals
            maximumFractionDigits = decimals
        }.format(value)
    }

    val suffix: String
        get() = when (this) {
            Strength -> "% ABV"
            is Units -> " u"
            is DailyUnits -> " u/day"
            Millilitres -> " ml"
            is Money -> ""
        }

    fun text(value: Double): String = figure(value) + suffix
}

/**
 * A figure being keyed in. Digits fill from the smallest place up, as on a card terminal, so 4, 6 is 4.6% and 6, 5, 0 is
 * £6.50 without a decimal point. The first digit replaces the figure it opened on, and until a key is pressed that figure
 * is kept as it was, unrounded.
 */
data class KeypadEntry(private val original: Double, private val steps: Long, val isEdited: Boolean = false) {
    constructor(value: Double, quantity: Quantity) : this(value, Math.round(value * quantity.scale))

    fun value(quantity: Quantity): Double = if (isEdited) steps / quantity.scale else original

    /** Adds a digit at the end, or "00". One that would take the figure past its maximum is ignored. */
    fun press(key: String, quantity: Quantity): KeypadEntry {
        val next = ((if (isEdited) "$steps" else "") + key).toLong()
        return if (next <= quantity.maximum * quantity.scale + 0.001) copy(steps = next, isEdited = true) else this
    }

    fun delete(): KeypadEntry = copy(steps = steps / 10, isEdited = true)

    fun isValid(quantity: Quantity): Boolean = quantity.allowsZero || value(quantity) > 0

    companion object {
        val Saver: Saver<KeypadEntry, Any> = listSaver(
            save = { listOf(it.original, it.steps, it.isEdited) },
            restore = { KeypadEntry(it[0] as Double, it[1] as Long, it[2] as Boolean) },
        )
    }
}

/**
 * The figure being keyed in, large, over the keys that change it. The keys are the app's own: there is no text field, so
 * no cursor to place. `onChange` is given the change rather than the result, so two taps landing in one frame both count.
 */
@Composable
fun Keypad(label: String, quantity: Quantity, entry: KeypadEntry, onChange: ((KeypadEntry) -> KeypadEntry) -> Unit, modifier: Modifier = Modifier) {
    val haptics = LocalHapticFeedback.current
    val change = { edit: (KeypadEntry) -> KeypadEntry ->
        haptics.performHapticFeedback(HapticFeedbackType.KeyboardTap)
        onChange(edit)
    }
    Column(modifier.fillMaxWidth().padding(horizontal = 16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        val value = entry.value(quantity)
        Row(
            Modifier
                .fillMaxWidth()
                .padding(vertical = 12.dp)
                .clearAndSetSemantics {
                    contentDescription = "$label, ${quantity.text(value)}"
                    liveRegion = LiveRegionMode.Polite
                },
            horizontalArrangement = Arrangement.spacedBy(6.dp, Alignment.CenterHorizontally),
        ) {
            // The figure it opened on is dimmed, since the next digit replaces it.
            val color = if (entry.isEdited) MaterialTheme.colorScheme.onSurface else MaterialTheme.colorScheme.onSurfaceVariant
            BasicText(
                quantity.figure(value),
                Modifier.weight(1f, fill = false).alignByBaseline(),
                style = MaterialTheme.typography.displayLarge.copy(color = color, fontWeight = FontWeight.Bold, fontFeatureSettings = "tnum"),
                maxLines = 1,
                autoSize = TextAutoSize.StepBased(minFontSize = 20.sp, maxFontSize = MaterialTheme.typography.displayLarge.fontSize),
            )
            if (quantity.suffix.isNotEmpty()) {
                Text(quantity.suffix.trim(), Modifier.alignByBaseline(), style = MaterialTheme.typography.titleLarge, color = MaterialTheme.colorScheme.onSurfaceVariant, maxLines = 1)
            }
        }
        for (row in listOf("123", "456", "789")) {
            KeyRow {
                for (digit in row) DigitKey("$digit", Modifier.weight(1f)) { change { it.press("$digit", quantity) } }
            }
        }
        KeyRow {
            if (quantity.decimals == 2) {
                DigitKey("00", Modifier.weight(1f)) { change { it.press("00", quantity) } }
            } else {
                Spacer(Modifier.weight(1f))
            }
            DigitKey("0", Modifier.weight(1f)) { change { it.press("0", quantity) } }
            Key({ change { it.delete() } }, Modifier.weight(1f)) {
                Icon(Icons.AutoMirrored.Outlined.Backspace, contentDescription = "Delete")
            }
        }
    }
}

@Composable
private fun KeyRow(content: @Composable RowScope.() -> Unit) {
    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp), content = content)
}

@Composable
private fun DigitKey(digits: String, modifier: Modifier, onClick: () -> Unit) {
    Key(onClick, modifier) { Text(digits, style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Medium) }
}

@Composable
private fun Key(onClick: () -> Unit, modifier: Modifier, content: @Composable () -> Unit) {
    TextButton(
        onClick = onClick,
        modifier = modifier.heightIn(min = 56.dp),
        shape = RoundedCornerShape(16.dp),
        colors = ButtonDefaults.textButtonColors(
            containerColor = MaterialTheme.colorScheme.surfaceContainerHighest,
            contentColor = MaterialTheme.colorScheme.onSurface,
        ),
    ) { content() }
}

/**
 * A labelled figure that opens the keypad when tapped. The value changes once, when the keypad is done with, so whatever
 * follows from it never sees a half-typed number.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun NumberRow(label: String, value: Double, quantity: Quantity, onChange: (Double) -> Unit, modifier: Modifier = Modifier) {
    var editing by rememberSaveable { mutableStateOf(false) }
    val shown = quantity.text(value)
    FormRow(label, modifier) {
        Surface(
            onClick = { editing = true },
            modifier = Modifier.semantics { contentDescription = "$label, $shown" },
            shape = CircleShape,
            color = MaterialTheme.colorScheme.surfaceContainerHighest,
        ) {
            Text(
                shown,
                Modifier.padding(horizontal = 16.dp, vertical = 10.dp).clearAndSetSemantics {},
                style = MaterialTheme.typography.bodyLarge,
            )
        }
    }
    if (editing) {
        ModalBottomSheet(onDismissRequest = { editing = false }, sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)) {
            KeypadForm(label, quantity, value, onCancel = { editing = false }) {
                onChange(it)
                editing = false
            }
        }
    }
}

@Composable
private fun KeypadForm(label: String, quantity: Quantity, value: Double, onCancel: () -> Unit, onDone: (Double) -> Unit) {
    var entry by rememberSaveable(stateSaver = KeypadEntry.Saver) { mutableStateOf(KeypadEntry(value, quantity)) }
    Column(Modifier.verticalScroll(rememberScrollState()).padding(bottom = 16.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Text(label, Modifier.semantics { heading() }, style = MaterialTheme.typography.titleMedium, textAlign = TextAlign.Center)
        Keypad(label, quantity, entry, { entry = it(entry) })
        // Beneath the keys, where the thumb already is.
        Button(
            // Left alone, the figure is not written back: one worked out from another would return slightly different.
            onClick = { if (entry.isEdited) onDone(entry.value(quantity)) else onCancel() },
            enabled = entry.isValid(quantity),
            modifier = Modifier.fillMaxWidth().padding(start = 16.dp, end = 16.dp, top = 16.dp).heightIn(min = 56.dp),
        ) { Text("Done", style = MaterialTheme.typography.titleMedium) }
        TextButton(onClick = onCancel, modifier = Modifier.padding(top = 4.dp)) { Text("Cancel") }
    }
}

@Preview(showBackground = true)
@Composable
private fun KeypadPreview() {
    GrogLogTheme { Surface { KeypadForm("Price", Quantity.Money("GBP"), 6.5, {}, {}) } }
}
