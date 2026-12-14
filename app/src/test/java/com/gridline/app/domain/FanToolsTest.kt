package com.gridline.app.domain

import org.junit.Assert.assertEquals
import org.junit.Test

class FanToolsTest {
    @Test fun raceAndSprintPointsAreCombined() {
        val result = FanTools.simulate(
            listOf(FanTools.Standing("a", 10), FanTools.Standing("b", 20)),
            listOf(FanTools.Scenario(listOf("a", "b")), FanTools.Scenario(listOf("b", "a"), true))
        )
        assertEquals(listOf(FanTools.Standing("b", 46), FanTools.Standing("a", 42)), result)
    }

    @Test fun predictionsRewardCorrectPositionsAndPole() {
        assertEquals(8, FanTools.score(
            FanTools.Prediction("a", listOf("a", "c", "b")),
            FanTools.Prediction("a", listOf("a", "b", "c"))
        ))
    }

    @Test fun rivalryIgnoresMissingAndInvalidClassifications() {
        assertEquals(FanTools.Rivalry(1, 1, 1), FanTools.rivalry(
            mapOf("r1" to 1, "r2" to 4, "r3" to 2, "r4" to 0),
            mapOf("r1" to 2, "r2" to 3, "r3" to 2, "r4" to 1, "r5" to 1)
        ))
    }
}
