package cc.blit.groglog.ui.log

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import cc.blit.groglog.model.DayClock
import cc.blit.groglog.model.DayKey
import cc.blit.groglog.ui.shared.Keypad
import cc.blit.groglog.ui.shared.KeypadEntry
import cc.blit.groglog.ui.shared.Quantity
import cc.blit.groglog.ui.shared.SheetBar
import cc.blit.groglog.ui.shared.TimeRow
import cc.blit.groglog.ui.theme.GrogLogTheme
import java.time.Instant

/** Logs a bare number of units, for when the total is known but not the drinks. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun UnitsSheet(day: DayKey, clock: DayClock, initialTime: Instant, onDismiss: () -> Unit, onLog: (units: Double, time: Instant) -> Unit) {
    ModalBottomSheet(onDismissRequest = onDismiss, sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)) {
        UnitsForm(day, clock, initialTime, onDismiss, onLog)
    }
}

@Composable
private fun UnitsForm(day: DayKey, clock: DayClock, initialTime: Instant, onDismiss: () -> Unit, onLog: (Double, Instant) -> Unit) {
    val quantity = Quantity.Units()
    var entry by rememberSaveable(stateSaver = KeypadEntry.Saver) { mutableStateOf(KeypadEntry(0.0, quantity)) }
    var time by rememberSaveable { mutableStateOf(initialTime) }

    Column(Modifier.verticalScroll(rememberScrollState()).padding(bottom = 16.dp)) {
        SheetBar(
            title = "Units",
            action = "Log",
            onAction = {
                onLog(entry.value(quantity), time)
                onDismiss()
            },
            onCancel = onDismiss,
            enabled = entry.isValid(quantity),
        )
        Keypad("Units", quantity, entry, { entry = it(entry) })
        TimeRow("At", time, { time = it }, clock, day, Modifier.padding(top = 8.dp))
        Text(
            "Counts towards the day like any drink. Use it for totals from another app, or a night you did not log drink by drink.",
            Modifier.padding(horizontal = 16.dp, vertical = 8.dp),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
    }
}

@Preview(showBackground = true)
@Composable
private fun UnitsFormPreview() {
    val clock = DayClock(5)
    GrogLogTheme { Surface { UnitsForm(clock.today, clock, Instant.now(), {}, { _, _ -> }) } }
}
