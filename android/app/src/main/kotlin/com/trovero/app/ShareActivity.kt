package com.trovero.app

import android.app.Activity
import android.content.ClipData
import android.content.Intent
import android.net.Uri
import android.os.Bundle

/**
 * Porta de entrada do que outros apps compartilham: passa o texto ou a imagem para a `MainActivity` e fecha,
 * sem aparecer.
 *
 * Alguns apps, como a Netflix, abrem quem recebe dentro da própria tarefa, mesmo com `singleTask`.
 * Direto na `MainActivity`, seria uma segunda cópia do Trovero sobre os mesmos dados.
 */
class ShareActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val main = Intent(intent.action).apply {
            setClass(this@ShareActivity, MainActivity::class.java)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            for (key in listOf(Intent.EXTRA_TEXT, Intent.EXTRA_SUBJECT, Intent.EXTRA_TITLE)) {
                putExtra(key, intent.getCharSequenceExtra(key))
            }
            @Suppress("DEPRECATION")
            intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)?.let {
                putExtra(Intent.EXTRA_STREAM, it)
                // A permissão de ler a imagem vai junto.
                clipData = ClipData.newRawUri(null, it)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
        }
        startActivity(main)
        finish()
    }
}
