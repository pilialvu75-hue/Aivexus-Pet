package com.aivexus.aivexus_pet

import android.app.*
import android.content.*
import android.graphics.*
import android.media.AudioManager
import android.media.MediaPlayer
import android.speech.tts.TextToSpeech
import android.widget.TextView
import android.graphics.drawable.GradientDrawable
import java.util.Locale
import android.os.*
import android.provider.Settings
import android.view.*
import kotlin.math.*

class PetOverlayService : Service() {
    private val animalShapes = arrayOf(
        arrayOf(intArrayOf(2,49,32,14,0,1),intArrayOf(28,70,8,17,2,-1),intArrayOf(40,70,8,17,2,1),intArrayOf(59,70,8,17,2,-1),intArrayOf(70,70,8,17,2,1),intArrayOf(23,44,55,33,0,0),intArrayOf(58,25,24,36,0,0),intArrayOf(67,39,28,17,1,0),intArrayOf(88,40,7,7,2,0),intArrayOf(57,15,12,22,0,0),intArrayOf(71,13,11,23,0,0),intArrayOf(73,35,5,6,2,0),intArrayOf(74,36,1,1,1,0)),
        arrayOf(intArrayOf(3,30,12,40,0,1),intArrayOf(28,70,8,17,2,-1),intArrayOf(42,70,8,17,2,1),intArrayOf(58,70,8,17,2,-1),intArrayOf(70,70,8,17,2,1),intArrayOf(22,46,55,31,0,0),intArrayOf(57,24,33,35,0,0),intArrayOf(57,15,12,23,0,0),intArrayOf(77,14,12,22,0,0),intArrayOf(69,43,17,12,1,0),intArrayOf(76,34,5,6,2,0),intArrayOf(77,35,1,1,1,0),intArrayOf(84,43,4,4,2,0)),
        arrayOf(intArrayOf(2,40,26,12,0,1),intArrayOf(25,70,8,17,2,-1),intArrayOf(40,70,8,17,2,1),intArrayOf(59,70,8,17,2,-1),intArrayOf(71,70,8,17,2,1),intArrayOf(21,46,54,32,0,0),intArrayOf(57,24,30,37,0,0),intArrayOf(52,25,13,28,2,0),intArrayOf(76,41,20,16,1,0),intArrayOf(89,42,6,7,2,0),intArrayOf(74,34,5,6,2,0),intArrayOf(75,35,1,1,1,0)),
        arrayOf(intArrayOf(20,36,8,23,2,1),intArrayOf(20,61,8,25,2,-1),intArrayOf(32,32,8,23,2,1),intArrayOf(32,61,8,25,2,-1),intArrayOf(51,36,8,23,2,1),intArrayOf(51,61,8,25,2,-1),intArrayOf(63,32,8,23,2,1),intArrayOf(63,61,8,25,2,-1),intArrayOf(19,43,47,33,0,0),intArrayOf(55,43,25,26,0,0),intArrayOf(72,49,5,6,2,0),intArrayOf(73,50,1,1,1,0),intArrayOf(62,49,5,6,2,0),intArrayOf(63,50,1,1,1,0)),
        arrayOf(intArrayOf(13,17,33,41,0,2),intArrayOf(50,17,33,41,0,-2),intArrayOf(18,49,28,27,3,2),intArrayOf(50,49,28,27,3,-2),intArrayOf(28,30,11,14,1,2),intArrayOf(57,30,11,14,1,-2),intArrayOf(43,27,10,49,2,0),intArrayOf(40,18,4,14,2,0),intArrayOf(52,18,4,14,2,0)),
        arrayOf(intArrayOf(7,70,83,17,0,0),intArrayOf(60,48,29,30,0,0),intArrayOf(66,34,4,23,0,0),intArrayOf(83,34,4,23,0,0),intArrayOf(19,29,48,49,3,0),intArrayOf(27,37,32,32,1,0),intArrayOf(34,44,18,18,3,0),intArrayOf(65,32,5,6,2,0),intArrayOf(66,33,1,1,1,0),intArrayOf(82,32,5,6,2,0),intArrayOf(83,33,1,1,1,0)),
        arrayOf(intArrayOf(7,62,4,16,2,1),intArrayOf(17,62,4,16,2,-1),intArrayOf(4,54,13,12,0,0),intArrayOf(14,56,9,10,0,0),intArrayOf(21,53,10,12,0,0),intArrayOf(26,49,2,9,2,0),intArrayOf(38,67,4,16,2,1),intArrayOf(48,67,4,16,2,-1),intArrayOf(35,59,13,12,0,0),intArrayOf(45,61,9,10,0,0),intArrayOf(52,58,10,12,0,0),intArrayOf(57,54,2,9,2,0),intArrayOf(69,62,4,16,2,1),intArrayOf(79,62,4,16,2,-1),intArrayOf(66,54,13,12,0,0),intArrayOf(76,56,9,10,0,0),intArrayOf(83,53,10,12,0,0),intArrayOf(88,49,2,9,2,0)),
        arrayOf(intArrayOf(1,57,38,12,0,0),intArrayOf(31,71,8,17,2,-1),intArrayOf(42,71,8,17,2,1),intArrayOf(62,71,8,17,2,-1),intArrayOf(73,71,8,17,2,1),intArrayOf(20,47,52,29,0,0),intArrayOf(58,39,35,27,0,0),intArrayOf(70,53,24,13,1,0),intArrayOf(61,35,12,12,0,0),intArrayOf(66,38,5,6,2,0),intArrayOf(67,39,1,1,1,0),intArrayOf(30,43,5,8,2,0),intArrayOf(37,43,5,8,2,0),intArrayOf(44,43,5,8,2,0),intArrayOf(51,43,5,8,2,0),intArrayOf(58,43,5,8,2,0)),
        arrayOf(intArrayOf(25,31,5,21,2,1),intArrayOf(25,66,5,19,2,-1),intArrayOf(42,31,5,21,2,1),intArrayOf(42,66,5,19,2,-1),intArrayOf(59,31,5,21,2,1),intArrayOf(59,66,5,19,2,-1),intArrayOf(17,35,51,42,0,0),intArrayOf(56,44,23,22,2,0),intArrayOf(72,23,3,28,2,0),intArrayOf(80,27,3,25,2,0),intArrayOf(39,39,3,32,2,0),intArrayOf(71,48,5,6,2,0),intArrayOf(72,49,1,1,1,0)),
        arrayOf(intArrayOf(4,51,31,17,0,1),intArrayOf(33,70,8,17,2,-1),intArrayOf(57,70,8,17,2,1),intArrayOf(26,43,44,39,0,0),intArrayOf(29,23,23,34,3,2),intArrayOf(52,23,23,34,3,-2),intArrayOf(56,17,32,37,0,0),intArrayOf(59,9,8,17,3,0),intArrayOf(76,9,8,17,3,0),intArrayOf(71,37,22,16,1,0),intArrayOf(76,27,5,6,2,0),intArrayOf(77,28,1,1,1,0)),
        arrayOf(intArrayOf(4,44,30,30,0,0),intArrayOf(9,49,18,18,1,0),intArrayOf(13,53,10,10,0,0),intArrayOf(32,70,8,17,2,-1),intArrayOf(45,70,8,17,2,1),intArrayOf(59,70,8,17,2,-1),intArrayOf(70,70,8,17,2,1),intArrayOf(27,43,46,30,0,0),intArrayOf(61,30,27,31,0,0),intArrayOf(72,34,13,13,1,0),intArrayOf(77,37,5,6,2,0),intArrayOf(78,38,1,1,1,0)),
        arrayOf(intArrayOf(29,30,40,54,0,0),intArrayOf(36,45,27,36,1,0),intArrayOf(30,14,38,35,0,0),intArrayOf(38,23,22,20,1,0),intArrayOf(52,27,5,6,2,0),intArrayOf(53,28,1,1,1,0),intArrayOf(60,33,15,8,3,0),intArrayOf(20,46,13,31,0,1),intArrayOf(65,46,13,31,0,-1),intArrayOf(31,80,15,8,3,0),intArrayOf(51,80,15,8,3,0)),
        arrayOf(intArrayOf(4,14,31,59,0,1),intArrayOf(15,22,17,36,3,0),intArrayOf(30,45,42,39,0,0),intArrayOf(52,25,30,35,0,0),intArrayOf(51,15,12,21,0,0),intArrayOf(70,14,10,21,0,0),intArrayOf(57,44,20,12,1,0),intArrayOf(72,34,5,6,2,0),intArrayOf(73,35,1,1,1,0),intArrayOf(38,77,18,10,2,0),intArrayOf(61,77,18,10,2,0)),
        arrayOf(intArrayOf(24,43,53,40,0,0),intArrayOf(30,22,45,37,0,0),intArrayOf(28,14,15,18,0,0),intArrayOf(62,14,15,18,0,0),intArrayOf(37,44,30,26,1,0),intArrayOf(45,34,5,6,2,0),intArrayOf(46,35,1,1,1,0),intArrayOf(62,34,5,6,2,0),intArrayOf(63,35,1,1,1,0),intArrayOf(53,45,5,4,2,0),intArrayOf(32,77,15,10,1,1),intArrayOf(59,77,15,10,1,-1)),
        arrayOf(intArrayOf(28,16,40,60,0,0),intArrayOf(33,73,11,16,2,1),intArrayOf(53,73,11,16,2,-1),intArrayOf(30,48,36,32,3,0),intArrayOf(22,51,10,22,1,-1),intArrayOf(64,51,10,22,1,1),intArrayOf(17,29,18,8,1,0),intArrayOf(61,29,18,8,1,0),intArrayOf(25,12,46,43,0,0),intArrayOf(31,23,34,32,1,0),intArrayOf(27,15,37,13,0,0),intArrayOf(37,34,8,12,2,0),intArrayOf(52,34,8,12,2,0),intArrayOf(39,36,3,4,1,0),intArrayOf(54,36,3,4,1,0),intArrayOf(45,48,6,3,2,0),intArrayOf(9,15,4,12,3,1),intArrayOf(5,19,12,4,3,1)),
        arrayOf(intArrayOf(28,16,40,34,0,0),intArrayOf(33,73,11,16,2,1),intArrayOf(53,73,11,16,2,-1),intArrayOf(30,48,36,32,3,0),intArrayOf(22,51,10,22,1,-1),intArrayOf(64,51,10,22,1,1),intArrayOf(17,29,18,8,1,0),intArrayOf(61,29,18,8,1,0),intArrayOf(25,12,46,43,0,0),intArrayOf(31,23,34,32,1,0),intArrayOf(27,15,37,13,0,0),intArrayOf(37,34,8,12,2,0),intArrayOf(52,34,8,12,2,0),intArrayOf(39,36,3,4,1,0),intArrayOf(54,36,3,4,1,0),intArrayOf(45,48,6,3,2,0),intArrayOf(9,15,4,12,3,1),intArrayOf(5,19,12,4,3,1)),
        arrayOf(intArrayOf(28,16,40,60,0,0),intArrayOf(33,73,11,16,2,1),intArrayOf(53,73,11,16,2,-1),intArrayOf(30,48,36,32,3,0),intArrayOf(22,51,10,22,1,-1),intArrayOf(64,51,10,22,1,1),intArrayOf(25,12,46,43,0,0),intArrayOf(31,23,34,32,1,0),intArrayOf(27,15,37,13,0,0),intArrayOf(37,34,8,12,2,0),intArrayOf(52,34,8,12,2,0),intArrayOf(39,36,3,4,1,0),intArrayOf(54,36,3,4,1,0),intArrayOf(45,48,6,3,2,0),intArrayOf(9,15,4,12,3,1),intArrayOf(5,19,12,4,3,1)),
        arrayOf(intArrayOf(28,16,40,34,0,0),intArrayOf(33,73,11,16,2,1),intArrayOf(53,73,11,16,2,-1),intArrayOf(30,48,36,32,3,0),intArrayOf(22,51,10,22,1,-1),intArrayOf(64,51,10,22,1,1),intArrayOf(25,12,46,43,0,0),intArrayOf(31,23,34,32,1,0),intArrayOf(27,15,37,13,0,0),intArrayOf(37,34,8,12,2,0),intArrayOf(52,34,8,12,2,0),intArrayOf(39,36,3,4,1,0),intArrayOf(54,36,3,4,1,0),intArrayOf(45,48,6,3,2,0),intArrayOf(9,15,4,12,3,1),intArrayOf(5,19,12,4,3,1)),
        arrayOf(intArrayOf(2,40,26,12,0,1),intArrayOf(25,70,8,17,2,-1),intArrayOf(40,70,8,17,2,1),intArrayOf(59,70,8,17,2,-1),intArrayOf(71,70,8,17,2,1),intArrayOf(21,46,54,32,0,0),intArrayOf(57,24,30,37,0,0),intArrayOf(52,25,13,28,2,0),intArrayOf(76,41,20,16,1,0),intArrayOf(89,42,6,7,2,0),intArrayOf(74,34,5,6,2,0),intArrayOf(75,35,1,1,1,0),intArrayOf(9,15,4,12,3,1),intArrayOf(5,19,12,4,3,1)),
        arrayOf(intArrayOf(3,30,12,40,0,1),intArrayOf(28,70,8,17,2,-1),intArrayOf(42,70,8,17,2,1),intArrayOf(58,70,8,17,2,-1),intArrayOf(70,70,8,17,2,1),intArrayOf(22,46,55,31,0,0),intArrayOf(57,24,33,35,0,0),intArrayOf(57,15,12,23,0,0),intArrayOf(77,14,12,22,0,0),intArrayOf(69,43,17,12,1,0),intArrayOf(76,34,5,6,2,0),intArrayOf(77,35,1,1,1,0),intArrayOf(84,43,4,4,2,0),intArrayOf(9,15,4,12,3,1),intArrayOf(5,19,12,4,3,1)),
        arrayOf(intArrayOf(12,65,21,17,1,0),intArrayOf(29,48,43,35,0,0),intArrayOf(56,24,33,36,0,0),intArrayOf(59,4,12,34,0,0),intArrayOf(75,2,12,34,0,0),intArrayOf(66,8,4,20,3,0),intArrayOf(79,7,4,20,3,0),intArrayOf(70,36,6,8,2,0),intArrayOf(84,44,5,5,2,0),intArrayOf(34,75,17,12,1,0),intArrayOf(63,73,18,14,1,0),intArrayOf(9,15,4,12,3,1),intArrayOf(5,19,12,4,3,1)),
        arrayOf(intArrayOf(28,16,40,60,0,0),intArrayOf(33,73,11,16,2,1),intArrayOf(53,73,11,16,2,-1),intArrayOf(30,48,36,32,3,0),intArrayOf(22,51,10,22,1,-1),intArrayOf(64,51,10,22,1,1),intArrayOf(25,12,46,43,0,0),intArrayOf(31,23,34,32,1,0),intArrayOf(27,15,37,13,0,0),intArrayOf(37,34,8,12,2,0),intArrayOf(52,34,8,12,2,0),intArrayOf(39,36,3,4,1,0),intArrayOf(54,36,3,4,1,0),intArrayOf(45,48,6,3,2,0)),
        arrayOf(intArrayOf(28,16,40,34,0,0),intArrayOf(33,73,11,16,2,1),intArrayOf(53,73,11,16,2,-1),intArrayOf(30,48,36,32,3,0),intArrayOf(22,51,10,22,1,-1),intArrayOf(64,51,10,22,1,1),intArrayOf(25,12,46,43,0,0),intArrayOf(32,3,9,24,0,0),intArrayOf(45,0,9,24,0,0),intArrayOf(58,5,9,24,0,0),intArrayOf(31,23,34,32,1,0),intArrayOf(27,15,37,13,0,0),intArrayOf(37,34,8,12,2,0),intArrayOf(52,34,8,12,2,0),intArrayOf(39,36,3,4,1,0),intArrayOf(54,36,3,4,1,0),intArrayOf(45,48,6,3,2,0)),
        arrayOf(intArrayOf(28,16,40,34,0,0),intArrayOf(33,73,11,16,2,1),intArrayOf(53,73,11,16,2,-1),intArrayOf(30,48,36,32,3,0),intArrayOf(22,51,10,22,1,-1),intArrayOf(64,51,10,22,1,1),intArrayOf(25,12,46,43,0,0),intArrayOf(32,3,9,24,0,0),intArrayOf(45,0,9,24,0,0),intArrayOf(58,5,9,24,0,0),intArrayOf(31,23,34,32,1,0),intArrayOf(27,15,37,13,0,0),intArrayOf(37,34,8,12,2,0),intArrayOf(52,34,8,12,2,0),intArrayOf(39,36,3,4,1,0),intArrayOf(54,36,3,4,1,0),intArrayOf(45,48,6,3,2,0)),
        arrayOf(intArrayOf(28,16,40,60,0,0),intArrayOf(33,73,11,16,2,1),intArrayOf(53,73,11,16,2,-1),intArrayOf(30,48,36,32,3,0),intArrayOf(22,51,10,22,1,-1),intArrayOf(64,51,10,22,1,1),intArrayOf(25,12,46,43,0,0),intArrayOf(31,23,34,32,1,0),intArrayOf(27,15,37,13,0,0),intArrayOf(37,34,8,12,2,0),intArrayOf(52,34,8,12,2,0),intArrayOf(39,36,3,4,1,0),intArrayOf(54,36,3,4,1,0),intArrayOf(45,48,6,3,2,0)),
        arrayOf(intArrayOf(28,16,40,34,0,0),intArrayOf(33,73,11,16,2,1),intArrayOf(53,73,11,16,2,-1),intArrayOf(30,48,36,32,3,0),intArrayOf(22,51,10,22,1,-1),intArrayOf(64,51,10,22,1,1),intArrayOf(25,12,46,43,0,0),intArrayOf(31,23,34,32,1,0),intArrayOf(27,15,37,13,0,0),intArrayOf(37,34,8,12,2,0),intArrayOf(52,34,8,12,2,0),intArrayOf(39,36,3,4,1,0),intArrayOf(54,36,3,4,1,0),intArrayOf(45,48,6,3,2,0)),
        arrayOf(intArrayOf(28,16,40,34,0,0),intArrayOf(33,73,11,16,2,1),intArrayOf(53,73,11,16,2,-1),intArrayOf(30,48,36,32,3,0),intArrayOf(22,51,10,22,1,-1),intArrayOf(64,51,10,22,1,1),intArrayOf(25,12,46,43,0,0),intArrayOf(31,23,34,32,1,0),intArrayOf(27,15,37,13,0,0),intArrayOf(37,34,8,12,2,0),intArrayOf(52,34,8,12,2,0),intArrayOf(39,36,3,4,1,0),intArrayOf(54,36,3,4,1,0),intArrayOf(45,48,6,3,2,0),intArrayOf(73,35,5,43,2,0),intArrayOf(69,69,13,4,3,0))
    )
    private val handler = Handler(Looper.getMainLooper())
    private var window: WindowManager? = null
    private var pet: View? = null
    private var params: WindowManager.LayoutParams? = null
    private var direction = 1
    private var phase = 0f
    private var paused = false
    private var dragging = false
    private var verticalSpeed = 0f
    private var jumping = false
    private var floorY = 0
    private var cachedArea: Rect?=null
    private var areaAt=0L
    private fun screenArea(): Rect {
        val now=SystemClock.elapsedRealtime()
        cachedArea?.let { if(now-areaAt<200L)return it }
        return computeScreenArea().also{cachedArea=it;areaAt=now}
    }
    private fun computeScreenArea(): Rect {
        val wm=window ?: (getSystemService(WINDOW_SERVICE) as WindowManager)
        if(Build.VERSION.SDK_INT>=30){
            val metrics=wm.currentWindowMetrics
            val insets=metrics.windowInsets.getInsetsIgnoringVisibility(WindowInsets.Type.systemBars() or WindowInsets.Type.displayCutout())
            return Rect(0,0,(metrics.bounds.width()-insets.left-insets.right).coerceAtLeast(size),(metrics.bounds.height()-insets.top-insets.bottom).coerceAtLeast(size))
        }
        val point=Point()
        @Suppress("DEPRECATION")
        wm.defaultDisplay.getSize(point)
        return Rect(0,0,point.x.coerceAtLeast(size),point.y.coerceAtLeast(size))
    }
    private val retroFrames=arrayOf("00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000ff00000000000000000000000000001f3f2f119000000000000000000d11119b88a91d110000000000000000019bbda777762a3211200000000000d0128777777777788888c100000000011116777777777773887773f00000001c887777777777762e98777110000001187777777777777145377a611000000117777777777778f4528734ec1000000117777777777778d555ce3ebd100000091a77777777777825553c8b9121f0000027777777777777a15524eb32e2100002877777777777777211ffe8beee10001887777777777777777722444eec100018877a777777777777773f44ee4110001f877a77777777777777893344f1200009a777777777777777777712ff190000012677777777777777767a61111000000096777777777aa777786629000000000016a7777777636aaa7a2f1000000000000166a7666776663a11910000000000000916666d6666af11999910000000000000019911133611011111f000000000000001999111112000011900000000000000019111000000000000000000000000000911110000000000000000000000000000111000000000000000000000000000000000000000000000000000000","000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001dff22211c00000000000000000011111888891e910000000000000000019cb287777ad8811190000000000000198777777777788888a100000000091119777777777772888779200000001c88a7777777777a1e1877aa100000021b87777777777781551aa63910000001287777777777779541871fc310000001977777777777772554efccb2290000011a777777777777255433cb1121200000d7777777777777a1559cebe1c31000026777777777777773119448beec10001f777777777777777777134eeee4100017777777777777777777614eeec110001977a77777777777777781334431100021a7aa77777777777777781d331900000196a7a777777777777777a11110000000fa777777777777777777a10000000000f67787777777777776aa9100000000000196aa66a776666a613110000000000002196666666666a11119000000000000911199113aa321191100000000000000f1199911f11119991d000000000000000f1999120000199910000000000000000011110000002111f0000000000000000001110000000119000000000000000000000000000000000000000000000","000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000d9990000000000000000000000009dff1cab2111100000000000000000011111c888891f41000000000000000001fbb6777777f88c1110000000000d00938777777777788888a900000000011116877777777773a8887f100000021a87677777777776145888831100000128877777777777a155577661110000013777777777777825e137c383f1000001f77777777777782554d42aa211000009177777777777772554144bf111100001a777777777777771559e4bb3e42100ff87777777777777731183eebee449001877777777777777778882eeeee3c100187777777777777777778fceee43110016777777777777777777723334c110009f7aa77777777777777778923f210000013a77a77777777777aa77711110000000178777aa777777a6a11a290000000000177777767777a6aa711110000000000001666a6666666df9199110000000000001136666666669111991100000000000021991119991190291110000000000000111111001110000099d00000000000001199100000000000000000000000000001110000000000000000000000000000000000000000000000000000000000000000000000000000000000000000","0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000d1110000000000000000000000011121bbbb190111000000000000000001f31c8888bd1911000000000000000f187777777777777810000000000001918877777777777777819120000000229c787777777777777881f110000009145f887777777777777894551f0000145229a87887777777378779d54510014221a777a111877773111a78e1149001525517761ca81aaa39aba13814159f01955597ffbbbbb1d2dabbbb16155510001112af1bbb3bb8fccbb8cbb1a11120000996891bbbfbbaf3cbb3cbb1739000009877711bbbbbbcfc28bbbb3187790000a7777919bbbbc2f2ddbbbc977778f00177777a3d11113cd24c1111a7777832017777777f3ccccc91cccc6f777776d2011a677776888ccc3aeca887777a631f001127777777778d22877777777f91200002d777777777788777777777761000000f177777777777777777777761100000009966a777777777777777671100000000011167776677777677a62110000000000002166666a77766666610000000000000002199119a669119112000000000000000019911c119b1999100000000000000000199118888b1999100000000000000000f1113333ff0111d00000000000000000000000000000000000000000","000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000111110000000000000000000000011113888811110000000000000002012886a77777768899010000000000211c877777777777777611000000000011188777777777777777f1100000000144337777777777777772544100000d5e551a777777777777777a95155d0091425187777a3877877fa888814151009155e188766119a77a2191a881355100d155517829fc33dddf4ccc1da225110000199881f83dc44444ccc1c1686f1000001a888148111b4444b111939878100001f7783248112b444483113c187711009987773f48bb8c4444c8bbc41877719099877771444cc43fd444444ff77771d09977777d1c444429d1444431a88771d091277777a934c44444443398787a920000217777777ac399992277777873200000d1a87777777accc677777777760000009166a7777777888877777a66311000000d1397a777677777aa77662211000000009221a66666aaaa6666a2111000000000000113a616666622661190000000000000021999111111119911f00000000000000019991f8888219912000000000000000011991fa88c91991200000000000000000111d333333911200000000000000000000000000000000000000000")
    private val retroColors=intArrayOf(0,Color.rgb(39,28,47),Color.rgb(86,69,100),Color.rgb(146,113,150),Color.rgb(193,139,194),Color.rgb(142,40,164),Color.rgb(222,199,139),Color.rgb(255,242,179),Color.rgb(255,251,219),Color.rgb(57,54,60),Color.rgb(239,223,174),Color.rgb(255,255,255),Color.rgb(188,170,194),Color.rgb(101,73,118),Color.rgb(231,161,182),Color.rgb(124,105,143))
    private fun drawRetroSheep(canvas:Canvas,paint:Paint,id:Int){
        val data=retroFrames[id]
        for(y in 0..31){var x=0;while(x<32){val c=data[y*32+x];var end=x+1;while(end<32&&data[y*32+end]==c)end++
            if(c!='0'){paint.color=retroColors[c.digitToInt(16)];canvas.drawRect(x*3f,y*3f-6f,end*3f,y*3f-3f,paint)};x=end}}
    }
    private var skyActor: View?=null
    private var skyLayout: WindowManager.LayoutParams?=null
    private var skyKind=0
    private var skyOriginY=-1
    private var beamActor:View?=null
    private var beamLayout:WindowManager.LayoutParams?=null
    private fun clearBeam(){beamActor?.let{try{window?.removeView(it)}catch(_:Exception){}};beamActor=null;beamLayout=null}
    private fun updateBeam(x:Int,y:Int,width:Int,height:Int){
        if(height<8){clearBeam();return};val wm=window?:return
        val old=beamLayout
        if(old!=null){if(old.x!=x||old.y!=y||old.width!=width||old.height!=height){old.x=x;old.y=y;old.width=width;old.height=height;try{wm.updateViewLayout(beamActor,old)}catch(_:Exception){clearBeam()}};return}
        val actor=object:View(this){private val ink=Paint(Paint.ANTI_ALIAS_FLAG);private val shape=Path();override fun onDraw(canvas:Canvas){val w=width.toFloat();val h=height.toFloat();shape.reset();shape.moveTo(w*.44f,0f);shape.lineTo(w*.56f,0f);shape.lineTo(w,h);shape.lineTo(0f,h);shape.close();ink.color=Color.argb(65,218,248,158);canvas.drawPath(shape,ink)}}
        val lp=WindowManager.LayoutParams(width,height,WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,PixelFormat.TRANSLUCENT)
        lp.gravity=Gravity.TOP or Gravity.LEFT;lp.alpha=.22f;lp.x=x;lp.y=y
        try{wm.addView(actor,lp);beamActor=actor;beamLayout=lp}catch(_:Exception){clearBeam()}
    }
    private fun clearSky(){
        clearBeam()
        skyActor?.let{try{window?.removeView(it)}catch(_:Exception){}}
        skyActor=null;skyLayout=null;skyKind=0
    }
    private fun updateReentry(area:Rect,p:WindowManager.LayoutParams){
        val wm=window?:return
        val t=(200-restTicks).coerceIn(0,200)
        val tw=minOf(size*3/2,area.width());val th=size*45/100
        val tx=(p.x+size/2-tw/2).coerceIn(0,(area.width()-tw).coerceAtLeast(0))
        val ty=(floorY+size-th).coerceAtLeast(0)
        if(t<180&&skyKind!=3){
            clearSky()
            val tub=object:View(this){private val ink=Paint(Paint.ANTI_ALIAS_FLAG);override fun onDraw(canvas:Canvas){
                canvas.save();canvas.scale(width/100f,height/100f)
                fun o(x:Float,y:Float,r:Float,b:Float,c:Int){ink.color=c;canvas.drawOval(x,y,r,b,ink)}
                o(10f,67f,24f,98f,Color.rgb(115,132,147));o(76f,67f,90f,98f,Color.rgb(115,132,147))
                o(2f,14f,98f,88f,Color.rgb(224,234,240));o(2f,5f,98f,37f,Color.rgb(166,195,211));o(8f,10f,92f,32f,Color.rgb(87,182,221))
                ink.color=Color.rgb(186,221,238);canvas.drawRoundRect(7f,30f,93f,70f,12f,12f,ink)
                val tick=200-restTicks
                if(tick in 70..94){for(i in 0..6){val u=(tick-70)/24f;val xx=50f+(i-3)*14f*u;val yy=12f+u*50f-sin(u*Math.PI).toFloat()*27f;o(xx,yy,xx+5,yy+9,Color.rgb(105,201,240))}}
                if(tick in 110..145){for(i in 0..5){val xx=12f+i*14;val yy=13f-abs(sin(tick*.2f+i))*8;o(xx,yy,xx+13,yy+14,Color.rgb(245,253,255))}}
                canvas.restore()
            }}
            val lp=WindowManager.LayoutParams(tw,th,WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,PixelFormat.TRANSLUCENT)
            lp.gravity=Gravity.TOP or Gravity.LEFT;lp.alpha=.70f;lp.x=tx;lp.y=ty
            try{wm.addView(tub,lp);skyActor=tub;skyLayout=lp;skyKind=3}catch(_:Exception){clearSky();restTicks=0;return}
        }
        val landing=(floorY-size/6).coerceAtLeast(0)
        val q=(t/70f).coerceIn(0f,1f)
        val dip=size/4
        fun ease(v:Float):Float{val u=v.coerceIn(0f,1f);return u*u*(3f-2f*u)}
        p.y=when{
            t<70->(-size+(landing+size)*q*q).toInt()
            t<78->landing+(dip*ease((t-70)/8f)).toInt()
            t<94->landing+(dip*(1f-ease((t-78)/16f))).toInt()
            t<145->landing+(sin((t-94)*.19f)*size*.025f).toInt()
            t<180->(landing+(floorY-landing)*ease((t-145)/35f)-sin((t-145)*Math.PI/35)*size*.55).toInt()
            else->floorY
        }
        skyLayout?.let{lp->if(lp.x!=tx||lp.y!=ty||lp.width!=tw||lp.height!=th){lp.x=tx;lp.y=ty;lp.width=tw;lp.height=th;try{wm.updateViewLayout(skyActor,lp)}catch(_:Exception){clearSky()}}}
        skyActor?.invalidate()
        pet?.visibility=View.VISIBLE
        if(t==70)playJumpEffect()
        if(t>=180)clearSky()
    }
    private fun updateSky(area:Rect,p:WindowManager.LayoutParams){
        if(!custom&&routine==35&&restTicks>0){updateReentry(area,p);return}
        val wm=window?:return
        val mode=if(restTicks>0&&!custom&&routine==34)2 else if(restTicks>0&&(!custom&&routine==28||custom&&kind==3&&routine in 20..21))1 else 0
        if(mode==0){clearSky();skyOriginY=-1;pet?.visibility=View.VISIBLE;return}
        val t=(240-restTicks).coerceIn(0,239)
        if(mode==2&&t in 165..179){clearSky();pet?.visibility=View.INVISIBLE;return}
        val sw=if(mode==1)minOf(size*3/2,area.width()/3,area.height()/3) else minOf(size*3,area.width()/2,area.height()/2)
        val sh=if(mode==1)sw else sw*45/100
        if(sw<24||sh<12)return
        val top=(area.height()/10).coerceAtLeast(0)
        val target=(p.x+size/2-sw/2).coerceIn(0,(area.width()-sw).coerceAtLeast(0))
        val center=(area.width()-sw)/2
        fun mix(x:Int,y:Int,f:Float)=(x+(y-x)*f.coerceIn(0f,1f)).toInt()
        val xx=if(mode==1)(area.width()*3/4-sw/2).coerceIn(0,(area.width()-sw).coerceAtLeast(0)) else when {
            t<40->mix(-sw,center,t/40f)
            t<65->center
            t<90->mix(center,target,(t-65)/25f)
            t<135->target
            t<165->mix(target,area.width(),(t-135)/30f)
            t<200->mix(area.width(),target,(t-180)/20f)
            t<220->target
            else->mix(target,-sw,(t-220)/20f)
        }
        if(mode==2&&skyOriginY<0)skyOriginY=p.y
        val yy=if(mode==1)top else minOf(area.height()*3/10,(skyOriginY-sh-size/2).coerceAtLeast(0))
        if(skyKind!=mode||skyLayout?.width!=sw||skyLayout?.height!=sh){
            clearSky()
            val actor=object:View(this){
                private val brush=Paint(Paint.ANTI_ALIAS_FLAG)
                override fun onDraw(canvas:Canvas){
                    canvas.save();canvas.scale(width/100f,height/100f)
                    fun o(x:Float,y:Float,r:Float,b:Float,c:Int){brush.color=c;canvas.drawOval(x,y,r,b,brush)}
                    if(mode==1){o(2f,2f,98f,98f,Color.rgb(247,237,196));o(20f,23f,40f,43f,Color.rgb(216,204,165));o(53f,54f,76f,77f,Color.rgb(221,209,176));o(64f,17f,77f,30f,Color.rgb(225,213,181))}
                    else{o(2f,43f,98f,87f,Color.rgb(78,100,124));o(28f,4f,72f,64f,Color.rgb(183,225,237));o(40f,13f,60f,51f,Color.rgb(132,188,109));o(44f,24f,48f,34f,Color.BLACK);o(52f,24f,56f,34f,Color.BLACK);o(0f,48f,100f,74f,Color.rgb(160,182,202));for(i in 0..6){val x=9f+i*13f;o(x,58f,x+5f,67f,Color.rgb(255,217,99))}}
                    canvas.restore()
                }
            }
            val lp=WindowManager.LayoutParams(sw,sh,WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,PixelFormat.TRANSLUCENT)
            lp.gravity=Gravity.TOP or Gravity.LEFT;lp.alpha=.70f;lp.x=xx;lp.y=yy
            try{wm.addView(actor,lp);skyActor=actor;skyLayout=lp;skyKind=mode}catch(_:Exception){clearSky()}
        }else{val lp=skyLayout?:return;if(lp.x!=xx||lp.y!=yy){lp.x=xx;lp.y=yy;try{wm.updateViewLayout(skyActor,lp)}catch(_:Exception){clearSky()}}}
        // Lift the real mascot, not a desktop-sized image. No full-screen beam surface.
        if(mode==2&&skyKind==2){
            if(skyOriginY<0)skyOriginY=p.y
            val liftY=(yy+sh-size/3).coerceAtLeast(0)
            p.y=when{t in 90..124->mix(skyOriginY,liftY,(t-90)/34f);t in 125..199->liftY;t in 200..216->mix(liftY,skyOriginY,(t-200)/16f);else->skyOriginY}
            pet?.visibility=if(t in 125..199)View.INVISIBLE else View.VISIBLE
            if(t in 90..124||t in 200..216){val bw=minOf(size,area.width());val by=yy+sh*74/100;val bx=(p.x+size/2-bw/2).coerceIn(0,(area.width()-bw).coerceAtLeast(0));updateBeam(bx,by,bw,(p.y+size/2-by).coerceAtLeast(0))}else clearBeam()
        }
    }
    private var obstacle: View?=null
    private var obstacleTicks=0
    private var puddle=false
    private var obstacleX=0
    private var obstacleWidth=0
    private var landingTicks=0
    private var sheepHardLanding=false
    private var dropped=false
    private var sheepThrowX=0f
    private val sheepTufts=floatArrayOf(22f,48f,39f,36f,58f,38f,66f,51f,40f,56f,23f,58f)
    private val sheepUfoPalette=intArrayOf(-2757478,-13423816,-463400,-3426406,-7246246,-4485255,-1,-11680,-10125935,-4660242,-7684235,-6705477)
    private val sheepUfoIndex=intArrayOf(0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,40,40,40,40,40,40,40,41,41,41,41,41,41,41,42,42,42,42,42,42,43,44,45,44,46,47,48,49,49,48,50,51,52,45,42,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,97,97,97,97,98,98,98,98,98,98,98,98,98,98,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121,122,123,124,125,126,127,128,128,128,128,128,128,128,128,128,128,128,128,128,128,128,128,129,125,130,122,131,119,132,116,133,113,134,110,135,107,136,104,137,101,138,139,139,140,141,142,143,144,145,146,147,148,149,150,151,152,153,154,154,154,154,154,155,156,157,158,159,160,161,162,163,164,165,166,167,168,169,170,171,172,173)
    // Keep each generated initializer far below the JVM 64 KiB method limit.
    private val sheepUfoFrames by lazy { sheepUfoPart0() + sheepUfoPart1() + sheepUfoPart2() + sheepUfoPart3() + sheepUfoPart4() + sheepUfoPart5() + sheepUfoPart6() + sheepUfoPart7() + sheepUfoPart8() + sheepUfoPart9() + sheepUfoPart10() + sheepUfoPart11() + sheepUfoPart12() + sheepUfoPart13() + sheepUfoPart14() }
    private fun sheepUfoPart0():Array<IntArray> = arrayOf(
        intArrayOf(8,80,6,10,1,16,80,6,10,1,24,80,6,10,1,32,80,6,10,1,-2,67,13,12,2,2,57,37,29,3,2,54,14,16,2,10,57,14,16,2,18,54,14,16,2,26,57,14,16,2,30,60,20,23,4,27,58,12,6,4,32,62,7,5,5,38,63,7,9,6,42,65,3,4,1,46,74,4,3,1),
        intArrayOf(9,80,6,10,1,17,80,6,10,1,25,80,6,10,1,33,80,6,10,1,-1,67,13,12,2,3,57,37,29,3,3,54,14,16,2,11,57,14,16,2,19,54,14,16,2,27,57,14,16,2,31,60,20,23,4,28,58,12,6,4,33,62,7,5,5,39,63,7,9,6,43,65,3,4,1,47,74,4,3,1,-66,12,60,15,8,-52,3,32,18,9,-44,5,16,13,10,-41,8,4,5,1,-34,8,4,5,1,-68,15,64,10,11,-60,18,5,4,7,-48,18,5,4,7,-36,18,5,4,7,-24,18,5,4,7,-12,18,5,4,7,-51,26,30,4,8),
        intArrayOf(9,80,6,10,1,17,80,6,10,1,25,80,6,10,1,33,80,6,10,1,-1,67,13,12,2,3,57,37,29,3,3,54,14,16,2,11,57,14,16,2,19,54,14,16,2,27,57,14,16,2,31,60,20,23,4,28,58,12,6,4,33,62,7,5,5,39,63,7,9,6,43,65,3,4,1,47,74,4,3,1,-64,12,60,15,8,-50,3,32,18,9,-42,5,16,13,10,-39,8,4,5,1,-32,8,4,5,1,-66,15,64,10,11,-58,18,5,4,7,-46,18,5,4,7,-34,18,5,4,7,-22,18,5,4,7,-10,18,5,4,7,-49,26,30,4,8),
        intArrayOf(10,80,6,10,1,18,80,6,10,1,26,80,6,10,1,34,80,6,10,1,0,67,13,12,2,4,57,37,29,3,4,54,14,16,2,12,57,14,16,2,20,54,14,16,2,28,57,14,16,2,32,60,20,23,4,29,58,12,6,4,34,62,7,5,5,40,63,7,9,6,44,65,3,4,1,48,74,4,3,1,-62,12,60,15,8,-48,3,32,18,9,-40,5,16,13,10,-37,8,4,5,1,-30,8,4,5,1,-64,15,64,10,11,-56,18,5,4,7,-44,18,5,4,7,-32,18,5,4,7,-20,18,5,4,7,-8,18,5,4,7,-47,26,30,4,8),
        intArrayOf(11,80,6,10,1,19,80,6,10,1,27,80,6,10,1,35,80,6,10,1,1,67,13,12,2,5,57,37,29,3,5,54,14,16,2,13,57,14,16,2,21,54,14,16,2,29,57,14,16,2,33,60,20,23,4,30,58,12,6,4,35,62,7,5,5,41,63,7,9,6,45,65,3,4,1,49,74,4,3,1,-59,12,60,15,8,-45,3,32,18,9,-37,5,16,13,10,-34,8,4,5,1,-27,8,4,5,1,-61,15,64,10,11,-53,18,5,4,7,-41,18,5,4,7,-29,18,5,4,7,-17,18,5,4,7,-5,18,5,4,7,-44,26,30,4,8),
        intArrayOf(11,80,6,10,1,19,80,6,10,1,27,80,6,10,1,35,80,6,10,1,1,67,13,12,2,5,57,37,29,3,5,54,14,16,2,13,57,14,16,2,21,54,14,16,2,29,57,14,16,2,33,60,20,23,4,30,58,12,6,4,35,62,7,5,5,41,63,7,9,6,45,65,3,4,1,49,74,4,3,1,-57,12,60,15,8,-43,3,32,18,9,-35,5,16,13,10,-32,8,4,5,1,-25,8,4,5,1,-59,15,64,10,11,-51,18,5,4,7,-39,18,5,4,7,-27,18,5,4,7,-15,18,5,4,7,-3,18,5,4,7,-42,26,30,4,8),
        intArrayOf(12,80,6,10,1,20,80,6,10,1,28,80,6,10,1,36,80,6,10,1,2,67,13,12,2,6,57,37,29,3,6,54,14,16,2,14,57,14,16,2,22,54,14,16,2,30,57,14,16,2,34,60,20,23,4,31,58,12,6,4,36,62,7,5,5,42,63,7,9,6,46,65,3,4,1,50,74,4,3,1,-55,12,60,15,8,-41,3,32,18,9,-33,5,16,13,10,-30,8,4,5,1,-23,8,4,5,1,-57,15,64,10,11,-49,18,5,4,7,-37,18,5,4,7,-25,18,5,4,7,-13,18,5,4,7,-1,18,5,4,7,-40,26,30,4,8),
        intArrayOf(12,80,6,10,1,20,80,6,10,1,28,80,6,10,1,36,80,6,10,1,2,67,13,12,2,6,57,37,29,3,6,54,14,16,2,14,57,14,16,2,22,54,14,16,2,30,57,14,16,2,34,60,20,23,4,31,58,12,6,4,36,62,7,5,5,42,63,7,9,6,46,65,3,4,1,50,74,4,3,1,-53,12,60,15,8,-39,3,32,18,9,-31,5,16,13,10,-28,8,4,5,1,-21,8,4,5,1,-55,15,64,10,11,-47,18,5,4,7,-35,18,5,4,7,-23,18,5,4,7,-11,18,5,4,7,1,18,5,4,7,-38,26,30,4,8),
        intArrayOf(13,80,6,10,1,21,80,6,10,1,29,80,6,10,1,37,80,6,10,1,3,67,13,12,2,7,57,37,29,3,7,54,14,16,2,15,57,14,16,2,23,54,14,16,2,31,57,14,16,2,35,60,20,23,4,32,58,12,6,4,37,62,7,5,5,43,63,7,9,6,47,65,3,4,1,51,74,4,3,1,-51,12,60,15,8,-37,3,32,18,9,-29,5,16,13,10,-26,8,4,5,1,-19,8,4,5,1,-53,15,64,10,11,-45,18,5,4,7,-33,18,5,4,7,-21,18,5,4,7,-9,18,5,4,7,3,18,5,4,7,-36,26,30,4,8),
        intArrayOf(14,80,6,10,1,22,80,6,10,1,30,80,6,10,1,38,80,6,10,1,4,67,13,12,2,8,57,37,29,3,8,54,14,16,2,16,57,14,16,2,24,54,14,16,2,32,57,14,16,2,36,60,20,23,4,33,58,12,6,4,38,62,7,5,5,44,63,7,9,6,48,65,3,4,1,52,74,4,3,1,-49,12,60,15,8,-35,3,32,18,9,-27,5,16,13,10,-24,8,4,5,1,-17,8,4,5,1,-51,15,64,10,11,-43,18,5,4,7,-31,18,5,4,7,-19,18,5,4,7,-7,18,5,4,7,5,18,5,4,7,-34,26,30,4,8),
        intArrayOf(14,80,6,10,1,22,80,6,10,1,30,80,6,10,1,38,80,6,10,1,4,67,13,12,2,8,57,37,29,3,8,54,14,16,2,16,57,14,16,2,24,54,14,16,2,32,57,14,16,2,36,60,20,23,4,33,58,12,6,4,38,62,7,5,5,44,63,7,9,6,48,65,3,4,1,52,74,4,3,1,-46,12,60,15,8,-32,3,32,18,9,-24,5,16,13,10,-21,8,4,5,1,-14,8,4,5,1,-48,15,64,10,11,-40,18,5,4,7,-28,18,5,4,7,-16,18,5,4,7,-4,18,5,4,7,8,18,5,4,7,-31,26,30,4,8),
        intArrayOf(15,80,6,10,1,23,80,6,10,1,31,80,6,10,1,39,80,6,10,1,5,67,13,12,2,9,57,37,29,3,9,54,14,16,2,17,57,14,16,2,25,54,14,16,2,33,57,14,16,2,37,60,20,23,4,34,58,12,6,4,39,62,7,5,5,45,63,7,9,6,49,65,3,4,1,53,74,4,3,1,-44,12,60,15,8,-30,3,32,18,9,-22,5,16,13,10,-19,8,4,5,1,-12,8,4,5,1,-46,15,64,10,11,-38,18,5,4,7,-26,18,5,4,7,-14,18,5,4,7,-2,18,5,4,7,10,18,5,4,7,-29,26,30,4,8)
    )
    private fun sheepUfoPart1():Array<IntArray> = arrayOf(
        intArrayOf(16,80,6,10,1,24,80,6,10,1,32,80,6,10,1,40,80,6,10,1,6,67,13,12,2,10,57,37,29,3,10,54,14,16,2,18,57,14,16,2,26,54,14,16,2,34,57,14,16,2,38,60,20,23,4,35,58,12,6,4,40,62,7,5,5,46,63,7,9,6,50,65,3,4,1,54,74,4,3,1,-42,12,60,15,8,-28,3,32,18,9,-20,5,16,13,10,-17,8,4,5,1,-10,8,4,5,1,-44,15,64,10,11,-36,18,5,4,7,-24,18,5,4,7,-12,18,5,4,7,0,18,5,4,7,12,18,5,4,7,-27,26,30,4,8),
        intArrayOf(16,80,6,10,1,24,80,6,10,1,32,80,6,10,1,40,80,6,10,1,6,67,13,12,2,10,57,37,29,3,10,54,14,16,2,18,57,14,16,2,26,54,14,16,2,34,57,14,16,2,38,60,20,23,4,35,58,12,6,4,40,62,7,5,5,46,63,7,9,6,50,65,3,4,1,54,74,4,3,1,-40,12,60,15,8,-26,3,32,18,9,-18,5,16,13,10,-15,8,4,5,1,-8,8,4,5,1,-42,15,64,10,11,-34,18,5,4,7,-22,18,5,4,7,-10,18,5,4,7,2,18,5,4,7,14,18,5,4,7,-25,26,30,4,8),
        intArrayOf(17,80,6,10,1,25,80,6,10,1,33,80,6,10,1,41,80,6,10,1,7,67,13,12,2,11,57,37,29,3,11,54,14,16,2,19,57,14,16,2,27,54,14,16,2,35,57,14,16,2,39,60,20,23,4,36,58,12,6,4,41,62,7,5,5,47,63,7,9,6,51,65,3,4,1,55,74,4,3,1,-38,12,60,15,8,-24,3,32,18,9,-16,5,16,13,10,-13,8,4,5,1,-6,8,4,5,1,-40,15,64,10,11,-32,18,5,4,7,-20,18,5,4,7,-8,18,5,4,7,4,18,5,4,7,16,18,5,4,7,-23,26,30,4,8),
        intArrayOf(17,80,6,10,1,25,80,6,10,1,33,80,6,10,1,41,80,6,10,1,7,67,13,12,2,11,57,37,29,3,11,54,14,16,2,19,57,14,16,2,27,54,14,16,2,35,57,14,16,2,39,60,20,23,4,36,58,12,6,4,41,62,7,5,5,47,63,7,9,6,51,65,3,4,1,55,74,4,3,1,-36,12,60,15,8,-22,3,32,18,9,-14,5,16,13,10,-11,8,4,5,1,-4,8,4,5,1,-38,15,64,10,11,-30,18,5,4,7,-18,18,5,4,7,-6,18,5,4,7,6,18,5,4,7,18,18,5,4,7,-21,26,30,4,8),
        intArrayOf(18,80,6,10,1,26,80,6,10,1,34,80,6,10,1,42,80,6,10,1,8,67,13,12,2,12,57,37,29,3,12,54,14,16,2,20,57,14,16,2,28,54,14,16,2,36,57,14,16,2,40,60,20,23,4,37,58,12,6,4,42,62,7,5,5,48,63,7,9,6,52,65,3,4,1,56,74,4,3,1,-34,12,60,15,8,-20,3,32,18,9,-12,5,16,13,10,-9,8,4,5,1,-2,8,4,5,1,-36,15,64,10,11,-28,18,5,4,7,-16,18,5,4,7,-4,18,5,4,7,8,18,5,4,7,20,18,5,4,7,-19,26,30,4,8),
        intArrayOf(19,80,6,10,1,27,80,6,10,1,35,80,6,10,1,43,80,6,10,1,9,67,13,12,2,13,57,37,29,3,13,54,14,16,2,21,57,14,16,2,29,54,14,16,2,37,57,14,16,2,41,60,20,23,4,38,58,12,6,4,43,62,7,5,5,49,63,7,9,6,53,65,3,4,1,57,74,4,3,1,-31,12,60,15,8,-17,3,32,18,9,-9,5,16,13,10,-6,8,4,5,1,1,8,4,5,1,-33,15,64,10,11,-25,18,5,4,7,-13,18,5,4,7,-1,18,5,4,7,11,18,5,4,7,23,18,5,4,7,-16,26,30,4,8),
        intArrayOf(19,80,6,10,1,27,80,6,10,1,35,80,6,10,1,43,80,6,10,1,9,67,13,12,2,13,57,37,29,3,13,54,14,16,2,21,57,14,16,2,29,54,14,16,2,37,57,14,16,2,41,60,20,23,4,38,58,12,6,4,43,62,7,5,5,49,63,7,9,6,53,65,3,4,1,57,74,4,3,1,-29,12,60,15,8,-15,3,32,18,9,-7,5,16,13,10,-4,8,4,5,1,3,8,4,5,1,-31,15,64,10,11,-23,18,5,4,7,-11,18,5,4,7,1,18,5,4,7,13,18,5,4,7,25,18,5,4,7,-14,26,30,4,8),
        intArrayOf(20,80,6,10,1,28,80,6,10,1,36,80,6,10,1,44,80,6,10,1,10,67,13,12,2,14,57,37,29,3,14,54,14,16,2,22,57,14,16,2,30,54,14,16,2,38,57,14,16,2,42,60,20,23,4,39,58,12,6,4,44,62,7,5,5,50,63,7,9,6,54,65,3,4,1,58,74,4,3,1,-27,12,60,15,8,-13,3,32,18,9,-5,5,16,13,10,-2,8,4,5,1,5,8,4,5,1,-29,15,64,10,11,-21,18,5,4,7,-9,18,5,4,7,3,18,5,4,7,15,18,5,4,7,27,18,5,4,7,-12,26,30,4,8),
        intArrayOf(21,80,6,10,1,29,80,6,10,1,37,80,6,10,1,45,80,6,10,1,11,67,13,12,2,15,57,37,29,3,15,54,14,16,2,23,57,14,16,2,31,54,14,16,2,39,57,14,16,2,43,60,20,23,4,40,58,12,6,4,45,62,7,5,5,51,63,7,9,6,55,65,3,4,1,59,74,4,3,1,-25,12,60,15,8,-11,3,32,18,9,-3,5,16,13,10,0,8,4,5,1,7,8,4,5,1,-27,15,64,10,11,-19,18,5,4,7,-7,18,5,4,7,5,18,5,4,7,17,18,5,4,7,29,18,5,4,7,-10,26,30,4,8),
        intArrayOf(21,80,6,10,1,29,80,6,10,1,37,80,6,10,1,45,80,6,10,1,11,67,13,12,2,15,57,37,29,3,15,54,14,16,2,23,57,14,16,2,31,54,14,16,2,39,57,14,16,2,43,60,20,23,4,40,58,12,6,4,45,62,7,5,5,51,63,7,9,6,55,65,3,4,1,59,74,4,3,1,-23,12,60,15,8,-9,3,32,18,9,-1,5,16,13,10,2,8,4,5,1,9,8,4,5,1,-25,15,64,10,11,-17,18,5,4,7,-5,18,5,4,7,7,18,5,4,7,19,18,5,4,7,31,18,5,4,7,-8,26,30,4,8),
        intArrayOf(22,80,6,10,1,30,80,6,10,1,38,80,6,10,1,46,80,6,10,1,12,67,13,12,2,16,57,37,29,3,16,54,14,16,2,24,57,14,16,2,32,54,14,16,2,40,57,14,16,2,44,60,20,23,4,41,58,12,6,4,46,62,7,5,5,52,63,7,9,6,56,65,3,4,1,60,74,4,3,1,-21,12,60,15,8,-7,3,32,18,9,1,5,16,13,10,4,8,4,5,1,11,8,4,5,1,-23,15,64,10,11,-15,18,5,4,7,-3,18,5,4,7,9,18,5,4,7,21,18,5,4,7,33,18,5,4,7,-6,26,30,4,8),
        intArrayOf(22,80,6,10,1,30,80,6,10,1,38,80,6,10,1,46,80,6,10,1,12,67,13,12,2,16,57,37,29,3,16,54,14,16,2,24,57,14,16,2,32,54,14,16,2,40,57,14,16,2,44,60,20,23,4,41,58,12,6,4,46,62,7,5,5,52,63,7,9,6,56,65,3,4,1,60,74,4,3,1,-19,12,60,15,8,-5,3,32,18,9,3,5,16,13,10,6,8,4,5,1,13,8,4,5,1,-21,15,64,10,11,-13,18,5,4,7,-1,18,5,4,7,11,18,5,4,7,23,18,5,4,7,35,18,5,4,7,-4,26,30,4,8)
    )
    private fun sheepUfoPart2():Array<IntArray> = arrayOf(
        intArrayOf(23,80,6,10,1,31,80,6,10,1,39,80,6,10,1,47,80,6,10,1,13,67,13,12,2,17,57,37,29,3,17,54,14,16,2,25,57,14,16,2,33,54,14,16,2,41,57,14,16,2,45,60,20,23,4,42,58,12,6,4,47,62,7,5,5,53,63,7,9,6,57,65,3,4,1,61,74,4,3,1,-16,12,60,15,8,-2,3,32,18,9,6,5,16,13,10,9,8,4,5,1,16,8,4,5,1,-18,15,64,10,11,-10,18,5,4,7,2,18,5,4,7,14,18,5,4,7,26,18,5,4,7,38,18,5,4,7,-1,26,30,4,8),
        intArrayOf(24,80,6,10,1,32,80,6,10,1,40,80,6,10,1,48,80,6,10,1,14,67,13,12,2,18,57,37,29,3,18,54,14,16,2,26,57,14,16,2,34,54,14,16,2,42,57,14,16,2,46,60,20,23,4,43,58,12,6,4,48,62,7,5,5,54,63,7,9,6,58,65,3,4,1,62,74,4,3,1,-14,12,60,15,8,0,3,32,18,9,8,5,16,13,10,11,8,4,5,1,18,8,4,5,1,-16,15,64,10,11,-8,18,5,4,7,4,18,5,4,7,16,18,5,4,7,28,18,5,4,7,40,18,5,4,7,1,26,30,4,8),
        intArrayOf(24,80,6,10,1,32,80,6,10,1,40,80,6,10,1,48,80,6,10,1,14,67,13,12,2,18,57,37,29,3,18,54,14,16,2,26,57,14,16,2,34,54,14,16,2,42,57,14,16,2,46,60,20,23,4,43,58,12,6,4,48,62,7,5,5,54,63,7,9,6,58,65,3,4,1,62,74,4,3,1,-12,12,60,15,8,2,3,32,18,9,10,5,16,13,10,13,8,4,5,1,20,8,4,5,1,-14,15,64,10,11,-6,18,5,4,7,6,18,5,4,7,18,18,5,4,7,30,18,5,4,7,42,18,5,4,7,3,26,30,4,8),
        intArrayOf(25,80,6,10,1,33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,15,67,13,12,2,19,57,37,29,3,19,54,14,16,2,27,57,14,16,2,35,54,14,16,2,43,57,14,16,2,47,60,20,23,4,44,58,12,6,4,49,62,7,5,5,55,63,7,9,6,59,65,3,4,1,63,74,4,3,1,-10,12,60,15,8,4,3,32,18,9,12,5,16,13,10,15,8,4,5,1,22,8,4,5,1,-12,15,64,10,11,-4,18,5,4,7,8,18,5,4,7,20,18,5,4,7,32,18,5,4,7,44,18,5,4,7,5,26,30,4,8),
        intArrayOf(26,80,6,10,1,34,80,6,10,1,42,80,6,10,1,50,80,6,10,1,16,67,13,12,2,20,57,37,29,3,20,54,14,16,2,28,57,14,16,2,36,54,14,16,2,44,57,14,16,2,48,60,20,23,4,45,58,12,6,4,50,62,7,5,5,56,63,7,9,6,60,65,3,4,1,64,74,4,3,1,-8,12,60,15,8,6,3,32,18,9,14,5,16,13,10,17,8,4,5,1,24,8,4,5,1,-10,15,64,10,11,-2,18,5,4,7,10,18,5,4,7,22,18,5,4,7,34,18,5,4,7,46,18,5,4,7,7,26,30,4,8),
        intArrayOf(26,80,6,10,1,34,80,6,10,1,42,80,6,10,1,50,80,6,10,1,16,67,13,12,2,20,57,37,29,3,20,54,14,16,2,28,57,14,16,2,36,54,14,16,2,44,57,14,16,2,48,60,20,23,4,45,58,12,6,4,50,62,7,5,5,56,63,7,9,6,60,65,3,4,1,64,74,4,3,1,-6,12,60,15,8,8,3,32,18,9,16,5,16,13,10,19,8,4,5,1,26,8,4,5,1,-8,15,64,10,11,0,18,5,4,7,12,18,5,4,7,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,9,26,30,4,8),
        intArrayOf(27,80,6,10,1,35,80,6,10,1,43,80,6,10,1,51,80,6,10,1,17,67,13,12,2,21,57,37,29,3,21,54,14,16,2,29,57,14,16,2,37,54,14,16,2,45,57,14,16,2,49,60,20,23,4,46,58,12,6,4,51,62,7,5,5,57,63,7,9,6,61,65,3,4,1,65,74,4,3,1,-3,12,60,15,8,11,3,32,18,9,19,5,16,13,10,22,8,4,5,1,29,8,4,5,1,-5,15,64,10,11,3,18,5,4,7,15,18,5,4,7,27,18,5,4,7,39,18,5,4,7,51,18,5,4,7,12,26,30,4,8),
        intArrayOf(27,80,6,10,1,35,80,6,10,1,43,80,6,10,1,51,80,6,10,1,17,67,13,12,2,21,57,37,29,3,21,54,14,16,2,29,57,14,16,2,37,54,14,16,2,45,57,14,16,2,49,60,20,23,4,46,58,12,6,4,51,62,7,5,5,57,63,7,9,6,61,65,3,4,1,65,74,4,3,1,-1,12,60,15,8,13,3,32,18,9,21,5,16,13,10,24,8,4,5,1,31,8,4,5,1,-3,15,64,10,11,5,18,5,4,7,17,18,5,4,7,29,18,5,4,7,41,18,5,4,7,53,18,5,4,7,14,26,30,4,8),
        intArrayOf(28,80,6,10,1,36,80,6,10,1,44,80,6,10,1,52,80,6,10,1,18,67,13,12,2,22,57,37,29,3,22,54,14,16,2,30,57,14,16,2,38,54,14,16,2,46,57,14,16,2,50,60,20,23,4,47,58,12,6,4,52,62,7,5,5,58,63,7,9,6,62,65,3,4,1,66,74,4,3,1,1,12,60,15,8,15,3,32,18,9,23,5,16,13,10,26,8,4,5,1,33,8,4,5,1,-1,15,64,10,11,7,18,5,4,7,19,18,5,4,7,31,18,5,4,7,43,18,5,4,7,55,18,5,4,7,16,26,30,4,8),
        intArrayOf(29,80,6,10,1,37,80,6,10,1,45,80,6,10,1,53,80,6,10,1,19,67,13,12,2,23,57,37,29,3,23,54,14,16,2,31,57,14,16,2,39,54,14,16,2,47,57,14,16,2,51,60,20,23,4,48,58,12,6,4,53,62,7,5,5,59,63,7,9,6,63,65,3,4,1,67,74,4,3,1,3,12,60,15,8,17,3,32,18,9,25,5,16,13,10,28,8,4,5,1,35,8,4,5,1,1,15,64,10,11,9,18,5,4,7,21,18,5,4,7,33,18,5,4,7,45,18,5,4,7,57,18,5,4,7,18,26,30,4,8),
        intArrayOf(29,80,6,10,1,37,80,6,10,1,45,80,6,10,1,53,80,6,10,1,19,67,13,12,2,23,57,37,29,3,23,54,14,16,2,31,57,14,16,2,39,54,14,16,2,47,57,14,16,2,51,60,20,23,4,48,58,12,6,4,53,62,7,5,5,59,63,7,9,6,63,65,3,4,1,67,74,4,3,1,5,12,60,15,8,19,3,32,18,9,27,5,16,13,10,30,8,4,5,1,37,8,4,5,1,3,15,64,10,11,11,18,5,4,7,23,18,5,4,7,35,18,5,4,7,47,18,5,4,7,59,18,5,4,7,20,26,30,4,8),
        intArrayOf(30,80,6,10,1,38,80,6,10,1,46,80,6,10,1,54,80,6,10,1,20,67,13,12,2,24,57,37,29,3,24,54,14,16,2,32,57,14,16,2,40,54,14,16,2,48,57,14,16,2,52,60,20,23,4,49,58,12,6,4,54,62,7,5,5,60,63,7,9,6,64,65,3,4,1,68,74,4,3,1,7,12,60,15,8,21,3,32,18,9,29,5,16,13,10,32,8,4,5,1,39,8,4,5,1,5,15,64,10,11,13,18,5,4,7,25,18,5,4,7,37,18,5,4,7,49,18,5,4,7,61,18,5,4,7,22,26,30,4,8)
    )
    private fun sheepUfoPart3():Array<IntArray> = arrayOf(
        intArrayOf(31,80,6,10,1,39,80,6,10,1,47,80,6,10,1,55,80,6,10,1,21,67,13,12,2,25,57,37,29,3,25,54,14,16,2,33,57,14,16,2,41,54,14,16,2,49,57,14,16,2,53,60,20,23,4,50,58,12,6,4,55,62,7,5,5,61,63,7,9,6,65,65,3,4,1,69,74,4,3,1,9,12,60,15,8,23,3,32,18,9,31,5,16,13,10,34,8,4,5,1,41,8,4,5,1,7,15,64,10,11,15,18,5,4,7,27,18,5,4,7,39,18,5,4,7,51,18,5,4,7,63,18,5,4,7,24,26,30,4,8),
        intArrayOf(31,80,6,10,1,39,80,6,10,1,47,80,6,10,1,55,80,6,10,1,21,67,13,12,2,25,57,37,29,3,25,54,14,16,2,33,57,14,16,2,41,54,14,16,2,49,57,14,16,2,53,60,20,23,4,50,58,12,6,4,55,62,7,5,5,61,63,7,9,6,65,65,3,4,1,69,74,4,3,1,12,12,60,15,8,26,3,32,18,9,34,5,16,13,10,37,8,4,5,1,44,8,4,5,1,10,15,64,10,11,18,18,5,4,7,30,18,5,4,7,42,18,5,4,7,54,18,5,4,7,66,18,5,4,7,27,26,30,4,8),
        intArrayOf(32,80,6,10,1,40,80,6,10,1,48,80,6,10,1,56,80,6,10,1,22,67,13,12,2,26,57,37,29,3,26,54,14,16,2,34,57,14,16,2,42,54,14,16,2,50,57,14,16,2,54,60,20,23,4,51,58,12,6,4,56,62,7,5,5,62,63,7,9,6,66,65,3,4,1,70,74,4,3,1,14,12,60,15,8,28,3,32,18,9,36,5,16,13,10,39,8,4,5,1,46,8,4,5,1,12,15,64,10,11,20,18,5,4,7,32,18,5,4,7,44,18,5,4,7,56,18,5,4,7,68,18,5,4,7,29,26,30,4,8),
        intArrayOf(32,80,6,10,1,40,80,6,10,1,48,80,6,10,1,56,80,6,10,1,22,67,13,12,2,26,57,37,29,3,26,54,14,16,2,34,57,14,16,2,42,54,14,16,2,50,57,14,16,2,54,60,20,23,4,51,58,12,6,4,56,62,7,5,5,62,63,7,9,6,66,65,3,4,1,70,74,4,3,1,16,12,60,15,8,30,3,32,18,9,38,5,16,13,10,41,8,4,5,1,48,8,4,5,1,14,15,64,10,11,22,18,5,4,7,34,18,5,4,7,46,18,5,4,7,58,18,5,4,7,70,18,5,4,7,31,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,77,6,10,1,41,83,6,10,1,49,77,6,10,1,57,83,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,10,9,6,67,65,3,4,1,71,74,4,3,1,65,77,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,37,77,6,10,1,45,83,6,10,1,53,77,6,10,1,61,83,6,10,1,27,67,13,12,2,31,57,37,29,3,31,54,14,16,2,39,57,14,16,2,47,54,14,16,2,55,57,14,16,2,59,60,20,23,4,56,58,12,6,4,61,62,7,5,5,67,63,10,9,6,71,65,3,4,1,75,74,4,3,1,69,77,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,39,77,6,10,1,47,83,6,10,1,55,77,6,10,1,63,83,6,10,1,29,67,13,12,2,33,57,37,29,3,33,54,14,16,2,41,57,14,16,2,49,54,14,16,2,57,57,14,16,2,61,60,20,23,4,58,58,12,6,4,63,62,7,5,5,69,63,10,9,6,73,65,3,4,1,77,74,4,3,1,71,77,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,40,77,6,10,1,48,83,6,10,1,56,77,6,10,1,64,83,6,10,1,30,67,13,12,2,34,57,37,29,3,34,54,14,16,2,42,57,14,16,2,50,54,14,16,2,58,57,14,16,2,62,60,20,23,4,59,58,12,6,4,64,62,7,5,5,70,63,10,9,6,74,65,3,4,1,78,74,4,3,1,72,77,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,36,77,6,10,1,44,83,6,10,1,52,77,6,10,1,60,83,6,10,1,26,67,13,12,2,30,57,37,29,3,30,54,14,16,2,38,57,14,16,2,46,54,14,16,2,54,57,14,16,2,58,60,20,23,4,55,58,12,6,4,60,62,7,5,5,66,63,10,9,6,70,65,3,4,1,74,74,4,3,1,68,77,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,32,77,6,10,1,40,83,6,10,1,48,77,6,10,1,56,83,6,10,1,22,67,13,12,2,26,57,37,29,3,26,54,14,16,2,34,57,14,16,2,42,54,14,16,2,50,57,14,16,2,54,60,20,23,4,51,58,12,6,4,56,62,7,5,5,62,63,10,9,6,66,65,3,4,1,70,74,4,3,1,64,77,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8)
    )
    private fun sheepUfoPart4():Array<IntArray> = arrayOf(
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,28,77,6,10,1,36,83,6,10,1,44,77,6,10,1,52,83,6,10,1,18,67,13,12,2,22,57,37,29,3,22,54,14,16,2,30,57,14,16,2,38,54,14,16,2,46,57,14,16,2,50,60,20,23,4,47,58,12,6,4,52,62,7,5,5,58,63,10,9,6,62,65,3,4,1,66,74,4,3,1,60,77,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,26,77,6,10,1,34,83,6,10,1,42,77,6,10,1,50,83,6,10,1,16,67,13,12,2,20,57,37,29,3,20,54,14,16,2,28,57,14,16,2,36,54,14,16,2,44,57,14,16,2,48,60,20,23,4,45,58,12,6,4,50,62,7,5,5,56,63,10,9,6,60,65,3,4,1,64,74,4,3,1,58,77,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,31,77,6,10,1,39,83,6,10,1,47,77,6,10,1,55,83,6,10,1,21,67,13,12,2,25,57,37,29,3,25,54,14,16,2,33,57,14,16,2,41,54,14,16,2,49,57,14,16,2,53,60,20,23,4,50,58,12,6,4,55,62,7,5,5,61,63,10,9,6,65,65,3,4,1,69,74,4,3,1,63,77,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,35,77,6,10,1,43,83,6,10,1,51,77,6,10,1,59,83,6,10,1,25,67,13,12,2,29,57,37,29,3,29,54,14,16,2,37,57,14,16,2,45,54,14,16,2,53,57,14,16,2,57,60,20,23,4,54,58,12,6,4,59,62,7,5,5,65,63,10,9,6,69,65,3,4,1,73,74,4,3,1,67,77,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,38,77,6,10,1,46,83,6,10,1,54,77,6,10,1,62,83,6,10,1,28,67,13,12,2,32,57,37,29,3,32,54,14,16,2,40,57,14,16,2,48,54,14,16,2,56,57,14,16,2,60,60,20,23,4,57,58,12,6,4,62,62,7,5,5,68,63,10,9,6,72,65,3,4,1,76,74,4,3,1,70,77,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,76,6,10,1,41,82,6,10,1,49,76,6,10,1,57,82,6,10,1,23,66,13,12,2,27,56,37,29,3,27,53,14,16,2,35,56,14,16,2,43,53,14,16,2,51,56,14,16,2,55,59,20,23,4,52,57,12,6,4,57,61,7,5,5,63,62,10,9,6,67,64,3,4,1,71,73,4,3,1,65,76,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,77,6,10,1,41,79,6,10,1,49,77,6,10,1,57,79,6,10,1,23,65,13,12,2,27,55,37,29,3,27,52,14,16,2,35,55,14,16,2,43,52,14,16,2,51,55,14,16,2,55,58,20,23,4,52,56,12,6,4,57,60,7,5,5,63,61,10,9,6,67,63,3,4,1,71,72,4,3,1,65,75,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,79,6,10,1,41,75,6,10,1,49,79,6,10,1,57,75,6,10,1,23,64,13,12,2,27,54,37,29,3,27,51,14,16,2,35,54,14,16,2,43,51,14,16,2,51,54,14,16,2,55,57,20,23,4,52,55,12,6,4,57,59,7,5,5,63,60,10,9,6,67,62,3,4,1,71,71,4,3,1,65,74,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,77,6,10,1,41,73,6,10,1,49,77,6,10,1,57,73,6,10,1,23,62,13,12,2,27,52,37,29,3,27,49,14,16,2,35,52,14,16,2,43,49,14,16,2,51,52,14,16,2,55,55,20,23,4,52,53,12,6,4,57,57,7,5,5,63,58,10,9,6,67,60,3,4,1,71,69,4,3,1,65,72,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,73,6,10,1,41,75,6,10,1,49,73,6,10,1,57,75,6,10,1,23,61,13,12,2,27,51,37,29,3,27,48,14,16,2,35,51,14,16,2,43,48,14,16,2,51,51,14,16,2,55,54,20,23,4,52,52,12,6,4,57,56,7,5,5,63,57,10,9,6,67,59,3,4,1,71,68,4,3,1,65,71,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,70,6,10,1,41,76,6,10,1,49,70,6,10,1,57,76,6,10,1,23,60,13,12,2,27,50,37,29,3,27,47,14,16,2,35,50,14,16,2,43,47,14,16,2,51,50,14,16,2,55,53,20,23,4,52,51,12,6,4,57,55,7,5,5,63,56,10,9,6,67,58,3,4,1,71,67,4,3,1,65,70,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,69,6,10,1,41,75,6,10,1,49,69,6,10,1,57,75,6,10,1,23,59,13,12,2,27,49,37,29,3,27,46,14,16,2,35,49,14,16,2,43,46,14,16,2,51,49,14,16,2,55,52,20,23,4,52,50,12,6,4,57,54,7,5,5,63,55,10,9,6,67,57,3,4,1,71,66,4,3,1,65,69,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8)
    )
    private fun sheepUfoPart5():Array<IntArray> = arrayOf(
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,71,6,10,1,41,71,6,10,1,49,71,6,10,1,57,71,6,10,1,23,58,13,12,2,27,48,37,29,3,27,45,14,16,2,35,48,14,16,2,43,45,14,16,2,51,48,14,16,2,55,51,20,23,4,52,49,12,6,4,57,53,7,5,5,63,54,10,9,6,67,56,3,4,1,71,65,4,3,1,65,68,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,72,6,10,1,41,68,6,10,1,49,72,6,10,1,57,68,6,10,1,23,57,13,12,2,27,47,37,29,3,27,44,14,16,2,35,47,14,16,2,43,44,14,16,2,51,47,14,16,2,55,50,20,23,4,52,48,12,6,4,57,52,7,5,5,63,53,10,9,6,67,55,3,4,1,71,64,4,3,1,65,67,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,70,6,10,1,41,66,6,10,1,49,70,6,10,1,57,66,6,10,1,23,55,13,12,2,27,45,37,29,3,27,42,14,16,2,35,45,14,16,2,43,42,14,16,2,51,45,14,16,2,55,48,20,23,4,52,46,12,6,4,57,50,7,5,5,63,51,10,9,6,67,53,3,4,1,71,62,4,3,1,65,65,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,66,6,10,1,41,68,6,10,1,49,66,6,10,1,57,68,6,10,1,23,54,13,12,2,27,44,37,29,3,27,41,14,16,2,35,44,14,16,2,43,41,14,16,2,51,44,14,16,2,55,47,20,23,4,52,45,12,6,4,57,49,7,5,5,63,50,10,9,6,67,52,3,4,1,71,61,4,3,1,65,64,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,63,6,10,1,41,69,6,10,1,49,63,6,10,1,57,69,6,10,1,23,53,13,12,2,27,43,37,29,3,27,40,14,16,2,35,43,14,16,2,43,40,14,16,2,51,43,14,16,2,55,46,20,23,4,52,44,12,6,4,57,48,7,5,5,63,49,10,9,6,67,51,3,4,1,71,60,4,3,1,65,63,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,62,6,10,1,41,68,6,10,1,49,62,6,10,1,57,68,6,10,1,23,52,13,12,2,27,42,37,29,3,27,39,14,16,2,35,42,14,16,2,43,39,14,16,2,51,42,14,16,2,55,45,20,23,4,52,43,12,6,4,57,47,7,5,5,63,48,10,9,6,67,50,3,4,1,71,59,4,3,1,65,62,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,64,6,10,1,41,64,6,10,1,49,64,6,10,1,57,64,6,10,1,23,51,13,12,2,27,41,37,29,3,27,38,14,16,2,35,41,14,16,2,43,38,14,16,2,51,41,14,16,2,55,44,20,23,4,52,42,12,6,4,57,46,7,5,5,63,47,10,9,6,67,49,3,4,1,71,58,4,3,1,65,61,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,65,6,10,1,41,61,6,10,1,49,65,6,10,1,57,61,6,10,1,23,50,13,12,2,27,40,37,29,3,27,37,14,16,2,35,40,14,16,2,43,37,14,16,2,51,40,14,16,2,55,43,20,23,4,52,41,12,6,4,57,45,7,5,5,63,46,10,9,6,67,48,3,4,1,71,57,4,3,1,65,60,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,65,6,10,1,41,59,6,10,1,49,65,6,10,1,57,59,6,10,1,23,49,13,12,2,27,39,37,29,3,27,36,14,16,2,35,39,14,16,2,43,36,14,16,2,51,39,14,16,2,55,42,20,23,4,52,40,12,6,4,57,44,7,5,5,63,45,10,9,6,67,47,3,4,1,71,56,4,3,1,65,59,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,59,6,10,1,41,61,6,10,1,49,59,6,10,1,57,61,6,10,1,23,47,13,12,2,27,37,37,29,3,27,34,14,16,2,35,37,14,16,2,43,34,14,16,2,51,37,14,16,2,55,40,20,23,4,52,38,12,6,4,57,42,7,5,5,63,43,10,9,6,67,45,3,4,1,71,54,4,3,1,65,57,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,56,6,10,1,41,62,6,10,1,49,56,6,10,1,57,62,6,10,1,23,46,13,12,2,27,36,37,29,3,27,33,14,16,2,35,36,14,16,2,43,33,14,16,2,51,36,14,16,2,55,39,20,23,4,52,37,12,6,4,57,41,7,5,5,63,42,10,9,6,67,44,3,4,1,71,53,4,3,1,65,56,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,55,6,10,1,41,61,6,10,1,49,55,6,10,1,57,61,6,10,1,23,45,13,12,2,27,35,37,29,3,27,32,14,16,2,35,35,14,16,2,43,32,14,16,2,51,35,14,16,2,55,38,20,23,4,52,36,12,6,4,57,40,7,5,5,63,41,10,9,6,67,43,3,4,1,71,52,4,3,1,65,55,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8)
    )
    private fun sheepUfoPart6():Array<IntArray> = arrayOf(
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,57,6,10,1,41,57,6,10,1,49,57,6,10,1,57,57,6,10,1,23,44,13,12,2,27,34,37,29,3,27,31,14,16,2,35,34,14,16,2,43,31,14,16,2,51,34,14,16,2,55,37,20,23,4,52,35,12,6,4,57,39,7,5,5,63,40,10,9,6,67,42,3,4,1,71,51,4,3,1,65,54,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,58,6,10,1,41,54,6,10,1,49,58,6,10,1,57,54,6,10,1,23,43,13,12,2,27,33,37,29,3,27,30,14,16,2,35,33,14,16,2,43,30,14,16,2,51,33,14,16,2,55,36,20,23,4,52,34,12,6,4,57,38,7,5,5,63,39,10,9,6,67,41,3,4,1,71,50,4,3,1,65,53,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,58,6,10,1,41,52,6,10,1,49,58,6,10,1,57,52,6,10,1,23,42,13,12,2,27,32,37,29,3,27,29,14,16,2,35,32,14,16,2,43,29,14,16,2,51,32,14,16,2,55,35,20,23,4,52,33,12,6,4,57,37,7,5,5,63,38,10,9,6,67,40,3,4,1,71,49,4,3,1,65,52,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,52,6,10,1,41,54,6,10,1,49,52,6,10,1,57,54,6,10,1,23,40,13,12,2,27,30,37,29,3,27,27,14,16,2,35,30,14,16,2,43,27,14,16,2,51,30,14,16,2,55,33,20,23,4,52,31,12,6,4,57,35,7,5,5,63,36,10,9,6,67,38,3,4,1,71,47,4,3,1,65,50,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,49,6,10,1,41,55,6,10,1,49,49,6,10,1,57,55,6,10,1,23,39,13,12,2,27,29,37,29,3,27,26,14,16,2,35,29,14,16,2,43,26,14,16,2,51,29,14,16,2,55,32,20,23,4,52,30,12,6,4,57,34,7,5,5,63,35,10,9,6,67,37,3,4,1,71,46,4,3,1,65,49,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,48,6,10,1,41,54,6,10,1,49,48,6,10,1,57,54,6,10,1,23,38,13,12,2,27,28,37,29,3,27,25,14,16,2,35,28,14,16,2,43,25,14,16,2,51,28,14,16,2,55,31,20,23,4,52,29,12,6,4,57,33,7,5,5,63,34,10,9,6,67,36,3,4,1,71,45,4,3,1,65,48,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,50,6,10,1,41,50,6,10,1,49,50,6,10,1,57,50,6,10,1,23,37,13,12,2,27,27,37,29,3,27,24,14,16,2,35,27,14,16,2,43,24,14,16,2,51,27,14,16,2,55,30,20,23,4,52,28,12,6,4,57,32,7,5,5,63,33,10,9,6,67,35,3,4,1,71,44,4,3,1,65,47,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,51,6,10,1,41,47,6,10,1,49,51,6,10,1,57,47,6,10,1,23,36,13,12,2,27,26,37,29,3,27,23,14,16,2,35,26,14,16,2,43,23,14,16,2,51,26,14,16,2,55,29,20,23,4,52,27,12,6,4,57,31,7,5,5,63,32,10,9,6,67,34,3,4,1,71,43,4,3,1,65,46,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,51,6,10,1,41,45,6,10,1,49,51,6,10,1,57,45,6,10,1,23,35,13,12,2,27,25,37,29,3,27,22,14,16,2,35,25,14,16,2,43,22,14,16,2,51,25,14,16,2,55,28,20,23,4,52,26,12,6,4,57,30,7,5,5,63,31,10,9,6,67,33,3,4,1,71,42,4,3,1,65,45,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,45,6,10,1,41,47,6,10,1,49,45,6,10,1,57,47,6,10,1,23,33,13,12,2,27,23,37,29,3,27,20,14,16,2,35,23,14,16,2,43,20,14,16,2,51,23,14,16,2,55,26,20,23,4,52,24,12,6,4,57,28,7,5,5,63,29,10,9,6,67,31,3,4,1,71,40,4,3,1,65,43,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,42,6,10,1,41,48,6,10,1,49,42,6,10,1,57,48,6,10,1,23,32,13,12,2,27,22,37,29,3,27,19,14,16,2,35,22,14,16,2,43,19,14,16,2,51,22,14,16,2,55,25,20,23,4,52,23,12,6,4,57,27,7,5,5,63,28,10,9,6,67,30,3,4,1,71,39,4,3,1,65,42,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,42,6,10,1,41,46,6,10,1,49,42,6,10,1,57,46,6,10,1,23,31,13,12,2,27,21,37,29,3,27,18,14,16,2,35,21,14,16,2,43,18,14,16,2,51,21,14,16,2,55,24,20,23,4,52,22,12,6,4,57,26,7,5,5,63,27,10,9,6,67,29,3,4,1,71,38,4,3,1,65,41,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8)
    )
    private fun sheepUfoPart7():Array<IntArray> = arrayOf(
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,43,6,10,1,41,43,6,10,1,49,43,6,10,1,57,43,6,10,1,23,30,13,12,2,27,20,37,29,3,27,17,14,16,2,35,20,14,16,2,43,17,14,16,2,51,20,14,16,2,55,23,20,23,4,52,21,12,6,4,57,25,7,5,5,63,26,10,9,6,67,28,3,4,1,71,37,4,3,1,65,40,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,44,6,10,1,41,40,6,10,1,49,44,6,10,1,57,40,6,10,1,23,29,13,12,2,27,19,37,29,3,27,16,14,16,2,35,19,14,16,2,43,16,14,16,2,51,19,14,16,2,55,22,20,23,4,52,20,12,6,4,57,24,7,5,5,63,25,10,9,6,67,27,3,4,1,71,36,4,3,1,65,39,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,44,6,10,1,41,38,6,10,1,49,44,6,10,1,57,38,6,10,1,23,28,13,12,2,27,18,37,29,3,27,15,14,16,2,35,18,14,16,2,43,15,14,16,2,51,18,14,16,2,55,21,20,23,4,52,19,12,6,4,57,23,7,5,5,63,24,10,9,6,67,26,3,4,1,71,35,4,3,1,65,38,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,42,6,10,1,41,38,6,10,1,49,42,6,10,1,57,38,6,10,1,23,27,13,12,2,27,17,37,29,3,27,14,14,16,2,35,17,14,16,2,43,14,14,16,2,51,17,14,16,2,55,20,20,23,4,52,18,12,6,4,57,22,7,5,5,63,23,10,9,6,67,25,3,4,1,71,34,4,3,1,65,37,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,35,6,10,1,41,41,6,10,1,49,35,6,10,1,57,41,6,10,1,23,25,13,12,2,27,15,37,29,3,27,12,14,16,2,35,15,14,16,2,43,12,14,16,2,51,15,14,16,2,55,18,20,23,4,52,16,12,6,4,57,20,7,5,5,63,21,10,9,6,67,23,3,4,1,71,32,4,3,1,65,35,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,35,6,10,1,41,39,6,10,1,49,35,6,10,1,57,39,6,10,1,23,24,13,12,2,27,14,37,29,3,27,11,14,16,2,35,14,14,16,2,43,11,14,16,2,51,14,14,16,2,55,17,20,23,4,52,15,12,6,4,57,19,7,5,5,63,20,10,9,6,67,22,3,4,1,71,31,4,3,1,65,34,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,36,6,10,1,41,36,6,10,1,49,36,6,10,1,57,36,6,10,1,23,23,13,12,2,27,13,37,29,3,27,10,14,16,2,35,13,14,16,2,43,10,14,16,2,51,13,14,16,2,55,16,20,23,4,52,14,12,6,4,57,18,7,5,5,63,19,10,9,6,67,21,3,4,1,71,30,4,3,1,65,33,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,37,6,10,1,41,33,6,10,1,49,37,6,10,1,57,33,6,10,1,23,22,13,12,2,27,12,37,29,3,27,9,14,16,2,35,12,14,16,2,43,9,14,16,2,51,12,14,16,2,55,15,20,23,4,52,13,12,6,4,57,17,7,5,5,63,18,10,9,6,67,20,3,4,1,71,29,4,3,1,65,32,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,37,6,10,1,41,31,6,10,1,49,37,6,10,1,57,31,6,10,1,23,21,13,12,2,27,11,37,29,3,27,8,14,16,2,35,11,14,16,2,43,8,14,16,2,51,11,14,16,2,55,14,20,23,4,52,12,12,6,4,57,16,7,5,5,63,17,10,9,6,67,19,3,4,1,71,28,4,3,1,65,31,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,34,6,10,1,41,32,6,10,1,49,34,6,10,1,57,32,6,10,1,23,20,13,12,2,27,10,37,29,3,27,7,14,16,2,35,10,14,16,2,43,7,14,16,2,51,10,14,16,2,55,13,20,23,4,52,11,12,6,4,57,15,7,5,5,63,16,10,9,6,67,18,3,4,1,71,27,4,3,1,65,30,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,28,6,10,1,41,34,6,10,1,49,28,6,10,1,57,34,6,10,1,23,18,13,12,2,27,8,37,29,3,27,5,14,16,2,35,8,14,16,2,43,5,14,16,2,51,8,14,16,2,55,11,20,23,4,52,9,12,6,4,57,13,7,5,5,63,14,10,9,6,67,16,3,4,1,71,25,4,3,1,65,28,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,28,6,10,1,41,32,6,10,1,49,28,6,10,1,57,32,6,10,1,23,17,13,12,2,27,7,37,29,3,27,4,14,16,2,35,7,14,16,2,43,4,14,16,2,51,7,14,16,2,55,10,20,23,4,52,8,12,6,4,57,12,7,5,5,63,13,10,9,6,67,15,3,4,1,71,24,4,3,1,65,27,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8)
    )
    private fun sheepUfoPart8():Array<IntArray> = arrayOf(
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,29,6,10,1,41,29,6,10,1,49,29,6,10,1,57,29,6,10,1,23,16,13,12,2,27,6,37,29,3,27,3,14,16,2,35,6,14,16,2,43,3,14,16,2,51,6,14,16,2,55,9,20,23,4,52,7,12,6,4,57,11,7,5,5,63,12,10,9,6,67,14,3,4,1,71,23,4,3,1,65,26,7,5,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(21,12,60,15,8,35,3,32,18,9,43,5,16,13,10,46,8,4,5,1,53,8,4,5,1,19,15,64,10,11,27,18,5,4,7,39,18,5,4,7,51,18,5,4,7,63,18,5,4,7,75,18,5,4,7,36,26,30,4,8),
        intArrayOf(24,12,60,15,8,38,3,32,18,9,46,5,16,13,10,49,8,4,5,1,56,8,4,5,1,22,15,64,10,11,30,18,5,4,7,42,18,5,4,7,54,18,5,4,7,66,18,5,4,7,78,18,5,4,7,39,26,30,4,8),
        intArrayOf(27,12,60,15,8,41,3,32,18,9,49,5,16,13,10,52,8,4,5,1,59,8,4,5,1,25,15,64,10,11,33,18,5,4,7,45,18,5,4,7,57,18,5,4,7,69,18,5,4,7,81,18,5,4,7,42,26,30,4,8),
        intArrayOf(30,12,60,15,8,44,3,32,18,9,52,5,16,13,10,55,8,4,5,1,62,8,4,5,1,28,15,64,10,11,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,84,18,5,4,7,45,26,30,4,8),
        intArrayOf(33,12,60,15,8,47,3,32,18,9,55,5,16,13,10,58,8,4,5,1,65,8,4,5,1,31,15,64,10,11,39,18,5,4,7,51,18,5,4,7,63,18,5,4,7,75,18,5,4,7,87,18,5,4,7,48,26,30,4,8),
        intArrayOf(35,12,60,15,8,49,3,32,18,9,57,5,16,13,10,60,8,4,5,1,67,8,4,5,1,33,15,64,10,11,41,18,5,4,7,53,18,5,4,7,65,18,5,4,7,77,18,5,4,7,89,18,5,4,7,50,26,30,4,8),
        intArrayOf(38,12,60,15,8,52,3,32,18,9,60,5,16,13,10,63,8,4,5,1,70,8,4,5,1,36,15,64,10,11,44,18,5,4,7,56,18,5,4,7,68,18,5,4,7,80,18,5,4,7,92,18,5,4,7,53,26,30,4,8),
        intArrayOf(41,12,60,15,8,55,3,32,18,9,63,5,16,13,10,66,8,4,5,1,73,8,4,5,1,39,15,64,10,11,47,18,5,4,7,59,18,5,4,7,71,18,5,4,7,83,18,5,4,7,95,18,5,4,7,56,26,30,4,8),
        intArrayOf(44,12,60,15,8,58,3,32,18,9,66,5,16,13,10,69,8,4,5,1,76,8,4,5,1,42,15,64,10,11,50,18,5,4,7,62,18,5,4,7,74,18,5,4,7,86,18,5,4,7,98,18,5,4,7,59,26,30,4,8)
    )
    private fun sheepUfoPart9():Array<IntArray> = arrayOf(
        intArrayOf(47,12,60,15,8,61,3,32,18,9,69,5,16,13,10,72,8,4,5,1,79,8,4,5,1,45,15,64,10,11,53,18,5,4,7,65,18,5,4,7,77,18,5,4,7,89,18,5,4,7,101,18,5,4,7,62,26,30,4,8),
        intArrayOf(50,12,60,15,8,64,3,32,18,9,72,5,16,13,10,75,8,4,5,1,82,8,4,5,1,48,15,64,10,11,56,18,5,4,7,68,18,5,4,7,80,18,5,4,7,92,18,5,4,7,104,18,5,4,7,65,26,30,4,8),
        intArrayOf(53,12,60,15,8,67,3,32,18,9,75,5,16,13,10,78,8,4,5,1,85,8,4,5,1,51,15,64,10,11,59,18,5,4,7,71,18,5,4,7,83,18,5,4,7,95,18,5,4,7,107,18,5,4,7,68,26,30,4,8),
        intArrayOf(56,12,60,15,8,70,3,32,18,9,78,5,16,13,10,81,8,4,5,1,88,8,4,5,1,54,15,64,10,11,62,18,5,4,7,74,18,5,4,7,86,18,5,4,7,98,18,5,4,7,110,18,5,4,7,71,26,30,4,8),
        intArrayOf(59,12,60,15,8,73,3,32,18,9,81,5,16,13,10,84,8,4,5,1,91,8,4,5,1,57,15,64,10,11,65,18,5,4,7,77,18,5,4,7,89,18,5,4,7,101,18,5,4,7,113,18,5,4,7,74,26,30,4,8),
        intArrayOf(62,12,60,15,8,76,3,32,18,9,84,5,16,13,10,87,8,4,5,1,94,8,4,5,1,60,15,64,10,11,68,18,5,4,7,80,18,5,4,7,92,18,5,4,7,104,18,5,4,7,116,18,5,4,7,77,26,30,4,8),
        intArrayOf(64,12,60,15,8,78,3,32,18,9,86,5,16,13,10,89,8,4,5,1,96,8,4,5,1,62,15,64,10,11,70,18,5,4,7,82,18,5,4,7,94,18,5,4,7,106,18,5,4,7,118,18,5,4,7,79,26,30,4,8),
        intArrayOf(67,12,60,15,8,81,3,32,18,9,89,5,16,13,10,92,8,4,5,1,99,8,4,5,1,65,15,64,10,11,73,18,5,4,7,85,18,5,4,7,97,18,5,4,7,109,18,5,4,7,121,18,5,4,7,82,26,30,4,8),
        intArrayOf(70,12,60,15,8,84,3,32,18,9,92,5,16,13,10,95,8,4,5,1,102,8,4,5,1,68,15,64,10,11,76,18,5,4,7,88,18,5,4,7,100,18,5,4,7,112,18,5,4,7,124,18,5,4,7,85,26,30,4,8),
        intArrayOf(73,12,60,15,8,87,3,32,18,9,95,5,16,13,10,98,8,4,5,1,105,8,4,5,1,71,15,64,10,11,79,18,5,4,7,91,18,5,4,7,103,18,5,4,7,115,18,5,4,7,127,18,5,4,7,88,26,30,4,8),
        intArrayOf(76,12,60,15,8,90,3,32,18,9,98,5,16,13,10,101,8,4,5,1,108,8,4,5,1,74,15,64,10,11,82,18,5,4,7,94,18,5,4,7,106,18,5,4,7,118,18,5,4,7,130,18,5,4,7,91,26,30,4,8),
        intArrayOf(79,12,60,15,8,93,3,32,18,9,101,5,16,13,10,104,8,4,5,1,111,8,4,5,1,77,15,64,10,11,85,18,5,4,7,97,18,5,4,7,109,18,5,4,7,121,18,5,4,7,133,18,5,4,7,94,26,30,4,8)
    )
    private fun sheepUfoPart10():Array<IntArray> = arrayOf(
        intArrayOf(82,12,60,15,8,96,3,32,18,9,104,5,16,13,10,107,8,4,5,1,114,8,4,5,1,80,15,64,10,11,88,18,5,4,7,100,18,5,4,7,112,18,5,4,7,124,18,5,4,7,136,18,5,4,7,97,26,30,4,8),
        intArrayOf(85,12,60,15,8,99,3,32,18,9,107,5,16,13,10,110,8,4,5,1,117,8,4,5,1,83,15,64,10,11,91,18,5,4,7,103,18,5,4,7,115,18,5,4,7,127,18,5,4,7,139,18,5,4,7,100,26,30,4,8),
        intArrayOf(88,12,60,15,8,102,3,32,18,9,110,5,16,13,10,113,8,4,5,1,120,8,4,5,1,86,15,64,10,11,94,18,5,4,7,106,18,5,4,7,118,18,5,4,7,130,18,5,4,7,142,18,5,4,7,103,26,30,4,8),
        intArrayOf(91,12,60,15,8,105,3,32,18,9,113,5,16,13,10,116,8,4,5,1,123,8,4,5,1,89,15,64,10,11,97,18,5,4,7,109,18,5,4,7,121,18,5,4,7,133,18,5,4,7,145,18,5,4,7,106,26,30,4,8),
        intArrayOf(93,12,60,15,8,107,3,32,18,9,115,5,16,13,10,118,8,4,5,1,125,8,4,5,1,91,15,64,10,11,99,18,5,4,7,111,18,5,4,7,123,18,5,4,7,135,18,5,4,7,147,18,5,4,7,108,26,30,4,8),
        intArrayOf(96,12,60,15,8,110,3,32,18,9,118,5,16,13,10,121,8,4,5,1,128,8,4,5,1,94,15,64,10,11,102,18,5,4,7,114,18,5,4,7,126,18,5,4,7,138,18,5,4,7,150,18,5,4,7,111,26,30,4,8),
        intArrayOf(99,12,60,15,8,113,3,32,18,9,121,5,16,13,10,124,8,4,5,1,131,8,4,5,1,97,15,64,10,11,105,18,5,4,7,117,18,5,4,7,129,18,5,4,7,141,18,5,4,7,153,18,5,4,7,114,26,30,4,8),
        intArrayOf(102,12,60,15,8,116,3,32,18,9,124,5,16,13,10,127,8,4,5,1,134,8,4,5,1,100,15,64,10,11,108,18,5,4,7,120,18,5,4,7,132,18,5,4,7,144,18,5,4,7,156,18,5,4,7,117,26,30,4,8),
        intArrayOf(),
        intArrayOf(101,12,60,15,8,115,3,32,18,9,123,5,16,13,10,126,8,4,5,1,133,8,4,5,1,99,15,64,10,11,107,18,5,4,7,119,18,5,4,7,131,18,5,4,7,143,18,5,4,7,155,18,5,4,7,116,26,30,4,8),
        intArrayOf(92,12,60,15,8,106,3,32,18,9,114,5,16,13,10,117,8,4,5,1,124,8,4,5,1,90,15,64,10,11,98,18,5,4,7,110,18,5,4,7,122,18,5,4,7,134,18,5,4,7,146,18,5,4,7,107,26,30,4,8),
        intArrayOf(83,12,60,15,8,97,3,32,18,9,105,5,16,13,10,108,8,4,5,1,115,8,4,5,1,81,15,64,10,11,89,18,5,4,7,101,18,5,4,7,113,18,5,4,7,125,18,5,4,7,137,18,5,4,7,98,26,30,4,8)
    )
    private fun sheepUfoPart11():Array<IntArray> = arrayOf(
        intArrayOf(75,12,60,15,8,89,3,32,18,9,97,5,16,13,10,100,8,4,5,1,107,8,4,5,1,73,15,64,10,11,81,18,5,4,7,93,18,5,4,7,105,18,5,4,7,117,18,5,4,7,129,18,5,4,7,90,26,30,4,8),
        intArrayOf(66,12,60,15,8,80,3,32,18,9,88,5,16,13,10,91,8,4,5,1,98,8,4,5,1,64,15,64,10,11,72,18,5,4,7,84,18,5,4,7,96,18,5,4,7,108,18,5,4,7,120,18,5,4,7,81,26,30,4,8),
        intArrayOf(57,12,60,15,8,71,3,32,18,9,79,5,16,13,10,82,8,4,5,1,89,8,4,5,1,55,15,64,10,11,63,18,5,4,7,75,18,5,4,7,87,18,5,4,7,99,18,5,4,7,111,18,5,4,7,72,26,30,4,8),
        intArrayOf(48,12,60,15,8,62,3,32,18,9,70,5,16,13,10,73,8,4,5,1,80,8,4,5,1,46,15,64,10,11,54,18,5,4,7,66,18,5,4,7,78,18,5,4,7,90,18,5,4,7,102,18,5,4,7,63,26,30,4,8),
        intArrayOf(40,12,60,15,8,54,3,32,18,9,62,5,16,13,10,65,8,4,5,1,72,8,4,5,1,38,15,64,10,11,46,18,5,4,7,58,18,5,4,7,70,18,5,4,7,82,18,5,4,7,94,18,5,4,7,55,26,30,4,8),
        intArrayOf(31,12,60,15,8,45,3,32,18,9,53,5,16,13,10,56,8,4,5,1,63,8,4,5,1,29,15,64,10,11,37,18,5,4,7,49,18,5,4,7,61,18,5,4,7,73,18,5,4,7,85,18,5,4,7,46,26,30,4,8),
        intArrayOf(22,12,60,15,8,36,3,32,18,9,44,5,16,13,10,47,8,4,5,1,54,8,4,5,1,20,15,64,10,11,28,18,5,4,7,40,18,5,4,7,52,18,5,4,7,64,18,5,4,7,76,18,5,4,7,37,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,32,6,10,1,41,32,6,10,1,49,32,6,10,1,57,32,6,10,1,23,19,13,12,2,27,9,37,29,3,27,6,14,16,2,35,9,14,16,2,43,6,14,16,2,51,9,14,16,2,55,12,20,23,4,52,10,12,6,4,57,14,7,5,5,63,15,7,9,6,67,17,3,4,1,71,26,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,33,6,10,1,41,33,6,10,1,49,33,6,10,1,57,33,6,10,1,23,20,13,12,2,27,10,37,29,3,27,7,14,16,2,35,10,14,16,2,43,7,14,16,2,51,10,14,16,2,55,13,20,23,4,52,11,12,6,4,57,15,7,5,5,63,16,7,9,6,67,18,3,4,1,71,27,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,34,6,10,1,41,34,6,10,1,49,34,6,10,1,57,34,6,10,1,23,21,13,12,2,27,11,37,29,3,27,8,14,16,2,35,11,14,16,2,43,8,14,16,2,51,11,14,16,2,55,14,20,23,4,52,12,12,6,4,57,16,7,5,5,63,17,7,9,6,67,19,3,4,1,71,28,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,35,6,10,1,41,35,6,10,1,49,35,6,10,1,57,35,6,10,1,23,22,13,12,2,27,12,37,29,3,27,9,14,16,2,35,12,14,16,2,43,9,14,16,2,51,12,14,16,2,55,15,20,23,4,52,13,12,6,4,57,17,7,5,5,63,18,7,9,6,67,20,3,4,1,71,29,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,37,6,10,1,41,37,6,10,1,49,37,6,10,1,57,37,6,10,1,23,24,13,12,2,27,14,37,29,3,27,11,14,16,2,35,14,14,16,2,43,11,14,16,2,51,14,14,16,2,55,17,20,23,4,52,15,12,6,4,57,19,7,5,5,63,20,7,9,6,67,22,3,4,1,71,31,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8)
    )
    private fun sheepUfoPart12():Array<IntArray> = arrayOf(
        intArrayOf(39,22,18,9,0,37,29,22,9,0,35,36,26,9,0,33,43,30,9,0,31,50,34,9,0,29,57,38,9,0,27,64,42,9,0,33,39,6,10,1,41,39,6,10,1,49,39,6,10,1,57,39,6,10,1,23,26,13,12,2,27,16,37,29,3,27,13,14,16,2,35,16,14,16,2,43,13,14,16,2,51,16,14,16,2,55,19,20,23,4,52,17,12,6,4,57,21,7,5,5,63,22,7,9,6,67,24,3,4,1,71,33,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(33,41,6,10,1,41,41,6,10,1,49,41,6,10,1,57,41,6,10,1,23,28,13,12,2,27,18,37,29,3,27,15,14,16,2,35,18,14,16,2,43,15,14,16,2,51,18,14,16,2,55,21,20,23,4,52,19,12,6,4,57,23,7,5,5,63,24,7,9,6,67,26,3,4,1,71,35,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(33,44,6,10,1,41,44,6,10,1,49,44,6,10,1,57,44,6,10,1,23,31,13,12,2,27,21,37,29,3,27,18,14,16,2,35,21,14,16,2,43,18,14,16,2,51,21,14,16,2,55,24,20,23,4,52,22,12,6,4,57,26,7,5,5,63,27,7,9,6,67,29,3,4,1,71,38,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(33,47,6,10,1,41,47,6,10,1,49,47,6,10,1,57,47,6,10,1,23,34,13,12,2,27,24,37,29,3,27,21,14,16,2,35,24,14,16,2,43,21,14,16,2,51,24,14,16,2,55,27,20,23,4,52,25,12,6,4,57,29,7,5,5,63,30,7,9,6,67,32,3,4,1,71,41,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(33,51,6,10,1,41,51,6,10,1,49,51,6,10,1,57,51,6,10,1,23,38,13,12,2,27,28,37,29,3,27,25,14,16,2,35,28,14,16,2,43,25,14,16,2,51,28,14,16,2,55,31,20,23,4,52,29,12,6,4,57,33,7,5,5,63,34,7,9,6,67,36,3,4,1,71,45,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(33,55,6,10,1,41,55,6,10,1,49,55,6,10,1,57,55,6,10,1,23,42,13,12,2,27,32,37,29,3,27,29,14,16,2,35,32,14,16,2,43,29,14,16,2,51,32,14,16,2,55,35,20,23,4,52,33,12,6,4,57,37,7,5,5,63,38,7,9,6,67,40,3,4,1,71,49,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(33,59,6,10,1,41,59,6,10,1,49,59,6,10,1,57,59,6,10,1,23,46,13,12,2,27,36,37,29,3,27,33,14,16,2,35,36,14,16,2,43,33,14,16,2,51,36,14,16,2,55,39,20,23,4,52,37,12,6,4,57,41,7,5,5,63,42,7,9,6,67,44,3,4,1,71,53,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(33,64,6,10,1,41,64,6,10,1,49,64,6,10,1,57,64,6,10,1,23,51,13,12,2,27,41,37,29,3,27,38,14,16,2,35,41,14,16,2,43,38,14,16,2,51,41,14,16,2,55,44,20,23,4,52,42,12,6,4,57,46,7,5,5,63,47,7,9,6,67,49,3,4,1,71,58,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(33,69,6,10,1,41,69,6,10,1,49,69,6,10,1,57,69,6,10,1,23,56,13,12,2,27,46,37,29,3,27,43,14,16,2,35,46,14,16,2,43,43,14,16,2,51,46,14,16,2,55,49,20,23,4,52,47,12,6,4,57,51,7,5,5,63,52,7,9,6,67,54,3,4,1,71,63,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(33,74,6,10,1,41,74,6,10,1,49,74,6,10,1,57,74,6,10,1,23,61,13,12,2,27,51,37,29,3,27,48,14,16,2,35,51,14,16,2,43,48,14,16,2,51,51,14,16,2,55,54,20,23,4,52,52,12,6,4,57,56,7,5,5,63,57,7,9,6,67,59,3,4,1,71,68,4,3,1,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,40,45,4,4,7,48,49,4,4,7,56,45,4,4,7,18,12,60,15,8,32,3,32,18,9,40,5,16,13,10,43,8,4,5,1,50,8,4,5,1,16,15,64,10,11,24,18,5,4,7,36,18,5,4,7,48,18,5,4,7,60,18,5,4,7,72,18,5,4,7,33,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,40,45,4,4,7,48,49,4,4,7,56,45,4,4,7,13,12,60,15,8,27,3,32,18,9,35,5,16,13,10,38,8,4,5,1,45,8,4,5,1,11,15,64,10,11,19,18,5,4,7,31,18,5,4,7,43,18,5,4,7,55,18,5,4,7,67,18,5,4,7,28,26,30,4,8)
    )
    private fun sheepUfoPart13():Array<IntArray> = arrayOf(
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,40,45,4,4,7,48,49,4,4,7,56,45,4,4,7,9,12,60,15,8,23,3,32,18,9,31,5,16,13,10,34,8,4,5,1,41,8,4,5,1,7,15,64,10,11,15,18,5,4,7,27,18,5,4,7,39,18,5,4,7,51,18,5,4,7,63,18,5,4,7,24,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,40,45,4,4,7,48,49,4,4,7,56,45,4,4,7,4,12,60,15,8,18,3,32,18,9,26,5,16,13,10,29,8,4,5,1,36,8,4,5,1,2,15,64,10,11,10,18,5,4,7,22,18,5,4,7,34,18,5,4,7,46,18,5,4,7,58,18,5,4,7,19,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,40,45,4,4,7,48,49,4,4,7,56,45,4,4,7,-1,12,60,15,8,13,3,32,18,9,21,5,16,13,10,24,8,4,5,1,31,8,4,5,1,-3,15,64,10,11,5,18,5,4,7,17,18,5,4,7,29,18,5,4,7,41,18,5,4,7,53,18,5,4,7,14,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,40,45,4,4,7,48,49,4,4,7,56,45,4,4,7,-5,12,60,15,8,9,3,32,18,9,17,5,16,13,10,20,8,4,5,1,27,8,4,5,1,-7,15,64,10,11,1,18,5,4,7,13,18,5,4,7,25,18,5,4,7,37,18,5,4,7,49,18,5,4,7,10,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,40,45,4,4,7,48,49,4,4,7,56,45,4,4,7,-10,12,60,15,8,4,3,32,18,9,12,5,16,13,10,15,8,4,5,1,22,8,4,5,1,-12,15,64,10,11,-4,18,5,4,7,8,18,5,4,7,20,18,5,4,7,32,18,5,4,7,44,18,5,4,7,5,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,40,45,4,4,7,48,49,4,4,7,56,45,4,4,7,-15,12,60,15,8,-1,3,32,18,9,7,5,16,13,10,10,8,4,5,1,17,8,4,5,1,-17,15,64,10,11,-9,18,5,4,7,3,18,5,4,7,15,18,5,4,7,27,18,5,4,7,39,18,5,4,7,0,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,40,45,4,4,7,48,49,4,4,7,56,45,4,4,7,-19,12,60,15,8,-5,3,32,18,9,3,5,16,13,10,6,8,4,5,1,13,8,4,5,1,-21,15,64,10,11,-13,18,5,4,7,-1,18,5,4,7,11,18,5,4,7,23,18,5,4,7,35,18,5,4,7,-4,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,40,45,4,4,7,48,49,4,4,7,56,45,4,4,7,-24,12,60,15,8,-10,3,32,18,9,-2,5,16,13,10,1,8,4,5,1,8,8,4,5,1,-26,15,64,10,11,-18,18,5,4,7,-6,18,5,4,7,6,18,5,4,7,18,18,5,4,7,30,18,5,4,7,-9,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,40,45,4,4,7,48,49,4,4,7,56,45,4,4,7,-28,12,60,15,8,-14,3,32,18,9,-6,5,16,13,10,-3,8,4,5,1,4,8,4,5,1,-30,15,64,10,11,-22,18,5,4,7,-10,18,5,4,7,2,18,5,4,7,14,18,5,4,7,26,18,5,4,7,-13,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,-33,12,60,15,8,-19,3,32,18,9,-11,5,16,13,10,-8,8,4,5,1,-1,8,4,5,1,-35,15,64,10,11,-27,18,5,4,7,-15,18,5,4,7,-3,18,5,4,7,9,18,5,4,7,21,18,5,4,7,-18,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,-38,12,60,15,8,-24,3,32,18,9,-16,5,16,13,10,-13,8,4,5,1,-6,8,4,5,1,-40,15,64,10,11,-32,18,5,4,7,-20,18,5,4,7,-8,18,5,4,7,4,18,5,4,7,16,18,5,4,7,-23,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,-42,12,60,15,8,-28,3,32,18,9,-20,5,16,13,10,-17,8,4,5,1,-10,8,4,5,1,-44,15,64,10,11,-36,18,5,4,7,-24,18,5,4,7,-12,18,5,4,7,0,18,5,4,7,12,18,5,4,7,-27,26,30,4,8)
    )
    private fun sheepUfoPart14():Array<IntArray> = arrayOf(
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,-47,12,60,15,8,-33,3,32,18,9,-25,5,16,13,10,-22,8,4,5,1,-15,8,4,5,1,-49,15,64,10,11,-41,18,5,4,7,-29,18,5,4,7,-17,18,5,4,7,-5,18,5,4,7,7,18,5,4,7,-32,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,-52,12,60,15,8,-38,3,32,18,9,-30,5,16,13,10,-27,8,4,5,1,-20,8,4,5,1,-54,15,64,10,11,-46,18,5,4,7,-34,18,5,4,7,-22,18,5,4,7,-10,18,5,4,7,2,18,5,4,7,-37,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,-56,12,60,15,8,-42,3,32,18,9,-34,5,16,13,10,-31,8,4,5,1,-24,8,4,5,1,-58,15,64,10,11,-50,18,5,4,7,-38,18,5,4,7,-26,18,5,4,7,-14,18,5,4,7,-2,18,5,4,7,-41,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,-61,12,60,15,8,-47,3,32,18,9,-39,5,16,13,10,-36,8,4,5,1,-29,8,4,5,1,-63,15,64,10,11,-55,18,5,4,7,-43,18,5,4,7,-31,18,5,4,7,-19,18,5,4,7,-7,18,5,4,7,-46,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1,-66,12,60,15,8,-52,3,32,18,9,-44,5,16,13,10,-41,8,4,5,1,-34,8,4,5,1,-68,15,64,10,11,-60,18,5,4,7,-48,18,5,4,7,-36,18,5,4,7,-24,18,5,4,7,-12,18,5,4,7,-51,26,30,4,8),
        intArrayOf(33,80,6,10,1,41,80,6,10,1,49,80,6,10,1,57,80,6,10,1,23,67,13,12,2,27,57,37,29,3,27,54,14,16,2,35,57,14,16,2,43,54,14,16,2,51,57,14,16,2,55,60,20,23,4,52,58,12,6,4,57,62,7,5,5,63,63,7,9,6,67,65,3,4,1,71,74,4,3,1)
    )
    private var sheepFrame=0
    private var sheepFacing=1f
    private var sheepGait=0f
    private var sheepHeadDip=0f
    private var sheepLastRoutine=-1
    private var sheepDragTime=0L
    private var sheepDragX=0f
    private var sheepDragY=0f
    private fun clearObstacle(){
        obstacle?.let{try{window?.removeView(it)}catch(_:Exception){}}
        obstacle=null;obstacleTicks=0
    }
    private fun createObstacle(){
        val wm=window?:return
        val anchor=params?:return
        clearObstacle()
        val area=screenArea()
        val width=size/2
        val ahead=anchor.x+if(direction>0)size*75/96 else -size*27/96
        if(ahead<0||ahead+width>area.width())return
        puddle=routine==4
        obstacleX=ahead;obstacleWidth=width
        val view=object:View(this){
            private val brush=Paint(Paint.ANTI_ALIAS_FLAG)
            override fun onDraw(canvas:Canvas){
                val w=width.toFloat();val h=height.toFloat()
                if(puddle){
                    brush.color=Color.rgb(70,157,205);canvas.drawOval(0f,h*.8f,w,h*.98f,brush)
                    brush.color=Color.rgb(164,224,246);canvas.drawOval(w*.12f,h*.83f,w*.7f,h*.89f,brush)
                }else{
                    brush.color=Color.rgb(152,102,57)
                    for(x in floatArrayOf(w*.1f,w*.75f))canvas.drawRoundRect(x,h*.12f,x+w*.14f,h*.97f,3f,3f,brush)
                    for(y in floatArrayOf(h*.34f,h*.65f))canvas.drawRect(0f,y,w,y+h*.12f,brush)
                }
            }
        }
        val layout=WindowManager.LayoutParams(width,size/3,WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,PixelFormat.TRANSLUCENT)
        layout.gravity=Gravity.TOP or Gravity.LEFT
        layout.alpha=.75f
        layout.x=ahead;layout.y=(floorY+size*87/96-size/3).coerceAtLeast(0)
        try{wm.addView(view,layout);obstacle=view;obstacleTicks=65}catch(_:Exception){}
    }
    private var walkTicks=0
    private var restTicks=0
    private var routine=0
    private fun vocalAnimal()=kind in intArrayOf(1,3,4,5,10,12,14,15,16,21,22)
    private fun silentAnimal()=kind in intArrayOf(6,7,8,9,11,13)
    private fun chooseRoutine():Int=if(!custom){var n=kotlin.random.Random.nextInt(33);var candidate=if(n>=20)n+3 else n;if(candidate==sheepLastRoutine){n=(n+1)%33;candidate=if(n>=20)n+3 else n};sheepLastRoutine=candidate;candidate} else if(vocalAnimal()) 20+kotlin.random.Random.nextInt(3) else 0
    private var nextWalk=150
    private var wet=false
    private var splash=0
    private var bubble: TextView?=null
    private var speech: TextToSpeech?=null
    private var speechReady=false
    private var dialogueGeneration=0
    private var wasAwake=true
    private val dismissBubble=Runnable { hideBubble() }
    private fun hideBubble(){
        handler.removeCallbacks(dismissBubble)
        bubble?.let { try { window?.removeView(it) } catch (_: IllegalArgumentException) {} }
        bubble=null
    }
    private fun silence(){
        stopBleat()
        dialogueGeneration++
        hideBubble()
        speech?.stop()
    }
    private fun greeting():String=when(Locale.getDefault().language){
        "it" -> "Ciao! Sono qui con te."
        "fr" -> "Salut ! Je suis là avec toi."
        "es" -> "¡Hola! Estoy aquí contigo."
        else -> "Hi! I am here with you."
    }
    private fun showBubble(message:String){
        val wm=window?:return
        val anchor=params?:return
        hideBubble()
        val density=resources.displayMetrics.density
        val width=(200*density).toInt().coerceAtMost(resources.displayMetrics.widthPixels)
        val view=TextView(this).apply{
            text=message;textSize=14f;setTextColor(Color.rgb(38,35,43))
            val pad=(12*density).toInt();setPadding(pad,pad,pad,pad)
            background=GradientDrawable().apply{setColor(Color.rgb(255,249,235));cornerRadius=16*density}
        }
        val layout=WindowManager.LayoutParams(width,WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,
            PixelFormat.TRANSLUCENT)
        layout.gravity=Gravity.TOP or Gravity.LEFT
        layout.alpha=.75f
        layout.x=anchor.x.coerceIn(0,(resources.displayMetrics.widthPixels-width).coerceAtLeast(0))
        layout.y=(anchor.y-(90*density).toInt()).coerceAtLeast(0)
        try{wm.addView(view,layout);bubble=view;handler.postDelayed(dismissBubble,4500)}catch(_:Exception){bubble=null}
    }
    private fun talk(){
        if(pet==null||paused||!(getSystemService(POWER_SERVICE) as PowerManager).isInteractive)return
        silence()
        val generation=dialogueGeneration
        val message=greeting()
        val mode=getSharedPreferences("pet_native_settings",MODE_PRIVATE).getString("dialogue","bubble")
        if(mode!="voice")showBubble(message)
        if(mode=="bubble")return
        fun speakNow(){
            if(generation!=dialogueGeneration||pet==null||paused||!(getSystemService(POWER_SERVICE) as PowerManager).isInteractive)return
            val engine=speech
            if(engine==null||!speechReady||engine.setLanguage(Locale.getDefault())<0||
                engine.speak(message,TextToSpeech.QUEUE_FLUSH,null,"pet-greeting")==TextToSpeech.ERROR){
                if(mode=="voice")showBubble(message)
            }
        }
        if(speechReady){speakNow();return}
        speech?.shutdown()
        speech=TextToSpeech(applicationContext){status->
            handler.post {
                if(generation==dialogueGeneration&&pet!=null){
                    speechReady=status==TextToSpeech.SUCCESS
                    speakNow()
                }
            }
        }
    }
    private var bleatPlayer: MediaPlayer?=null
    private fun stopBleat(){bleatPlayer?.release();bleatPlayer=null}
    private fun playJumpEffect(ambient:Boolean=false){
        if(getSharedPreferences("pet_native_settings",MODE_PRIVATE).getBoolean("effects",false)){
            if(custom){(getSystemService(AUDIO_SERVICE) as AudioManager).playSoundEffect(AudioManager.FX_KEY_CLICK);return}
            stopBleat()
            try {
                val player=MediaPlayer.create(this,if(ambient)R.raw.pet_bleat_long else R.raw.pet_bleat) ?: return
                bleatPlayer=player
                player.setOnCompletionListener { if(bleatPlayer===it)stopBleat() }
                player.start()
            } catch(_:Exception){stopBleat()}
        }
    }
    private var custom = false
    private var skin = 0
    private var hair = 0
    private var outfit = 0
    private var style = "chibi"
    private var faceWidth=16
    private var eyeSpacing=9
    private var hairLength=0
    private var kind=0
    private var portrait: Bitmap?=null
    private val size by lazy { (96 * resources.displayMetrics.density).toInt() }
    private val frame = object : Runnable {
        override fun run() {
            val p = params ?: return
            val v = pet ?: return
            val w = window ?: return
            if (!Settings.canDrawOverlays(this@PetOverlayService)) { stopSelf(); return }
            val awake = (getSystemService(POWER_SERVICE) as PowerManager).isInteractive
            v.visibility = if (awake) View.VISIBLE else View.INVISIBLE
            if(!awake&&wasAwake){clearSky();if(!custom&&routine in 34..35){restTicks=0;skyOriginY=-1};silence();clearObstacle();sheepThrowX=0f}
            wasAwake=awake
            if (awake && !paused && !dragging) {
                if(!custom)sheepFrame=(sheepFrame+1)%10000
                val area=screenArea()
                val oldX=p.x;val oldY=p.y
                val limit = (area.width() - size).coerceAtLeast(0)
                floorY=(area.height()-size).coerceAtLeast(0)
                if(!jumping)p.y=floorY
                p.x=p.x.coerceIn(0,limit)
                if(obstacleTicks>0&&--obstacleTicks==0)clearObstacle()
                if(splash>0)splash--
                if(landingTicks>0)landingTicks--
                if(!jumping && restTicks==0 && ++walkTicks>=nextWalk){walkTicks=0;nextWalk=kotlin.random.Random.nextInt(100,300);routine=chooseRoutine();restTicks=if(custom&&kind==3&&routine>=20)150 else if(routine==0)100 else if(routine==3)90 else if(routine==8)90 else if(!custom&&routine==35)200 else if(!custom&&routine==34)240 else if(!custom&&routine>=13)150 else if(routine>=5)65 else 45;wet=false;if(!custom&&routine==3)playJumpEffect(true)}
                if(restTicks>0){
                    restTicks--
                    if(!custom&&routine==34&&restTicks==165)playJumpEffect()
                    if(!custom&&routine==11){val ramp=minOf(1f,(65-restTicks)/12f,restTicks/12f).coerceAtLeast(0f);p.x=(p.x+direction*max(1,(size*(.025f+.045f*ramp)).toInt())).coerceIn(0,limit)}
                    if(routine==1&&restTicks%9==0)direction=-direction
                    if(!custom&&restTicks==0&&(routine==1||routine==2||routine==4)){createObstacle();if(obstacle!=null){jumping=true;verticalSpeed=if(routine==4)-size*.08f else -size*.21f}else routine=0}
                }else if(!custom&&jumping&&dropped){p.x=(p.x+sheepThrowX.toInt()).coerceIn(0,limit);sheepThrowX*=.94f}else p.x = (p.x + direction * max(1, size / (if(jumping&&obstacle!=null)12 else if(routine%3==2)20 else 40))).coerceIn(0, limit)
                if (p.x == limit) direction = -1
                if (p.x == 0) direction = 1
                if (jumping) {
                    verticalSpeed += size * .018f
                    p.y = (p.y + verticalSpeed.toInt()).coerceAtLeast(0)
                    if(!custom&&p.y==0&&verticalSpeed<0f)verticalSpeed=0f
                    // Intersect the actual foot span with the fence while descending, rather than only testing the floor.
                    if(!custom&&obstacle!=null&&!puddle&&verticalSpeed>=0f){val feet=p.y+size*87/96;val fenceTop=floorY+size*87/96-size/3
                        if(oldY+size*87/96<=fenceTop&&feet>=fenceTop&&p.x+size*70/96>obstacleX&&p.x+size*28/96<obstacleX+obstacleWidth){verticalSpeed=-size*.10f;landingTicks=18;clearObstacle()}}

                    if (p.y >= floorY && verticalSpeed >= 0) { p.y = floorY; jumping = false; sheepHardLanding=!custom&&verticalSpeed>size*.22f;verticalSpeed = 0f;if(dropped){dropped=false;sheepThrowX=0f;if(!custom){landingTicks=if(sheepHardLanding)40 else 16;restTicks=landingTicks;routine=7}};if(!custom&&obstacle!=null&&p.x+size*75/96>=obstacleX&&p.x+size*20/96<=obstacleX+obstacleWidth){if(puddle){wet=true;splash=32;restTicks=55;routine=3}else{landingTicks=25;restTicks=25;routine=7};clearObstacle()} }
                }
                updateSky(area,p)
                if(!custom){sheepFacing+=(direction-sheepFacing)*.34f;val moving=!jumping&&(restTicks==0||routine==11||routine==12||routine==15);sheepGait+=((if(moving)1f else 0f)-sheepGait)*.22f;val target=if(restTicks>0&&routine==10)9f else if(restTicks>0&&(routine==3||routine in 5..6))abs(sin(restTicks*.22f))*12f else 0f;sheepHeadDip+=(target-sheepHeadDip)*.28f}
                if(!custom){phase=(phase+if(jumping).12f else if(routine==11&&restTicks>0).48f else .3f*sheepGait)%6283.185f}else if(restTicks==0||routine%3==1||splash>0||routine>=11)phase += .3f
                try { if(oldX!=p.x||oldY!=p.y)w.updateViewLayout(v,p); v.invalidate() } catch (_: IllegalArgumentException) { stopSelf(); return }
            }
            handler.postDelayed(this, if (awake && !paused && !dragging) 40 else 250)
        }
    }
    override fun onBind(intent: Intent?): IBinder? = null
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == "STOP") { stopSelf(); return START_NOT_STICKY }
        if (intent?.action == "PAUSE") { paused = !paused; if(paused){clearSky();if(!custom&&routine in 34..35){restTicks=0;skyOriginY=-1;params?.let{it.y=floorY;pet?.let{v->try{window?.updateViewLayout(v,it)}catch(_:Exception){}}};pet?.visibility=View.VISIBLE};silence();clearObstacle()}; return START_NOT_STICKY }
        if (intent?.action == "SHEEP_SCENE") {
            val id=intent.getIntExtra("scene",-1)
            if(pet!=null&&!custom&&(id in 0..19||id in 23..35)){
                clearObstacle();dragging=false;jumping=false;dropped=false;verticalSpeed=0f;sheepThrowX=0f;wet=false;splash=0;landingTicks=0
                routine=id;restTicks=when(id){0->100;3,8->90;34->240;35->200;in 13..33->150;in 5..12->65;else->45};walkTicks=0;paused=false
                if(id==3)playJumpEffect(true)
                pet?.invalidate()
            }
            return START_NOT_STICKY
        }
        if (intent?.action == "TALK") { talk(); return START_NOT_STICKY }
        if (!Settings.canDrawOverlays(this)) { stopSelf(); return START_NOT_STICKY }
        val channel = "pet_overlay"
        val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        nm.createNotificationChannel(NotificationChannel(channel,"AIVEXUS Pet",NotificationManager.IMPORTANCE_LOW))
        fun action(name: String, code: Int) = PendingIntent.getService(this,code,Intent(this,PetOverlayService::class.java).setAction(name),PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        startForeground(17,Notification.Builder(this,channel).setSmallIcon(android.R.drawable.ic_menu_myplaces)
            .setContentTitle("AIVEXUS Pet").setContentText("Pet overlay active")
            .addAction(Notification.Action.Builder(android.R.drawable.ic_menu_info_details,"Talk",action("TALK",3)).build())
            .addAction(Notification.Action.Builder(android.R.drawable.ic_media_pause,"Pause / Resume",action("PAUSE",1)).build())
            .addAction(Notification.Action.Builder(android.R.drawable.ic_menu_close_clear_cancel,"Stop",action("STOP",2)).build()).setOngoing(true).build())
        custom = intent?.hasExtra("skin") == true
        skin = intent?.getIntExtra("skin",0) ?: 0
        hair = intent?.getIntExtra("hair",0) ?: 0
        outfit = intent?.getIntExtra("outfit",0) ?: 0
        style = intent?.getStringExtra("style") ?: "chibi"
        faceWidth=(intent?.getIntExtra("faceWidth",16) ?: 16).coerceIn(13,20)
        eyeSpacing=(intent?.getIntExtra("eyeSpacing",9) ?: 9).coerceIn(7,12)
        hairLength=(intent?.getIntExtra("hairLength",0) ?: 0).coerceIn(0,2)
        kind=(intent?.getIntExtra("kind",0) ?: 0).coerceIn(0,29)
        portrait?.recycle();portrait=null
        val pixels=intent?.getIntArrayExtra("portrait")
        if(pixels!=null && pixels.size==144 && pixels.all{it in 0..0xffffff}){
            fun blend(c:Int):Int {
                fun channel(shift:Int)=(((c shr shift and 255)*4+(skin shr shift and 255))/5)
                return Color.rgb(channel(16),channel(8),channel(0))
            }
            portrait=Bitmap.createBitmap(IntArray(144){blend(pixels[it])},12,12,Bitmap.Config.ARGB_8888)
        }
        val initialScene=intent?.getIntExtra("initialSheepScene",-1) ?: -1
        if(!custom&&(initialScene in 0..19||initialScene in 23..35)){
            clearObstacle();jumping=false;dropped=false;verticalSpeed=0f;sheepThrowX=0f;wet=false;splash=0;landingTicks=0;routine=initialScene
            restTicks=when(initialScene){0->100;3,8->90;34->240;35->200;in 13..33->150;in 5..12->65;else->45};walkTicks=0;paused=false
            if(initialScene==3)playJumpEffect(true)
        }
        if (pet != null) { paused=false;dragging=false;handler.removeCallbacks(frame);handler.post(frame);pet?.invalidate(); return START_NOT_STICKY }
        window = getSystemService(WINDOW_SERVICE) as WindowManager
        val p = WindowManager.LayoutParams(size,size,WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,PixelFormat.TRANSLUCENT)
        p.gravity = Gravity.TOP or Gravity.LEFT
        p.x = 0; p.y = (screenArea().height()-size).coerceAtLeast(0)
        if(!custom&&initialScene !in 0..19&&initialScene !in 23..35){p.y=0;jumping=true;dropped=true;verticalSpeed=0f}
        floorY = p.y
        params = p
        val v = object : View(this) {
            private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
            override fun onDraw(canvas: Canvas) {
                super.onDraw(canvas)
                canvas.save()
                canvas.scale(width/96f,height/96f)
                if(!custom){canvas.translate(48f,0f);canvas.scale(if(abs(sheepFacing)<.15f)if(sheepFacing<0)-.15f else .15f else sheepFacing,1f);canvas.translate(-48f,0f)}else if(direction<0){canvas.translate(96f,0f);canvas.scale(-1f,1f)}
                if(custom) {
                    val swing=sin(phase)*27f
                    fun limb(x:Float,y:Float,angle:Float,length:Float,color:Int) {
                        canvas.save();canvas.translate(x,y);canvas.rotate(angle)
                        paint.color=color;canvas.drawRoundRect(-4f,0f,4f,length,4f,4f,paint);canvas.restore()
                    }
                    if(kind==3&&restTicks>0&&routine in 20..22){
                        fun oval(x:Float,y:Float,ww:Float,hh:Float,c:Int){paint.color=c;canvas.drawOval(x,y,x+ww,y+hh,paint)}
                        val moon=Color.rgb(190,224,255);val cloud=Color.rgb(83,111,155);val dark=Color.rgb(48,49,61)
                        val elapsed=150-restTicks
                        if(routine!=22&&skyKind!=1){
                            oval(7f,3f,29f,29f,moon);oval(13f,10f,6f,7f,Color.rgb(148,185,221));oval(23f,19f,7f,5f,Color.rgb(158,194,228))
                            oval(1f,25f,22f,8f,cloud);oval(15f,23f,27f,9f,cloud)
                        }
                        if(routine==21&&elapsed in 35..115){
                            oval(27f,39f,43f,36f,hair);oval(29f,69f,13f,21f,dark);oval(55f,69f,13f,21f,dark)
                            val lift=sin(elapsed*.18f)*5f
                            oval(13f,40f+lift,18f,28f,hair);oval(66f,40f-lift,18f,28f,hair)
                            oval(28f,19f,40f,32f,hair);oval(29f,8f,12f,22f,hair);oval(56f,8f,12f,22f,hair)
                            oval(41f,34f,23f,15f,Color.rgb(220,221,225));oval(51f,33f,8f,6f,dark);oval(36f,27f,6f,5f,Color.rgb(255,199,76));oval(57f,27f,6f,5f,Color.rgb(255,199,76))
                            if(elapsed<48||elapsed>103)for(i in 0..5)oval(8f+i*14,40f+sin(elapsed*.3f+i)*18f,5f,5f,moon)
                        }else if(routine==22){
                            // Temporary scene partner; no second service or overlay.
                            val sx=if(elapsed<85) 55f+sin(elapsed*.18f)*9f else 55f
                            val wx=if(elapsed<85) 4f+sin(elapsed*.18f-1f)*8f else 14f
                            canvas.save();canvas.translate(wx,43f);canvas.scale(.53f,.53f)
                            for(part in animalShapes[0])oval(part[0].toFloat(),part[1].toFloat(),part[2].toFloat(),part[3].toFloat(),when(part[4]){0->hair;1->Color.rgb(255,236,213);else->dark})
                            canvas.restore()
                            oval(sx,70f,27f,15f,Color.rgb(245,234,213));oval(sx+18f,73f,13f,12f,dark);oval(sx-4f,72f,8f,7f,Color.rgb(245,234,213));for(i in 0..2)oval(sx+4+i*8,82f,4f,8f,dark)
                            if(elapsed>=85){oval(43f,54f,8f,8f,Color.rgb(235,130,155));oval(50f,54f,8f,8f,Color.rgb(235,130,155));oval(47f,59f,7f,7f,Color.rgb(235,130,155))}
                        }else{
                            oval(28f,51f,39f,34f,hair);oval(14f,70f,29f,12f,hair);oval(46f,72f,11f,17f,dark);oval(62f,72f,11f,17f,dark)
                            canvas.save();canvas.rotate(-35f,65f,48f);oval(48f,32f,26f,32f,hair);oval(47f,22f,10f,19f,hair);oval(61f,22f,10f,19f,hair);oval(65f,42f,26f,13f,Color.rgb(220,221,225));oval(85f,41f,7f,8f,dark);oval(67f,39f,4f,5f,dark);canvas.restore()
                            for(i in 0..2){val yy=28f-((elapsed+i*11)%25);oval(80f+i*4,yy,3f,3f,moon)}
                        }
                        canvas.restore();return
                    }
                    if(kind>=3){
                        val acting=restTicks>0&&routine>=20
                        if(acting&&routine==21)canvas.rotate(sin(restTicks*.15f)*7f,48f,78f)
                        if(acting&&routine==22)canvas.translate(0f,abs(sin(restTicks*.18f))*5f)
                        if(acting){paint.color=Color.rgb(240,189,72);when(kind){3->canvas.drawCircle(23f,19f,9f,paint);4,22->canvas.drawCircle(83f,80f,7f,paint);5,21->canvas.drawCircle(82f,78f,9f,paint);10-> {paint.color=Color.rgb(82,170,215);canvas.drawOval(5f,77f,94f,90f,paint)};12->canvas.drawCircle(88f,35f,5f,paint);14-> {paint.color=Color.rgb(160,218,240);canvas.drawOval(9f,80f,90f,89f,paint)};15,16->canvas.drawOval(79f,65f,91f,74f,paint)}}
                        val colors=intArrayOf(hair,Color.rgb(255,236,213),Color.rgb(53,43,53),outfit)
                        for(part in animalShapes[kind-3]){
                            val dy=if(restTicks>0&&routine==0)0f else sin(phase)*part[5]*2f
                            paint.color=colors[part[4]]
                            canvas.drawOval(part[0].toFloat(),part[1]+dy,(part[0]+part[2]).toFloat(),part[1]+part[3]+dy,paint)
                        }
                        canvas.restore();return
                    }
                    if(kind==1){
                        val cream=Color.rgb(255,236,213);val dark=Color.rgb(86,51,34)
                        fun poly(color:Int,vararg xy:Float){val path=Path();path.moveTo(xy[0],xy[1]);for(i in 2 until xy.size step 2)path.lineTo(xy[i],xy[i+1]);path.close();paint.color=color;canvas.drawPath(path,paint)}
                        canvas.save();canvas.rotate(swing*.4f,35f,72f);paint.color=hair
                        val tail=Path();tail.moveTo(38f,80f);tail.cubicTo(3f,87f,-7f,59f,12f,37f);tail.cubicTo(10f,61f,30f,55f,44f,70f);tail.close();canvas.drawPath(tail,paint)
                        paint.color=cream;val tip=Path();tip.moveTo(12f,37f);tip.cubicTo(-4f,55f,3f,67f,10f,70f);tip.lineTo(17f,56f);tip.close();canvas.drawPath(tip,paint);canvas.restore()
                        paint.color=hair;canvas.drawOval(30f,49f,69f,84f,paint)
                        limb(43f,71f,swing,18f,dark);limb(64f,71f,-swing,18f,dark)
                        paint.color=cream;canvas.drawOval(51f,37f,69f,77f,paint)
                        for(x in floatArrayOf(46f,66f)){poly(hair,x-12,32f,x-5,3f,x+10,29f);poly(cream,x-7,27f,x-4,9f,x+5,27f)}
                        paint.color=hair;canvas.drawOval(36f,23f,73f,57f,paint);poly(hair,55f,29f,92f,43f,52f,56f);poly(cream,43f,44f,91f,43f,52f,57f)
                        paint.color=dark;canvas.drawOval(87f,39f,95f,46f,paint);canvas.drawOval(59f,33f,65f,42f,paint);paint.color=Color.WHITE;canvas.drawCircle(61f,35f,1f,paint)
                        canvas.restore();return
                    }
                    limb(40f,71f,swing,19f,hair);limb(56f,71f,-swing,19f,hair)
                    limb(34f,53f,-swing,21f,skin);limb(62f,53f,swing,21f,skin)
                    paint.color=outfit;canvas.drawRoundRect(32f,48f,64f,76f,12f,12f,paint)
                    val radius=if(style=="chibi") 29f else 25f
                    paint.color=hair;if(hairLength>0)canvas.drawRoundRect(48f-radius,23f,48f+radius,53f+hairLength*7f,15f,15f,paint);canvas.drawCircle(48f,29f,radius,paint)
                    paint.color=skin;canvas.drawOval(48f-radius*faceWidth/20f,34f-radius*.76f,48f+radius*faceWidth/20f,34f+radius*.76f,paint)
                    portrait?.let { bitmap ->
                        val rect=RectF(48f-radius*faceWidth/20f,34f-radius*.76f,48f+radius*faceWidth/20f,34f+radius*.76f)
                        val mask=Path();mask.addOval(rect,Path.Direction.CW)
                        canvas.save();canvas.clipPath(mask);paint.isFilterBitmap=false;canvas.drawBitmap(bitmap,null,rect,paint);canvas.restore()
                    }
                    if(kind==2){paint.color=hair;for(x in floatArrayOf(23f,73f))for(i in 0..2)canvas.drawCircle(x,22f+i*6f,7f,paint);canvas.drawOval(36f,39f,49f,45f,paint);canvas.drawOval(47f,39f,60f,45f,paint)}
                    paint.color=Color.rgb(36,32,44)
                    for(x in floatArrayOf(48f-eyeSpacing,48f+eyeSpacing)) canvas.drawOval(x-3f,29.5f,x+3f,38.5f,paint)
                    if(style=="amigurumi") {
                        paint.color=Color.argb(72,255,255,255)
                        for(y in 17..46 step 5) for(x in 32..64 step 6) {
                            if((x-48)*(x-48)+(y-31)*(y-31)<361) canvas.drawLine(x.toFloat(),y.toFloat(),x+3f,y+2f,paint)
                        }
                    }
                    canvas.restore();return
                }
                if(style=="chibi"&&(restTicks==0||routine==11||routine==7||routine==34&&skyKind==2)){
                    val id=if(dragging||jumping&&dropped||restTicks>0&&routine==7||routine==34&&restTicks>0)3 else if(jumping)1 else if(restTicks==0||routine==11)(sheepFrame/(if(restTicks>0&&routine==11)3 else 5))%3 else 4
                    drawRetroSheep(canvas,paint,id);canvas.restore();return
                }
                if(restTicks>0&&routine==34&&skyKind!=2){
                    // Fixed 2D stage; independent saucer and sheep actors.
                    val data=sheepUfoFrames[sheepUfoIndex[(240-restTicks).coerceIn(0,239)]]
                    var i=0
                    while(i<data.size){paint.color=sheepUfoPalette[data[i+4]];val x=data[i].toFloat();val y=data[i+1].toFloat();canvas.drawOval(x,y,x+data[i+2],y+data[i+3],paint);i+=5}
                    canvas.restore();return
                }
                if(restTicks>0&&routine==35){
                    val t=200-restTicks
                    fun o(x:Float,y:Float,r:Float,b:Float,c:Int){paint.color=c;canvas.drawOval(x,y,r,b,paint)}
                    val clean=((t-105)/40f).coerceIn(0f,1f)
                    val dirt=if(t<70)0f else 1f-clean
                    val wool=Color.rgb((247-177*dirt).toInt(),(235-170*dirt).toInt(),(215-149*dirt).toInt())
                    if(t in 15..69){for(i in 0..3){val xx=25f+i*12+sin(t*.19f+i)*5;val yy=3f+i*5;o(xx,yy,xx+15,yy+13,Color.argb(105,95,96,103))}}
                    if(t in 180..195){canvas.translate(48f,58f);canvas.rotate(sin(t*1.4f)*9f*(196-t)/16f);canvas.translate(-48f,-58f)}
                    if(t in 15..69){for(i in 0..4){val yy=8f+i*8;val xx=20f+i*10+sin(t*.6f+i)*5;o(xx,yy,xx+18,yy+22,Color.rgb(238,94,34));o(xx+5,yy+7,xx+13,yy+22,Color.rgb(255,209,71))}}
                    for(i in 0..3)o(20f+i*12,72f,26f+i*12,86f,Color.rgb(65,49,44))
                    o(10f,40f,72f,76f,wool);for(i in 0..4)o(10f+i*11,35f,29f+i*11,60f,wool)
                    o(59f,45f,84f,75f,Color.rgb(149,111,89));o(62f,44f,72f,50f,Color.rgb(105,78,67));o(69f,50f,81f,62f,Color.WHITE);o(75f,53f,80f,59f,Color.BLACK);o(78f,68f,85f,if(t in 15..80)79f else 73f,Color.rgb(66,46,38))
                    if(t in 70..94||t in 112..145||t in 165..195){for(i in 0..6){val yy=78f-((t*3+i*11)%42);val xx=8f+i*12;o(xx,yy,xx+8,yy+8,if(t<95)Color.rgb(114,204,241) else Color.rgb(240,251,255))}}
                    canvas.restore();return
                }
                if(restTicks>0&&routine==33){
                    val offset=sin(restTicks*.1f)*5f
                    val dark=Color.rgb(69,60,72)
                    for(j in 0..1){val xx=if(j==0)5f+offset else 48f-offset
                        paint.color=dark;for(i in 0..2)canvas.drawOval(xx+6+i*7,77f,xx+10+i*7,87f,paint)
                        paint.color=if(j==0)Color.rgb(245,234,213) else Color.rgb(72,73,81)
                        for(i in 0..2)canvas.drawCircle(xx+10+i*9,70f,10f,paint)
                        paint.color=dark;val hx=if(j==0)xx+27 else xx-2;canvas.drawOval(hx,63f,hx+13,78f,paint)
                        paint.color=Color.WHITE;canvas.drawCircle(hx+6,68f,2f,paint)
                    }
                    canvas.restore();return
                }
                if(restTicks>0&&routine in 13..14){
                    fun ov(x:Float,y:Float,ww:Float,hh:Float,c:Int){paint.color=c;canvas.drawOval(x,y,x+ww,y+hh,paint)}
                    val elapsed=150-restTicks
                    val chase=routine==13&&elapsed<95
                    val sx=if(chase)48f+sin(elapsed*.21f)*10f else 51f
                    val wx=if(chase)3f+sin(elapsed*.21f-1f)*8f else 8f
                    val dark=Color.rgb(53,45,57);val wool=Color.rgb(248,238,217);val grey=Color.rgb(104,115,132)
                    canvas.save();canvas.translate(wx,43f);canvas.scale(.48f,.48f)
                    for(part in animalShapes[0])ov(part[0].toFloat(),part[1].toFloat(),part[2].toFloat(),part[3].toFloat(),when(part[4]){0->grey;1->wool;else->dark})
                    canvas.restore()
                    val bob=if(chase)abs(sin(elapsed*.35f))*5f else 0f
                    for(i in 0..3)ov(sx+5+i*6,80f-bob,4f,9f,dark)
                    ov(sx-4,69f-bob,9f,8f,wool)
                    for(i in 0..3)ov(sx+i*6,66f-bob,14f,16f,wool)
                    ov(sx+23,68f-bob,13f,16f,dark);ov(sx+20,66f-bob,9f,5f,dark);ov(sx+31,71f-bob,3f,4f,Color.WHITE)
                    if(!chase){ov(42f,47f,8f,8f,Color.rgb(235,130,155));ov(49f,47f,8f,8f,Color.rgb(235,130,155));ov(46f,52f,7f,7f,Color.rgb(235,130,155))}
                    canvas.restore();return
                }
                val sleeping=restTicks>0&&(routine==0||routine==18)
                val waking=sleeping&&restTicks<15
                val blinking=!sleeping&&!dragging&&!jumping&&sheepFrame%97<3
                val transition=if(restTicks>0&&routine>=15)minOf(1f,(150-restTicks).coerceAtLeast(0)/10f,restTicks/10f) else 1f
                val bathing=restTicks>0&&(routine==8||routine==25&&restTicks<85)
                val rolling=restTicks>0&&(routine==9||routine==31)
                if(bathing){paint.color=Color.rgb(100,185,221);canvas.drawOval(5f,76f,94f,91f,paint)}
                canvas.save()
                if(landingTicks>0&&!jumping){val squash=if(sheepHardLanding) .24f else .10f;val q=minOf(1f,landingTicks/10f);canvas.translate(0f,87f*squash*q);canvas.scale(1f,1f-squash*q)}
                if(dragging){canvas.rotate(-12f,48f,48f);canvas.translate(0f,-4f)}else if(jumping){canvas.rotate(if(verticalSpeed<0f)-10f else 10f,48f,60f)}
                if(restTicks>0&&routine==24)canvas.translate(-abs(sin(restTicks*.045f))*25f,0f)
                if(restTicks>0&&routine==15)canvas.rotate(sin(restTicks*.35f)*5f*transition,43f,75f)
                if(restTicks>0&&routine==16&&restTicks in 55..75)canvas.translate(-abs(sin(restTicks*.9f))*6f,0f)
                if(restTicks>0&&routine==17){canvas.translate(-4f,5f);canvas.scale(1.05f,.94f)}
                if(restTicks>0&&routine==32)canvas.translate(0f,-sin((150-restTicks)*3.1415927f/150f)*19f)
                if(restTicks>0&&routine==12)canvas.translate(0f,-abs(sin(restTicks*.22f))*9f)
                if(rolling){val duration=if(routine==31)150f else 65f;if(routine==31)canvas.translate(0f,-abs(sin(restTicks*.10f))*13f);canvas.rotate((duration-restTicks)*360f/duration,48f,52f)}
                if(sleeping) {val duration=if(routine==18)150 else 100;val crouch=minOf(1f,restTicks/15f,(duration-restTicks).coerceAtLeast(0)/15f);val breath=sin(restTicks*.12f)*.018f*crouch;canvas.translate(0f,20f*crouch);canvas.scale(1f,1f-.23f*crouch+breath)}
                if(splash>0||bathing){val shake=if(!bathing||restTicks<20)3f else 1f;canvas.translate(sin((if(bathing)restTicks else splash)*1.5f)*shake,0f)}
                paint.color=Color.rgb(69,60,72)
                val blackWool=restTicks>0&&routine==29&&restTicks in 35..115
                val fleece=if(blackWool)Color.rgb(73,74,85) else if(style=="cartoon")Color.rgb(255,248,238) else Color.rgb(245,234,213)
                val fleeceShadow=if(blackWool)Color.rgb(49,50,62) else Color.rgb(205,186,159)
                val fleeceLight=if(blackWool)Color.rgb(98,99,112) else Color.rgb(255,249,235)
                paint.color=fleeceShadow;val tail=sin(phase)*2;canvas.drawOval(1f,43f+tail,20f,58f+tail,paint);paint.color=fleece;canvas.drawOval(3f,43f+tail,18f,55f+tail,paint)
                paint.color=Color.rgb(69,60,72)
                for(i in 0..3){val x=22f+i*13;canvas.drawRoundRect(x,60f,x+8,87f-(if(dragging)abs(sin(i*1.6f)*5) else if(jumping)8f else if(sleeping)0f else abs(sin(phase+i*1.5708f)*5)*sheepGait),4f,4f,paint)}
                paint.color=fleeceShadow
                for(i in 0..5){val x=sheepTufts[i*2];val y=sheepTufts[i*2+1];canvas.drawCircle(x,y,19f,paint)}
                paint.color=fleece
                for(i in 0..5){val x=sheepTufts[i*2];val y=sheepTufts[i*2+1];canvas.drawOval(x-18f,y-19f,x+18f,y+16f,paint)}
                if(style!="amigurumi"){paint.color=fleeceLight;canvas.drawOval(25f,21f,39f,27f,paint);canvas.drawOval(44f,23f,59f,29f,paint);canvas.drawOval(10f,36f,23f,42f,paint)}
                if(style=="amigurumi"){
                    paint.color=Color.rgb(182,164,138);paint.style=Paint.Style.STROKE;paint.strokeWidth=1.3f
                    for(y in 28..71 step 5)for(x in 14..69 step 6)if((x-42)*(x-42)+(y-49)*(y-49)<576)canvas.drawArc(x.toFloat(),y.toFloat(),x+5f,y+4f,0f,180f,false,paint)
                    paint.style=Paint.Style.FILL
                }
                if(wet||restTicks>0&&routine==25&&restTicks>=85){paint.color=Color.rgb(136,110,87);for(i in 0..4)canvas.drawOval(15f+i*11,47f+i%2*10,22f+i*11,53f+i%2*10,paint)}
                if(splash>0){paint.color=Color.rgb(79,170,215);for(i in 0..5){val dx=9f+i*14;val dy=75f-(32-splash)*(i%3+1)/2f;canvas.drawOval(dx,dy,dx+4,dy+7,paint)}}
                if(restTicks>0&&routine==3&&!wet){paint.color=Color.rgb(103,173,88);canvas.drawOval(72f,77f,91f,84f,paint)}
                val headDip=sheepHeadDip
                if(restTicks>0&&routine==5){paint.color=Color.rgb(79,170,215);canvas.drawOval(65f,81f,94f,87f,paint)}
                if(restTicks>0&&routine==6){paint.color=Color.rgb(79,150,68);canvas.drawRect(79f,75f,82f,87f,paint);paint.color=Color.rgb(234,133,173);for(i in 0..4){val angle=i*1.2566f;canvas.drawCircle(80f+cos(angle)*5f,73f+sin(angle)*5f,3.8f,paint)};paint.color=Color.YELLOW;canvas.drawCircle(80f,73f,2.5f,paint)}
                if(restTicks>0&&routine==7){paint.color=Color.rgb(230,172,46);for(i in 0..2)canvas.drawCircle(18f+i*8,18f+abs(sin(restTicks*.15f+i))*8f,3f,paint)}
                canvas.save();canvas.translate(0f,headDip)
                paint.color=Color.rgb(69,60,72);canvas.drawOval(55f,36f,74f,45f,paint);canvas.drawOval(60f,40f,90f,74f,paint);canvas.drawOval(64f,40f,81f,if(sleeping)47f else 50f,paint)
                paint.color=Color.rgb(128,101,119);canvas.drawOval(57f,38f,70f,42f,paint);canvas.drawOval(66f,42f,77f,46f,paint)
                paint.color=fleece;canvas.drawOval(59f,29f,78f,43f,paint)
                paint.color=Color.rgb(35,29,39);canvas.drawOval(83f,61f,88f,65f,paint)
                paint.color=Color.WHITE
                if(landingTicks>0||dragging||jumping&&dropped){canvas.drawOval(73f,48f,85f,58f,paint);paint.color=Color.BLACK;canvas.drawCircle(79f,53f,2f,paint);canvas.drawOval(77f,63f,84f,70f,paint)}else if((sleeping&&!waking)||blinking){canvas.drawRect(74f,52f,84f,54f,paint)}else{canvas.drawCircle(79f,53f,5f,paint);paint.color=Color.BLACK;canvas.drawCircle(81f,53f,2f,paint);paint.color=Color.WHITE;canvas.drawCircle(80f,52f,.8f,paint)}
                if(restTicks>0&&(routine==17||routine==16&&restTicks in 55..75)){paint.color=Color.rgb(35,29,39);canvas.drawOval(76f,62f,85f,70f,paint)}
                if(restTicks>0&&routine in 26..28){paint.color=Color.rgb(35,29,39);if(routine==26)canvas.drawOval(76f,63f,84f,66f,paint) else if(routine==27)canvas.drawOval(76f,61f,86f,70f,paint)}
                canvas.restore();canvas.restore()
                if(restTicks>0){
                    when(routine){
                        15->{paint.color=Color.rgb(236,177,71);for(i in 0..2)canvas.drawCircle(13f+i*7,29f+sin(restTicks*.3f+i)*5f,2f,paint)}
                        16->{if(restTicks in 45..75){paint.color=Color.rgb(185,221,245);for(i in 0..3)canvas.drawCircle(88f+i%2*4,48f+i*5,2f,paint)}}
                        18->{paint.color=Color.rgb(170,196,230);for(i in 0..2){val yy=28f-((150-restTicks+i*10)%25);canvas.drawRect(68f+i*7,yy,73f+i*7,yy+2f,paint);canvas.drawRect(68f+i*7,yy+5f,73f+i*7,yy+7f,paint);canvas.drawLine(73f+i*7,yy+1f,68f+i*7,yy+6f,paint)}}
                        19->{val bx=72f+sin(restTicks*.12f)*13f;val by=19f+cos(restTicks*.14f)*9f;val wing=4f+abs(sin(restTicks*.7f))*6f;paint.color=Color.rgb(223,143,229);canvas.drawOval(bx-wing,by-5f,bx,by+5f,paint);canvas.drawOval(bx,by-5f,bx+wing,by+5f,paint);paint.color=Color.rgb(70,49,74);canvas.drawOval(bx-1f,by-5f,bx+1f,by+6f,paint)}
                        23->{val bx=77f+sin(restTicks*.15f)*9f;paint.color=Color.rgb(220,108,76);canvas.drawCircle(bx,81f-abs(sin(restTicks*.15f))*9f,7f,paint)}
                        26->{paint.color=Color.rgb(240,153,172);for(i in 0..2){val yy=30f-((150-restTicks+i*11)%25);canvas.drawCircle(65f+i*8,yy,3f,paint)}}
                        27->{paint.color=Color.rgb(235,188,70);for(i in 0..2)canvas.drawCircle(70f+i*8,23f+sin(restTicks*.18f+i)*6f,3f,paint)}
                        28->{if(skyKind!=1){paint.color=Color.rgb(140,193,234);canvas.drawCircle(79f,20f,9f,paint);paint.color=Color.WHITE;canvas.drawCircle(82f,17f,7f,paint)}}
                        30->{paint.color=Color.rgb(219,192,87);if(restTicks<95)canvas.drawOval(5f,83f,24f,89f,paint)}
                        24->{paint.color=Color.rgb(102,156,78);for(i in 0..3)canvas.drawOval(2f+i*6,56f-i%2*8,19f+i*6,87f,paint)}
                    }
                }
                if(bathing){paint.color=Color.rgb(220,245,255);for(i in 0..5){val dy=(restTicks+i*11)%45;canvas.drawCircle(15f+i*13,76f-dy,3f+(i%3),paint)}}
                canvas.restore()
            }
        }
        var lastX=0f;var lastY=0f
        var downX=0f;var downY=0f;var moved=false
        val slop=ViewConfiguration.get(this).scaledTouchSlop
        v.setOnTouchListener { _,e ->
            when(e.actionMasked){
                MotionEvent.ACTION_DOWN -> { clearSky();skyOriginY=-1;hideBubble();clearObstacle();dragging=true;jumping=false;dropped=false;restTicks=0;verticalSpeed=0f;lastX=e.rawX;lastY=e.rawY;downX=lastX;downY=lastY;moved=false;sheepThrowX=0f;sheepDragX=0f;sheepDragY=0f;sheepDragTime=android.os.SystemClock.uptimeMillis();v.invalidate();true }
                MotionEvent.ACTION_MOVE -> {
                    if(hypot(e.rawX-downX,e.rawY-downY)>slop)moved=true
                    p.x=(p.x+(e.rawX-lastX).toInt()).coerceIn(0,(screenArea().width()-size).coerceAtLeast(0))
                    p.y=(p.y+(e.rawY-lastY).toInt()).coerceIn(0,(screenArea().height()-size).coerceAtLeast(0))
                    if(!custom){val now=android.os.SystemClock.uptimeMillis();val dt=(now-sheepDragTime).coerceIn(8L,120L).toFloat();sheepDragX=(e.rawX-lastX)*40f/dt;sheepDragY=(e.rawY-lastY)*40f/dt;sheepDragTime=now;v.invalidate()};lastX=e.rawX;lastY=e.rawY;window?.updateViewLayout(v,p);true
                }
                MotionEvent.ACTION_UP -> {dragging=false;if(moved&&!paused){jumping=true;dropped=true;val recent=!custom&&android.os.SystemClock.uptimeMillis()-sheepDragTime<120;sheepThrowX=if(recent)sheepDragX.coerceIn(-size*.24f,size*.24f) else 0f;verticalSpeed=if(recent)sheepDragY.coerceIn(-size*.22f,size*.20f) else 0f};if(!moved&&!paused){if(!custom){jumping=true;verticalSpeed=-size*.16f;playJumpEffect()}else if(vocalAnimal()){routine=if(kind==3)20+kotlin.random.Random.nextInt(3) else 20;restTicks=if(kind==3)150 else 65}};true}
                MotionEvent.ACTION_CANCEL -> {dragging=false;jumping=true;sheepThrowX=0f;verticalSpeed=0f;true}
                else -> false
            }
        }
        try { window?.addView(v,p);pet=v;handler.post(frame) } catch (_: Exception) {stopSelf()}
        return START_NOT_STICKY
    }
    override fun onDestroy() {
        clearSky();clearObstacle();silence();speech?.shutdown();speech=null;speechReady=false
        handler.removeCallbacksAndMessages(null)
        pet?.let { try { window?.removeView(it) } catch (_: IllegalArgumentException) {} }
        pet=null;portrait?.recycle();portrait=null;super.onDestroy()
    }
}
