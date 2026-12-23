package com.trovero.app

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Recebe o que outros apps compartilham e guarda até o Dart buscar (ver `ShareRepository`). */
class MainActivity : FlutterActivity() {
    private var shared: Map<String, String?>? = null
    private var channel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Ao recriar a tela, o conteúdo antigo ainda está no intent: não repete.
        if (savedInstanceState == null) keepShared(intent)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.trovero.app/share").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "take") {
                    result.success(shared)
                    shared = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (keepShared(intent)) channel?.invokeMethod("shared", null)
    }

    private fun keepShared(intent: Intent): Boolean {
        val isFromRecents = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (intent.action != Intent.ACTION_SEND || isFromRecents) return false
        val text = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString() ?: return false
        val title = intent.getCharSequenceExtra(Intent.EXTRA_SUBJECT)?.toString()
            ?: intent.getCharSequenceExtra(Intent.EXTRA_TITLE)?.toString()
        shared = mapOf("text" to text, "title" to title)
        return true
    }
}
