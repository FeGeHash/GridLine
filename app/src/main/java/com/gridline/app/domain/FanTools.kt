package com.gridline.app.domain

/** Local-only fan tools; no network or paid service required. */
object FanTools {
    private val racePoints = listOf(25, 18, 15, 12, 10, 8, 6, 4, 2, 1)
    private val sprintPoints = listOf(8, 7, 6, 5, 4, 3, 2, 1)

    data class Standing(val driverId: String, val points: Int)
    data class Scenario(val finishOrder: List<String>, val sprint: Boolean = false)
    data class Prediction(val pole: String?, val podium: List<String>)
    data class Rivalry(val firstWins: Int, val secondWins: Int, val ties: Int)

    /** Full-distance standard points only; excludes penalties and countback. */
    fun simulate(current: List<Standing>, scenarios: List<Scenario>): List<Standing> {
        require(current.map { it.driverId }.distinct().size == current.size)
        val totals = current.associate { it.driverId to it.points }.toMutableMap()
        scenarios.forEach { scenario ->
            require(scenario.finishOrder.distinct().size == scenario.finishOrder.size)
            val points = if (scenario.sprint) sprintPoints else racePoints
            scenario.finishOrder.forEachIndexed { index, id ->
                totals[id] = (totals[id] ?: 0) + (points.getOrNull(index) ?: 0)
            }
        }
        return totals.map { Standing(it.key, it.value) }
            .sortedWith(compareByDescending<Standing> { it.points }.thenBy { it.driverId })
    }

    /** Three points for exact podium position, one for a misplaced podium pick,
     * and three for correct pole. No wagering or monetary rewards. */
    fun score(prediction: Prediction, actual: Prediction): Int {
        require(prediction.podium.size <= 3 && actual.podium.size <= 3)
        require(prediction.podium.distinct().size == prediction.podium.size)
        require(actual.podium.distinct().size == actual.podium.size)
        val pole = if (prediction.pole != null && prediction.pole == actual.pole) 3 else 0
        return pole + prediction.podium.mapIndexed { index, id ->
            when {
                actual.podium.getOrNull(index) == id -> 3
                id in actual.podium -> 1
                else -> 0
            }
        }.sum()
    }

    /** Only sessions with a classified position for both drivers are compared. */
    fun rivalry(first: Map<String, Int>, second: Map<String, Int>): Rivalry {
        var a = 0
        var b = 0
        var ties = 0
        for (session in first.keys.intersect(second.keys)) {
            val x = first.getValue(session)
            val y = second.getValue(session)
            if (x <= 0 || y <= 0) continue
            when {
                x < y -> a++
                y < x -> b++
                else -> ties++
            }
        }
        return Rivalry(a, b, ties)
    }
}
