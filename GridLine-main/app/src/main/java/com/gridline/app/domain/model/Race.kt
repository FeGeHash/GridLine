package com.gridline.app.domain.model

/**
 * Domain model representing an F1 race event.
 */
data class Race(
    val season: String,
    val round: Int,
    val raceName: String,
    val circuit: Circuit,
    val date: String,         // YYYY-MM-DD
    val time: String?,        // HH:MM:SS in UTC
    val sessions: List<Session> = emptyList(),
    val url: String? = null
) {
    /**
     * Returns the race start time as an ISO-8601 string.
     */
    val startDateTimeIso: String?
        get() = if (time != null) "${date}T${time}Z" else "${date}T00:00:00Z"
}

/**
 * Represents a circuit/track.
 */
data class Circuit(
    val circuitId: String,
    val circuitName: String,
    val locality: String?,
    val country: String?,
    val lat: Double? = null,
    val lng: Double? = null,
    val url: String? = null
) {
    val location: String
        get() = listOfNotNull(locality, country).joinToString(", ")
}
