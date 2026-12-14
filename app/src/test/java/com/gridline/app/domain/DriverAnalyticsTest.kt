package com.gridline.app.domain

import org.junit.Assert.*
import org.junit.Test

class DriverAnalyticsTest {
    @Test fun summarizesClassifiedResults() {
        val result = DriverAnalytics.summarize(listOf(
            DriverAnalytics.Race(5, 1, 25.0),
            DriverAnalytics.Race(2, 3, 15.0),
            DriverAnalytics.Race(4, null, 0.0)
        ))
        assertEquals(2, result.classifiedRaces)
        assertEquals(1, result.wins)
        assertEquals(2, result.podiums)
        assertEquals(2.0, result.averageFinish!!, 0.001)
        assertEquals(1.0, result.finishDeviation!!, 0.001)
        assertEquals(1.5, result.averagePositionsGained!!, 0.001)
        assertEquals(40.0, result.totalPoints, 0.001)
    }
    @Test fun emptyResultsDoNotInventStatistics() {
        val result = DriverAnalytics.summarize(emptyList())
        assertEquals(0, result.classifiedRaces)
        assertNull(result.averageFinish)
        assertNull(result.finishDeviation)
        assertNull(result.averagePositionsGained)
    }
}
