package com.example.health_connect

import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.changes.Change
import androidx.health.connect.client.changes.ChangesTokenRequest
import androidx.health.connect.client.changes.UpsertionChange
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.StepsRecord
import io.flutter.plugin.common.EventChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class HealthEventChannel(
    private val context: android.content.Context,
    private val channel: EventChannel
) : EventChannel.StreamHandler {

    private val scope: CoroutineScope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    private val client: HealthConnectClient by lazy {
        HealthConnectClient.getOrCreate(context)
    }
    private val seenIds: MutableSet<String> = linkedSetOf()

    private var sink: EventChannel.EventSink? = null
    private var pollingJob: Job? = null
    private var changesToken: String? = null

    init {
        channel.setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        startPolling()
    }

    override fun onCancel(arguments: Any?) {
        sink = null
        pollingJob?.cancel()
    }

    private fun startPolling() {
        pollingJob?.cancel()
        pollingJob = scope.launch {
            if (changesToken == null) {
                changesToken = client.getChangesToken(
                    ChangesTokenRequest(
                        recordTypes = setOf(StepsRecord::class, HeartRateRecord::class)
                    )
                )
            }

            while (isActive) {
                runCatching { pollChanges() }
                delay(5_000L)
            }
        }
    }

    private suspend fun pollChanges() {
        var token = changesToken ?: return
        var response = client.getChanges(token)

        while (true) {
            for (change: Change in response.changes) {
                if (change !is UpsertionChange) {
                    continue
                }

                val record = change.record
                val recordId = record.metadata.id
                if (!seenIds.add(recordId)) {
                    continue
                }

                if (seenIds.size > 10_000) {
                    seenIds.clear()
                }

                when (record) {
                    is StepsRecord -> emit(
                        mapOf(
                            "type" to "steps",
                            "id" to recordId,
                            "ts" to record.endTime.toEpochMilli(),
                            "count" to record.count.toInt()
                        )
                    )

                    is HeartRateRecord -> {
                        val sample = record.samples.lastOrNull()
                        if (sample != null) {
                            emit(
                                mapOf(
                                    "type" to "heart_rate",
                                    "id" to recordId,
                                    "ts" to sample.time.toEpochMilli(),
                                    "bpm" to sample.beatsPerMinute.toInt()
                                )
                            )
                        }
                    }
                }
            }

            token = response.nextChangesToken
            if (!response.hasMore) {
                break
            }
            response = client.getChanges(token)
        }

        changesToken = token
    }

    private suspend fun emit(payload: Map<String, Any>) {
        withContext(Dispatchers.Main) {
            sink?.success(payload)
        }
    }

    fun dispose() {
        pollingJob?.cancel()
        scope.cancel()
        channel.setStreamHandler(null)
    }
}
