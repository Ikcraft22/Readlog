package com.readlog.readlog

import org.junit.Assert.assertEquals
import org.junit.Test

class StreakStateTest {
    private val today = "2026-12-22"
    private val yesterday = "2026-12-21"

    private fun state(lastDay: String?, hour: Int) = streakState(lastDay, today, yesterday, hour)

    @Test
    fun leidoHoyEsDone() {
        assertEquals(StreakState.DONE, state(today, 8))
    }

    @Test
    fun leidoHoyEsDoneAunqueSeaTarde() {
        assertEquals(StreakState.DONE, state(today, 23))
    }

    @Test
    fun leidoAyerAntesDeLas21EsPending() {
        assertEquals(StreakState.PENDING, state(yesterday, 20))
    }

    @Test
    fun leidoAyerDesdeLas21EsRisk() {
        assertEquals(StreakState.RISK, state(yesterday, STREAK_RISK_HOUR))
    }

    @Test
    fun leidoAyerJustoDespuesDeMedianocheEsPending() {
        assertEquals(StreakState.PENDING, state(yesterday, 0))
    }

    @Test
    fun leidoAntesDeAyerEsBroken() {
        assertEquals(StreakState.BROKEN, state("2026-12-20", 12))
    }

    @Test
    fun sinActividadEsBroken() {
        assertEquals(StreakState.BROKEN, state(null, 22))
    }

    @Test
    fun cambioDeMesYAnioSeComparaBien() {
        val result = streakState("2026-12-31", "2027-01-01", "2026-12-31", 10)
        assertEquals(StreakState.PENDING, result)
    }
}
