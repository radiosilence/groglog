package cc.blit.groglog.ui.day

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import cc.blit.groglog.model.money
import cc.blit.groglog.ui.shared.Keypad
import cc.blit.groglog.ui.shared.KeypadEntry
import cc.blit.groglog.ui.shared.Quantity
import cc.blit.groglog.ui.shared.SheetBar
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.height

/** A day's spend set in one go, for a night when the total is known but not each round. Cleared, it falls back to what the drinks add up to. */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
internal fun SpendSheet(derived: Double, override: Double?, currency: String, onSave: (Double?) -> Unit, onDismiss: () -> Unit) {
    val quantity = Quantity.Money(currency)
    var entry by rememberSaveable(stateSaver = KeypadEntry.Saver) { mutableStateOf(KeypadEntry(override ?: derived, quantity)) }
    ModalBottomSheet(onDismissRequest = onDismiss, sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)) {
        SheetBar(title = "Spent", action = "Save", onAction = { onSave(entry.value(quantity)) }, onCancel = onDismiss)
        Column(Modifier.verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Keypad("Spent", quantity, entry, { entry = it(entry) })
            Text(
                "Stands in for what the drinks add up to. Units and calories are unaffected.",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(horizontal = 16.dp),
            )
            if (override != null) {
                TextButton(onClick = { onSave(null) }, modifier = Modifier.padding(horizontal = 4.dp)) { Text("Back to drink prices", color = MaterialTheme.colorScheme.error) }
                Text(
                    "The drinks logged come to ${derived.money(currency)}.",
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.padding(horizontal = 16.dp),
                )
            }
            Spacer(Modifier.height(16.dp))
        }
    }
}
