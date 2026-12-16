package cc.blit.groglog.ui

import cc.blit.groglog.ui.shared.KeypadEntry
import cc.blit.groglog.ui.shared.Quantity
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class KeypadTests {
    private val pounds = Quantity.Money("GBP")
    private val yen = Quantity.Money("JPY")

    private fun typed(quantity: Quantity, vararg keys: String, over: Double = 0.0) =
        keys.fold(KeypadEntry(over, quantity)) { entry, key -> entry.press(key, quantity) }.value(quantity)

    @Test fun digitsFillFromTheSmallestPlaceUp() {
        assertEquals(4.6, typed(Quantity.Strength, "4", "6"), 0.0)
        assertEquals(1.5, typed(pounds, "1", "5", "0"), 0.0)
        assertEquals(6.0, typed(pounds, "6", "00"), 0.0)
        assertEquals(150.0, typed(yen, "1", "5", "0"), 0.0)
        assertEquals(440.0, typed(Quantity.Millilitres, "4", "4", "0"), 0.0)
    }

    @Test fun theFirstDigitReplacesTheFigureItOpenedOn() {
        assertEquals(5.2, typed(Quantity.Strength, "5", "2", over = 4.6), 0.0)
    }

    /** A strength held to two places must survive being looked at. */
    @Test fun anUntouchedFigureIsNotRounded() {
        assertEquals(4.25, KeypadEntry(4.25, Quantity.Strength).value(Quantity.Strength), 0.0)
    }

    @Test fun deleteTakesTheLastDigitOff() {
        val deleted = KeypadEntry(6.9, pounds).delete()
        assertEquals(0.69, deleted.value(pounds), 0.0)
        assertEquals(6.95, deleted.press("5", pounds).value(pounds), 0.0)
    }

    @Test fun aDigitPastTheMaximumIsIgnored() {
        assertEquals(100.0, typed(Quantity.Strength, "1", "0", "0", "0"), 0.0)
        assertEquals(10.0, typed(Quantity.Strength, "1", "0", "0", "1"), 0.0)
        assertEquals(5.6, typed(Quantity.Units(max = 56.8), "5", "6", "9"), 0.0)
    }

    @Test fun onlySomeFiguresCanBeNothing() {
        assertFalse(KeypadEntry(0.0, Quantity.Strength).isValid(Quantity.Strength))
        assertFalse(KeypadEntry(0.0, Quantity.DailyUnits(canBeZero = false)).isValid(Quantity.DailyUnits(canBeZero = false)))
        assertTrue(KeypadEntry(0.0, Quantity.DailyUnits(canBeZero = true)).isValid(Quantity.DailyUnits(canBeZero = true)))
        assertTrue(KeypadEntry(0.0, pounds).isValid(pounds))
    }
}
