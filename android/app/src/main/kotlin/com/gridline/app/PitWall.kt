package com.gridline.app

import com.gridline.app.domain.*
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.BinaryMessenger

fun registerPitWall(messenger: BinaryMessenger) {
    MethodChannel(messenger, "com.gridline.app/pit").setMethodCallHandler { call, result ->
        try {
            fun ids(key: String) = call.argument<List<String>>(key)!!
            fun prediction(key: String) = ids(key).let { FanTools.Prediction(it.first(), it.drop(1)) }
            fun plan(key: String) = StrategyLab.Plan(
                call.argument<List<List<Number>>>(key)!!.map {
                    StrategyLab.Stint(it[0].toInt(), it[1].toDouble(), it[2].toDouble())
                }, call.argument<Double>("loss")!!)
            when (call.method) {
                "strategy" -> {
                    val a = plan("a")
                    val b = plan("b")
                    result.success(listOf(StrategyLab.evaluate(a).elapsedSeconds,
                        StrategyLab.evaluate(b).elapsedSeconds, StrategyLab.advantageSeconds(a,b)))
                }
                "score" -> result.success(FanTools.score(prediction("picks"), prediction("actual")))
                "simulate" -> {
                    val drivers = call.argument<Map<String, Int>>("points")!!.map {
                        FanTools.Standing(it.key, it.value)
                    }
                    val scenario = FanTools.Scenario(ids("order"), call.argument<Boolean>("sprint")!!)
                    result.success(FanTools.simulate(drivers, listOf(scenario)).associate { it.driverId to it.points })
                }
                "dna" -> {
                    fun races(key: String) = call.argument<Map<String,List<Number?>>>(key)!!.mapValues { (_, r) ->
                        DriverAnalytics.Race(r[0]?.toInt(), r[1]?.toInt(), r[2]!!.toDouble())
                    }
                    val a = races("a")
                    val b = races("b")
                    fun summary(rows: Collection<DriverAnalytics.Race>) = DriverAnalytics.summarize(rows.toList()).run {
                        listOf(classifiedRaces, wins, podiums, averageFinish, finishDeviation, averagePositionsGained, totalPoints)
                    }
                    val duel = FanTools.rivalry(a.mapValues { it.value.finish ?: 0 }, b.mapValues { it.value.finish ?: 0 })
                    result.success(listOf(summary(a.values), summary(b.values), listOf(duel.firstWins, duel.secondWins, duel.ties)))
                }
                else -> result.notImplemented()
            }
        } catch (e: RuntimeException) {
            result.error("invalid_input", e.message, null)
        }
    }
}
