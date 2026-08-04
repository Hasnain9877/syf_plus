# Flutter
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Kotlin
-keep class kotlin.** { *; }
-dontwarn kotlin.**


# DeepAR
-keep class ai.deepar.** { *; }
-dontwarn ai.deepar.**

# FFmpeg
-keep class com.arthenica.** { *; }
-dontwarn com.arthenica.**

# WebView
-keep class com.pichillilorenzo.** { *; }
-keep class * { @android.webkit.JavascriptInterface *; }

# Google / Firebase
-keep class com.google.** { *; }
-dontwarn com.google.**

# OneSignal
-keep class com.onesignal.** { *; }

# Socket
-keep class io.socket.** { *; }

# Razorpay
-keep class com.razorpay.** { *; }
-dontwarn com.razorpay.**

# Billing
-keep class com.android.billingclient.** { *; }

# Safety (IMPORTANT)
-keepattributes *Annotation*
-dontwarn sun.misc.**
-dontwarn java.lang.invoke.**