package com.gridline.app.data.repository

import com.gridline.app.data.Mappers.toDomain
import com.gridline.app.data.Mappers.toEntity
import com.gridline.app.data.local.dao.ConstructorDao
import com.gridline.app.data.remote.JolpicaApi
import com.gridline.app.domain.model.Constructor
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

/**
 * Repository for constructor/team data.
 */
class ConstructorRepository(
    private val api: JolpicaApi,
    private val constructorDao: ConstructorDao
) {
    private val currentYear: String
        get() = java.util.Calendar.getInstance().get(java.util.Calendar.YEAR).toString()

    fun getConstructorsFlow(season: String = currentYear): Flow<List<Constructor>> {
        return constructorDao.getConstructorsBySeason(season).map { entities ->
            entities.map { it.toDomain() }
        }
    }

    suspend fun getConstructorById(constructorId: String): Constructor? {
        return constructorDao.getConstructorById(constructorId)?.toDomain()
    }

    suspend fun refreshConstructors(season: String = currentYear): Result<List<Constructor>> {
        return try {
            val response = api.getConstructors(season)
            val entities = response.MRData.ConstructorTable.Constructors.map {
                it.toEntity(season)
            }

            constructorDao.deleteBySeason(season)
            constructorDao.insertAll(entities)

            Result.success(entities.map { it.toDomain() })
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
}
