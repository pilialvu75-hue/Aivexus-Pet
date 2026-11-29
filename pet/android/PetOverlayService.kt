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
    private fun chooseRoutine():Int=if(!custom){var n=kotlin.random.Random.nextInt(31);var candidate=if(n>=20)n+3 else n;if(candidate==sheepLastRoutine){n=(n+1)%31;candidate=if(n>=20)n+3 else n};sheepLastRoutine=candidate;candidate} else if(vocalAnimal()) 20+kotlin.random.Random.nextInt(3) else 0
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
            if(!awake&&wasAwake){silence();clearObstacle();sheepThrowX=0f}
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
                if(!jumping && restTicks==0 && ++walkTicks>=nextWalk){walkTicks=0;nextWalk=kotlin.random.Random.nextInt(100,300);routine=chooseRoutine();restTicks=if(custom&&kind==3&&routine>=20)150 else if(routine==0)100 else if(routine==3)90 else if(routine==8)90 else if(!custom&&routine>=13)150 else if(routine>=5)65 else 45;wet=false;if(!custom&&routine==3)playJumpEffect(true)}
                if(restTicks>0){
                    restTicks--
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
        if (intent?.action == "PAUSE") { paused = !paused; if(paused){silence();clearObstacle()}; return START_NOT_STICKY }
        if (intent?.action == "SHEEP_SCENE") {
            val id=intent.getIntExtra("scene",-1)
            if(pet!=null&&!custom&&(id in 0..19||id in 23..33)){
                clearObstacle();dragging=false;jumping=false;dropped=false;verticalSpeed=0f;sheepThrowX=0f;wet=false;splash=0;landingTicks=0
                routine=id;restTicks=when(id){0->100;3,8->90;in 13..33->150;in 5..12->65;else->45};walkTicks=0;paused=false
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
        if(!custom&&(initialScene in 0..19||initialScene in 23..33)){
            clearObstacle();jumping=false;dropped=false;verticalSpeed=0f;sheepThrowX=0f;wet=false;splash=0;landingTicks=0;routine=initialScene
            restTicks=when(initialScene){0->100;3,8->90;in 13..33->150;in 5..12->65;else->45};walkTicks=0;paused=false
            if(initialScene==3)playJumpEffect(true)
        }
        if (pet != null) { paused=false;dragging=false;handler.removeCallbacks(frame);handler.post(frame);pet?.invalidate(); return START_NOT_STICKY }
        window = getSystemService(WINDOW_SERVICE) as WindowManager
        val p = WindowManager.LayoutParams(size,size,WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,PixelFormat.TRANSLUCENT)
        p.gravity = Gravity.TOP or Gravity.LEFT
        p.x = 0; p.y = (screenArea().height()-size).coerceAtLeast(0)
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
                        if(routine!=22){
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
                        28->{paint.color=Color.rgb(140,193,234);canvas.drawCircle(79f,20f,9f,paint);paint.color=Color.WHITE;canvas.drawCircle(82f,17f,7f,paint)}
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
                MotionEvent.ACTION_DOWN -> { hideBubble();clearObstacle();dragging=true;jumping=false;dropped=false;restTicks=0;verticalSpeed=0f;lastX=e.rawX;lastY=e.rawY;downX=lastX;downY=lastY;moved=false;sheepThrowX=0f;sheepDragX=0f;sheepDragY=0f;sheepDragTime=android.os.SystemClock.uptimeMillis();v.invalidate();true }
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
        clearObstacle();silence();speech?.shutdown();speech=null;speechReady=false
        handler.removeCallbacksAndMessages(null)
        pet?.let { try { window?.removeView(it) } catch (_: IllegalArgumentException) {} }
        pet=null;portrait?.recycle();portrait=null;super.onDestroy()
    }
}
