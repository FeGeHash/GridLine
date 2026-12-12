package com.gridline.app.domain.model

/**
 * Represents a session within a race weekend.
 */
data class Session(
    val type: SessionType,
    val date: String,    // YYYY-MM-DD
    val time: String?    // HH:MM:SS in UTC
) {
    val startDateTimeIso: String?
        get() = if (time != null) "${date}T${time}Z" else "${date}T00:00:00Z"
}

enum class SessionType(val displayName: String, val shortName: String) {
    PRACTICE_1("Practice 1", "FP1"),
    PRACTICE_2("Practice 2", "FP2"),
    PRACTICE_3("Practice 3", "FP3"),
    SPRINT_QUALIFYING("Sprint Qualifying", "SQ"),
    SPRINT("Sprint", "SPR"),
    QUALIFYING("Qualifying", "Q"),
    RACE("Race", "RACE")
}
