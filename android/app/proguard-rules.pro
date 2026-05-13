# Add project specific ProGuard rules here.

# Capacitor / WebView bridge — keep all JS interface classes
-keep class com.getcapacitor.** { *; }
-keep class com.quizgame.** { *; }
-dontwarn com.getcapacitor.**

# AdMob / Google Mobile Ads
-keep class com.google.android.gms.ads.** { *; }
-dontwarn com.google.android.gms.ads.**

# Keep line numbers in stack traces
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# AndroidX
-keep class androidx.** { *; }
-dontwarn androidx.**
