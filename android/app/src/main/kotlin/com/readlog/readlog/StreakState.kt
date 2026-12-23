package com.readlog.readlog

/** Desde esta hora la racha se marca en riesgo si aún no has leído hoy. */
const val STREAK_RISK_HOUR = 21

enum class StreakState { DONE, RISK, PENDING, BROKEN }

/**
 * Estado de la racha. Las fechas son claves "yyyy-MM-dd" (ver HomeWidgets.dayKey),
 * que se pueden comparar como texto. Es una función pura para poder probarla.
 */
fun streakState(lastDay: String?, today: String, yesterday: String, hour: Int): StreakState {
    if (lastDay == null || lastDay < yesterday) return StreakState.BROKEN
    return when {
        lastDay == today -> StreakState.DONE
        hour >= STREAK_RISK_HOUR -> StreakState.RISK
        else -> StreakState.PENDING
    }
}
