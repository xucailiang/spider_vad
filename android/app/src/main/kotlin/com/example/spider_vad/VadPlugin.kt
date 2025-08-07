package com.example.spider_vad

import android.content.Context
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import kotlinx.coroutines.*
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.math.*

class VadPlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    
    // VAD相关
    private var vadInitialized = AtomicBoolean(false)
    private var sampleRate = 16000
    private var frameSize = 512
    private var silenceDurationMs = 300
    private var speechDurationMs = 50
    private var sensitivity = 0.5
    
    // 简单的VAD算法参数
    private var energyThreshold = 0.01
    private var speechFrameThreshold = 0
    private var silenceFrameThreshold = 0
    private var speechFrameCount = 0
    private var silenceFrameCount = 0
    private var currentState = false // false: 静默, true: 语音
    
    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "com.example.spider_vad/vad")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "initVad" -> {
                initVad(call, result)
            }
            "processAudio" -> {
                processAudio(call, result)
            }
            "releaseVad" -> {
                releaseVad(result)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    private fun initVad(call: MethodCall, result: Result) {
        try {
            sampleRate = call.argument<Int>("sampleRate") ?: 16000
            frameSize = call.argument<Int>("frameSize") ?: 512
            silenceDurationMs = call.argument<Int>("silenceDurationMs") ?: 300
            speechDurationMs = call.argument<Int>("speechDurationMs") ?: 50
            sensitivity = call.argument<Double>("sensitivity") ?: 0.5
            
            // 计算帧数阈值
            val frameMs = (frameSize * 1000.0) / sampleRate
            speechFrameThreshold = (speechDurationMs / frameMs).toInt()
            silenceFrameThreshold = (silenceDurationMs / frameMs).toInt()
            
            // 根据sensitivity调整能量阈值
            // sensitivity范围 0.1-1.0，映射到阈值 0.001-0.05
            energyThreshold = 0.001 + (1.0 - sensitivity) * 0.049
            
            // 重置状态
            speechFrameCount = 0
            silenceFrameCount = 0
            currentState = false
            
            println("🔧 VAD初始化: sensitivity=$sensitivity, energyThreshold=$energyThreshold")
            println("🔧 帧阈值: speech=$speechFrameThreshold, silence=$silenceFrameThreshold")
            
            vadInitialized.set(true)
            result.success(true)
        } catch (e: Exception) {
            result.error("INIT_ERROR", "VAD初始化失败: ${e.message}", null)
        }
    }

    private fun processAudio(call: MethodCall, result: Result) {
        if (!vadInitialized.get()) {
            result.error("NOT_INITIALIZED", "VAD未初始化", null)
            return
        }

        try {
            val audioData = call.argument<ByteArray>("audioData") ?: return
            val timestamp = call.argument<Long>("timestamp") ?: System.currentTimeMillis()

            // 简单的能量检测VAD算法
            val vadResult = performSimpleVad(audioData)
            val audioLevel = calculateAudioLevel(audioData)

            val resultMap = mapOf(
                "isSpeech" to vadResult,
                "confidence" to if (vadResult) 0.8 else 0.2,
                "timestamp" to timestamp,
                "audioLevel" to audioLevel
            )

            result.success(resultMap)
        } catch (e: Exception) {
            result.error("PROCESS_ERROR", "音频处理失败: ${e.message}", null)
        }
    }

    private fun performSimpleVad(audioData: ByteArray): Boolean {
        // 计算音频能量
        val energy = calculateEnergy(audioData)
        
        // 简单的阈值判断
        val isSpeechFrame = energy > energyThreshold
        
        if (isSpeechFrame) {
            speechFrameCount++
            silenceFrameCount = 0
            
            // 如果连续检测到语音帧，切换到语音状态
            if (!currentState && speechFrameCount >= speechFrameThreshold) {
                currentState = true
                println("🎤 语音检测开始: energy=$energy, threshold=$energyThreshold")
            }
        } else {
            silenceFrameCount++
            speechFrameCount = 0
            
            // 如果连续检测到静默帧，切换到静默状态
            if (currentState && silenceFrameCount >= silenceFrameThreshold) {
                currentState = false
                println("🔇 语音检测结束: energy=$energy, threshold=$energyThreshold")
            }
        }
        
        return currentState
    }

    private fun calculateEnergy(audioData: ByteArray): Double {
        var sum = 0.0
        var count = 0
        
        // 将byte数据转换为16位PCM样本
        for (i in 0 until audioData.size - 1 step 2) {
            val sample = (audioData[i].toInt() and 0xFF) or 
                        ((audioData[i + 1].toInt() and 0xFF) shl 8)
            val normalizedSample = if (sample > 32767) sample - 65536 else sample
            sum += normalizedSample * normalizedSample
            count++
        }
        
        return if (count > 0) sum / count / (32767.0 * 32767.0) else 0.0
    }

    private fun calculateAudioLevel(audioData: ByteArray): Double {
        var sum = 0.0
        var count = 0
        
        for (i in 0 until audioData.size - 1 step 2) {
            val sample = (audioData[i].toInt() and 0xFF) or 
                        ((audioData[i + 1].toInt() and 0xFF) shl 8)
            val normalizedSample = if (sample > 32767) sample - 65536 else sample
            sum += abs(normalizedSample.toDouble())
            count++
        }
        
        val average = if (count > 0) sum / count else 0.0
        return (average / 32767.0).coerceIn(0.0, 1.0)
    }

    private fun releaseVad(result: Result) {
        vadInitialized.set(false)
        speechFrameCount = 0
        silenceFrameCount = 0
        currentState = false
        result.success(null)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}