package com.gridline.app.util

import java.time.*
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle
import java.util.Locale

/**
 * Extension functions for date/time and formatting.
 */

/**
 * Formats an ISO date string (YYYY-MM-DD) to a human-readable date.
 */
fun String.formatRaceDate(): String {
    return try {
        val date = LocalDate.parse(this)
        date.format(DateTimeFormatter.ofPattern("dd MMM yyyy", Locale.ENGLISH))
    } catch (e: Exception) {
        this
    }
}

/**
 * Formats an ISO date string to short format (e.g., "15 Mar").
 */
fun String.formatShortDate(): String {
    return try {
        val date = LocalDate.parse(this)
        date.format(DateTimeFormatter.ofPattern("dd MMM", Locale.ENGLISH))
    } catch (e: Exception) {
        this
    }
}

/**
 * Converts UTC time string (HH:mm:ss) to local time (HH:mm).
 */
fun String.utcToLocalTime(): String {
    return try {
        val timeParts = this.split(":")
        val utcTime = LocalTime.of(
            timeParts[0].toInt(),
            timeParts[1].toInt()
        )
        val utcDateTime = LocalDateTime.of(LocalDate.now(), utcTime)
        val zonedUtc = utcDateTime.atZone(ZoneId.of("UTC"))
        val localZoned = zonedUtc.withZoneSameInstant(ZoneId.systemDefault())
        localZoned.format(DateTimeFormatter.ofPattern("HH:mm"))
    } catch (e: Exception) {
        this
    }
}

/**
 * Combines date and time strings into a full datetime and converts to local time.
 */
fun formatSessionDateTime(date: String, time: String?): String {
    val formattedDate = date.formatShortDate()
    val formattedTime = time?.utcToLocalTime() ?: ""
    return if (formattedTime.isNotEmpty()) "$formattedDate · $formattedTime"
    else formattedDate
}

/**
 * Calculates countdown string from now to a target date+time (UTC).
 * Returns null if the target is in the past.
 */
fun calculateCountdown(targetDate: String, targetTime: String?): String? {
    return try {
        val date = LocalDate.parse(targetDate)
        val time = if (targetTime != null) {
            val parts = targetTime.split(":")
            LocalTime.of(parts[0].toInt(), parts[1].toInt())
        } else {
            LocalTime.of(14, 0) // Default 14:00 UTC if no time
        }

        val targetDateTime = LocalDateTime.of(date, time).atZone(ZoneId.of("UTC"))
            .withZoneSameInstant(ZoneId.systemDefault())
        val now = ZonedDateTime.now(ZoneId.systemDefault())

        if (targetDateTime.isBefore(now)) return null

        val duration = Duration.between(now, targetDateTime)
        val days = duration.toDays()
        val hours = duration.toHours() % 24
        val minutes = duration.toMinutes() % 60

        when {
            days > 0 -> "${days}d ${hours}h ${minutes}m"
            hours > 0 -> "${hours}h ${minutes}m"
            else -> "${minutes}m"
        }
    } catch (e: Exception) {
        null
    }
}

/**
 * Formats a Double points value to remove unnecessary decimals.
 */
fun Double.formatPoints(): String {
    return if (this == this.toLong().toDouble()) {
        this.toLong().toString()
    } else {
        String.format("%.1f", this)
    }
}

/**
 * Returns ordinal suffix for a position number (1st, 2nd, 3rd, etc.)
 */
fun Int.toOrdinal(): String {
    val suffix = when {
        this % 100 in 11..13 -> "th"
        this % 10 == 1 -> "st"
        this % 10 == 2 -> "nd"
        this % 10 == 3 -> "rd"
        else -> "th"
    }
    return "$this$suffix"
}
