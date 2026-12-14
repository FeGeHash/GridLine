package com.gridline.app.domain

/** Descriptive statistics over supplied classified race results, not a pace forecast. */
object DriverAnalytics {
    data class Race(val grid: Int?, val finish: Int?, val points: Double)
    data class Summary(
        val classifiedRaces: Int,
        val wins: Int,
        val podiums: Int,
        val averageFinish: Double?,
        val finishDeviation: Double?,
        val averagePositionsGained: Double?,
        val totalPoints: Double
    )
    fun summarize(races: List<Race>): Summary {
        require(races.all { it.points.isFinite() })
        val finishes = races.mapNotNull { it.finish?.takeIf { p -> p > 0 } }
        val gains = races.mapNotNull { race ->
            val g = race.grid
            val f = race.finish
            if (g != null && f != null && g > 0 && f > 0) g - f else null
        }
        val mean = finishes.takeIf { it.isNotEmpty() }?.average()
        val deviation = mean?.let { m ->
            kotlin.math.sqrt(finishes.map { (it - m) * (it - m) }.average())
        }
        return Summary(finishes.size, finishes.count { it == 1 },
            finishes.count { it <= 3 }, mean, deviation,
            gains.takeIf { it.isNotEmpty() }?.average(), races.sumOf { it.points })
    }
}
