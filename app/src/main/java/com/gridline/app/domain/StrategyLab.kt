package com.gridline.app.domain

/** Educational what-if model, not live telemetry or a calibrated race forecast. */
object StrategyLab {
    data class Stint(val laps: Int, val baseLapSeconds: Double, val degradationPerLap: Double)
    data class Plan(val stints: List<Stint>, val pitLossSeconds: Double)
    data class Result(val laps: Int, val elapsedSeconds: Double, val pitStops: Int)
    fun evaluate(plan: Plan): Result {
        require(plan.stints.isNotEmpty())
        require(plan.pitLossSeconds.isFinite() && plan.pitLossSeconds >= 0)
        var elapsed = 0.0
        var laps = 0
        for (stint in plan.stints) {
            require(stint.laps in 1..100)
            require(stint.baseLapSeconds.isFinite() && stint.baseLapSeconds > 0)
            require(stint.degradationPerLap.isFinite() && stint.degradationPerLap >= 0)
            val n = stint.laps.toDouble()
            elapsed += n * stint.baseLapSeconds + stint.degradationPerLap * n * (n - 1) / 2
            laps += stint.laps
        }
        val stops = plan.stints.size - 1
        return Result(laps, elapsed + stops * plan.pitLossSeconds, stops)
    }
    fun advantageSeconds(first: Plan, second: Plan): Double {
        val a = evaluate(first)
        val b = evaluate(second)
        require(a.laps == b.laps)
        return b.elapsedSeconds - a.elapsedSeconds
    }
}
