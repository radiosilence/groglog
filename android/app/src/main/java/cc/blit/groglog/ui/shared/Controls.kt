package cc.blit.groglog.ui.shared

import android.text.format.DateFormat
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilledTonalIconButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.TimePicker
import androidx.compose.material3.rememberTimePickerState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import cc.blit.groglog.model.DayClock
import cc.blit.groglog.model.DayKey
import cc.blit.groglog.ui.theme.GrogLogTheme
import java.time.Instant
import java.time.LocalTime
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle

/** The inset form rows share, so labels line up down a sheet. */
val RowPadding = PaddingValues(horizontal = 16.dp, vertical = 4.dp)

/**
 * Chips for picking one of a few values, wrapping onto further lines as iOS's do, so none is hidden off the edge. An unavailable option stays on the row, greyed out: removing it
 * would leave a gap that reads as a missing feature, with no indication of what the option was. `tint` colours the
 * selected chip, for a row that also serves as a chart's key.
 */
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun <T> ChipRow(
    options: List<T>,
    selected: T,
    onSelect: (T) -> Unit,
    modifier: Modifier = Modifier,
    isEnabled: (T) -> Boolean = { true },
    tint: ((T) -> Color)? = null,
    label: (T) -> String,
) {
    FlowRow(
        modifier.fillMaxWidth().padding(horizontal = 16.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        for (option in options) {
            val isSelected = option == selected
            FilterChip(
                selected = isSelected,
                onClick = { onSelect(option) },
                enabled = isEnabled(option),
                label = { Text(label(option), fontWeight = if (isSelected) FontWeight.SemiBold else null) },
                colors = FilterChipDefaults.filterChipColors(selectedContainerColor = tint?.let { it(option).copy(alpha = 0.24f) } ?: MaterialTheme.colorScheme.secondaryContainer),
            )
        }
    }
}

/** A clock time within a drinking day: 01:30 lands after midnight rather than before the day began. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun TimeRow(label: String, time: Instant, onTimeChange: (Instant) -> Unit, clock: DayClock, day: DayKey, modifier: Modifier = Modifier) {
    var picking by rememberSaveable { mutableStateOf(false) }
    val local = time.atZone(clock.zone).toLocalTime()
    val shown = local.format(DateTimeFormatter.ofLocalizedTime(FormatStyle.SHORT))
    FormRow(label, modifier) {
        TextButton(onClick = { picking = true }, modifier = Modifier.semantics { contentDescription = "$label, $shown" }) {
            Text(shown, style = MaterialTheme.typography.bodyLarge)
        }
    }
    if (picking) {
        val state = rememberTimePickerState(local.hour, local.minute, DateFormat.is24HourFormat(LocalContext.current))
        AlertDialog(
            onDismissRequest = { picking = false },
            confirmButton = {
                TextButton(onClick = {
                    val chosen = time.atZone(clock.zone).with(LocalTime.of(state.hour, state.minute)).toInstant()
                    onTimeChange(clock.resolve(chosen, day))
                    picking = false
                }) { Text("OK") }
            },
            dismissButton = { TextButton(onClick = { picking = false }) { Text("Cancel") } },
            text = { TimePicker(state) },
        )
    }
}

/** A count between bounds, with a button either side. */
@Composable
fun StepperRow(label: String, value: Int, onValueChange: (Int) -> Unit, range: IntRange, modifier: Modifier = Modifier) {
    FormRow(label, modifier) {
        FilledTonalIconButton(onClick = { onValueChange(value - 1) }, enabled = value > range.first) {
            Icon(GrogIcons.Remove, contentDescription = "Fewer")
        }
        FilledTonalIconButton(onClick = { onValueChange(value + 1) }, enabled = value < range.last) {
            Icon(Icons.Filled.Add, contentDescription = "More")
        }
    }
}

/** A label on the left and its control on the right, at least a touch target tall. */
@Composable
fun FormRow(label: String, modifier: Modifier = Modifier, onClick: (() -> Unit)? = null, content: @Composable () -> Unit) {
    Row(
        modifier
            .fillMaxWidth()
            .heightIn(min = 56.dp)
            .then(if (onClick != null) Modifier.clickable(onClick = onClick) else Modifier)
            .padding(RowPadding),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        Text(label, Modifier.weight(1f), style = MaterialTheme.typography.bodyLarge)
        content()
    }
}

@Preview(showBackground = true)
@Composable
private fun ControlsPreview() {
    GrogLogTheme {
        Surface {
            Column {
                ChipRow(listOf("Pint", "Half", "440 ml can"), "Pint", {}) { it }
                NumberRow("Strength", 4.6, Quantity.Strength, {})
                NumberRow("Price", 6.5, Quantity.Money("GBP"), {})
                StepperRow("How many: 2", 2, {}, 1..12)
                TimeRow("At", Instant.now(), {}, DayClock(5), DayClock(5).today)
            }
        }
    }
}
