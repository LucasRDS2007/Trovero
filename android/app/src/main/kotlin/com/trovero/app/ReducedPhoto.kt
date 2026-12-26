package com.trovero.app

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.RectF
import android.media.ExifInterface
import android.net.Uri
import java.io.File
import java.io.IOException
import java.util.UUID

/**
 * Copia uma imagem, da galeria ou de outro app, para um arquivo temporário: já de pé, nítida na tela
 * do celular e leve para guardar na nuvem. A cópia não leva o que a câmera grava junto, como a data,
 * o aparelho e o local.
 */
object ReducedPhoto {
    /** Lado máximo, em pixels, e qualidade, de 0 a 100. */
    private const val MAX_SIDE = 1280
    private const val QUALITY = 80

    /** Demora: chame fora da tela. Falha se o arquivo não for uma imagem que o app abre. */
    fun copy(context: Context, uri: Uri): String {
        val size = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        read(context, uri) { BitmapFactory.decodeStream(it, null, size) }
        val longest = maxOf(size.outWidth, size.outHeight)
        if (longest <= 0) throw IOException("Não é uma imagem")

        // Abre já reduzida, para uma foto enorme não estourar a memória.
        val options = BitmapFactory.Options().apply {
            inSampleSize = 1
            while (longest / (inSampleSize * 2) >= MAX_SIDE) inSampleSize *= 2
        }
        val source = read(context, uri) { BitmapFactory.decodeStream(it, null, options) }
            ?: throw IOException("Não é uma imagem")
        val turned = Matrix().apply {
            // Alguns formatos, como GIF, não dizem a posição da câmera.
            runCatching { read(context, uri) { turn(ExifInterface(it)) } }
        }

        val bounds = RectF(0f, 0f, source.width.toFloat(), source.height.toFloat())
        turned.mapRect(bounds)
        val scale = minOf(1f, MAX_SIDE / maxOf(bounds.width(), bounds.height()))
        turned.postTranslate(-bounds.left, -bounds.top)
        turned.postScale(scale, scale)
        val photo = Bitmap.createBitmap(
            maxOf(1, (bounds.width() * scale).toInt()),
            maxOf(1, (bounds.height() * scale).toInt()),
            Bitmap.Config.ARGB_8888,
        )
        Canvas(photo).apply {
            // O JPEG não guarda transparência, que ficaria preta.
            drawColor(Color.WHITE)
            drawBitmap(source, turned, Paint(Paint.FILTER_BITMAP_FLAG))
        }

        val file = File(context.cacheDir, "${UUID.randomUUID()}.jpg")
        file.outputStream().use { photo.compress(Bitmap.CompressFormat.JPEG, QUALITY, it) }
        source.recycle()
        photo.recycle()
        return file.path
    }

    private fun <T> read(context: Context, uri: Uri, block: (java.io.InputStream) -> T): T =
        (context.contentResolver.openInputStream(uri) ?: throw IOException("Sem acesso à imagem")).use(block)

    /** A câmera grava a foto deitada e anota como virar. */
    private fun Matrix.turn(exif: ExifInterface) {
        when (exif.getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> postScale(-1f, 1f)
            ExifInterface.ORIENTATION_ROTATE_180 -> postRotate(180f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> postScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> { postRotate(90f); postScale(-1f, 1f) }
            ExifInterface.ORIENTATION_ROTATE_90 -> postRotate(90f)
            ExifInterface.ORIENTATION_TRANSVERSE -> { postRotate(270f); postScale(-1f, 1f) }
            ExifInterface.ORIENTATION_ROTATE_270 -> postRotate(270f)
        }
    }
}
