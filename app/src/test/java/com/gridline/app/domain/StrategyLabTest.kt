package com.gridline.app.domain

import org.junit.Assert.assertEquals
import org.junit.Test

class StrategyLabTest {
    private val tyres = StrategyLab.Stint(10, 90.0, 0.1)
    private val oneStop = StrategyLab.Plan(listOf(tyres, tyres), 20.0)

    @Test fun resetsWearAndChargesOnePitLoss() {
        val noStop = StrategyLab.Plan(listOf(tyres.copy(laps = 20)), 20.0)
        val result = StrategyLab.evaluate(oneStop)
        assertEquals(20, result.laps)
        assertEquals(1, result.pitStops)
        assertEquals(1829.0, result.elapsedSeconds, 0.001)
        assertEquals(10.0, StrategyLab.advantageSeconds(noStop, oneStop), 0.001)
    }

    @Test(expected = IllegalArgumentException::class)
    fun rejectsUnequalDistances() {
        StrategyLab.advantageSeconds(oneStop, StrategyLab.Plan(listOf(tyres), 20.0))
    }
}
