package com.gridline.app.domain.model

/**
 * Generic wrapper for UI state that includes loading, data, error, and empty states.
 */
sealed class DataState<out T> {
    data object Loading : DataState<Nothing>()
    data class Success<T>(val data: T, val lastUpdated: Long? = null) : DataState<T>()
    data class Error(val message: String, val retryAction: (() -> Unit)? = null) : DataState<Nothing>()
    data object Empty : DataState<Nothing>()

    val isLoading: Boolean get() = this is Loading
    val isSuccess: Boolean get() = this is Success
    val isError: Boolean get() = this is Error
    val isEmpty: Boolean get() = this is Empty

    fun <R> map(transform: (T) -> R): DataState<R> = when (this) {
        is Loading -> Loading
        is Success -> Success(transform(data), lastUpdated)
        is Error -> Error(message, retryAction)
        is Empty -> Empty
    }
}
