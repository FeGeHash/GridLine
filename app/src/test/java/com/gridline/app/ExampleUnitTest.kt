package com.gridline.app

import com.gridline.app.domain.model.*
import com.gridline.app.util.calculateCountdown
import com.gridline.app.util.formatPoints
import com.gridline.app.util.toOrdinal
import org.junit.Assert.*
import org.junit.Test

class ExampleUnitTest {

    @Test
    fun formatPoints_removesDecimal_whenWholeNumber() {
        assertEquals("25", 25.0.formatPoints())
        assertEquals("0", 0.0.formatPoints())
        assertEquals("100", 100.0.formatPoints())
    }

    @Test
    fun formatPoints_keepsDecimal_whenFractional() {
        assertEquals("12.5", 12.5.formatPoints())
        assertEquals("0.1", 0.1.formatPoints())
    }

    @Test
    fun toOrdinal_returnsCorrectSuffix() {
        assertEquals("1st", 1.toOrdinal())
        assertEquals("2nd", 2.toOrdinal())
        assertEquals("3rd", 3.toOrdinal())
        assertEquals("4th", 4.toOrdinal())
        assertEquals("11th", 11.toOrdinal())
        assertEquals("12th", 12.toOrdinal())
        assertEquals("13th", 13.toOrdinal())
        assertEquals("21st", 21.toOrdinal())
        assertEquals("22nd", 22.toOrdinal())
        assertEquals("23rd", 23.toOrdinal())
    }

    @Test
    fun driver_fullName_returnsCorrect() {
        val driver = Driver(
            driverId = "max_verstappen",
            permanentNumber = "1",
            code = "VER",
            givenName = "Max",
            familyName = "Verstappen",
            dateOfBirth = "1997-09-30",
            nationality = "Dutch"
        )
        assertEquals("Max Verstappen", driver.fullName)
        assertEquals("VER", driver.shortName)
        assertEquals("1", driver.displayNumber)
    }

    @Test
    fun driver_displayNumber_fallbackToQuestionMark() {
        val driver = Driver(
            driverId = "test",
            permanentNumber = null,
            code = null,
            givenName = "Test",
            familyName = "Driver",
            dateOfBirth = null,
            nationality = null
        )
        assertEquals("?", driver.displayNumber)
    }

    @Test
    fun constructor_getColorHex_returnsTeamColor() {
        val ferrari = Constructor(
            constructorId = "ferrari",
            name = "Ferrari",
            nationality = "Italian"
        )
        assertEquals("#E8002D", ferrari.getColorHex())

        val unknown = Constructor(
            constructorId = "unknown_team",
            name = "Unknown",
            nationality = "Unknown"
        )
        assertEquals("#929292", unknown.getColorHex())
    }

    @Test
    fun circuit_location_combinesLocalityAndCountry() {
        val circuit = Circuit(
            circuitId = "monza",
            circuitName = "Autodromo Nazionale di Monza",
            locality = "Monza",
            country = "Italy"
        )
        assertEquals("Monza, Italy", circuit.location)
    }

    @Test
    fun circuit_location_handlesNullValues() {
        val circuit = Circuit(
            circuitId = "test",
            circuitName = "Test Circuit",
            locality = null,
            country = null
        )
        assertEquals("", circuit.location)
    }

    @Test
    fun dataState_mapTransformsCorrectly() {
        val state = DataState.Success(42)
        val mapped = state.map { it * 2 }
        assertTrue(mapped is DataState.Success)
        assertEquals(84, (mapped as DataState.Success).data)
    }

    @Test
    fun dataState_loadingProperties() {
        val loading = DataState.Loading
        assertTrue(loading.isLoading)
        assertFalse(loading.isSuccess)
        assertFalse(loading.isError)
        assertFalse(loading.isEmpty)
    }
}
