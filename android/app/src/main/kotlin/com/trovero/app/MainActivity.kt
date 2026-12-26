package com.trovero.app

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

/** Recebe o que outros apps compartilham e guarda até o Dart buscar (ver `ShareRepository`). */
class MainActivity : FlutterActivity() {
    private var shared: Map<String, String?>? = null
    private var sharedImage: Uri? = null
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
                    take(result)
                } else {
                    result.notImplemented()
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.trovero.app/photos")
            .setMethodCallHandler { call, result ->
                if (call.method == "reduce") reduce(call.arguments as String, result) else result.notImplemented()
            }
    }

    /** Reduz a foto escolhida na galeria (ver `PhotoReducer`). */
    private fun reduce(path: String, result: MethodChannel.Result) {
        thread {
            val reduced = runCatching { ReducedPhoto.copy(this, Uri.fromFile(File(path))) }.getOrNull()
            runOnUiThread {
                if (reduced == null) result.error("image", "Não deu para abrir a imagem", null)
                else result.success(reduced)
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (keepShared(intent)) channel?.invokeMethod("shared", null)
    }

    private fun take(result: MethodChannel.Result) {
        val content = shared
        val image = sharedImage
        shared = null
        sharedImage = null
        if (image == null) return result.success(content)
        thread {
            val path = runCatching { ReducedPhoto.copy(this, image) }.getOrNull()
            runOnUiThread {
                if (path == null) result.error("image", "Não deu para abrir a imagem", null)
                else result.success(content.orEmpty() + ("image" to path))
            }
        }
    }

    private fun keepShared(intent: Intent): Boolean {
        val isFromRecents = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (intent.action != Intent.ACTION_SEND || isFromRecents) return false
        val text = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()
        @Suppress("DEPRECATION")
        val image = intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)?.takeIf { it.scheme == "content" }
        if (text == null && image == null) return false
        val title = intent.getCharSequenceExtra(Intent.EXTRA_SUBJECT)?.toString()
            ?: intent.getCharSequenceExtra(Intent.EXTRA_TITLE)?.toString()
        sharedImage = image
        shared = mapOf("text" to text, "title" to title)
        return true
    }
}
