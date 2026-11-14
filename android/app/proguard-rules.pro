# Project-specific R8 rules. Flutter and the plugins (Firebase, Google
# Maps, image_picker, video_player, geolocator) bring their own consumer
# rules; these cover what they leave out.

# Crashlytics: readable stack traces.
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception
-renamesourcefileattribute SourceFile

# Flutter's deferred components refer to Play Core, which this app doesn't
# ship.
-dontwarn com.google.android.play.core.**

# Firebase Messaging's background handler and Google Play services.
-keep class io.flutter.plugins.firebase.messaging.** { *; }
-dontwarn com.google.android.gms.**

# ExoPlayer (video_player) reflection.
-dontwarn androidx.media3.**
