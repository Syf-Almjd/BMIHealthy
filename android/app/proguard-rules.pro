# Keep rules for release builds. Room instantiates its generated database classes by name,
# and WorkManager (pulled in by the ads SDK) starts at app launch, so these must survive R8.
-keep class androidx.work.** { *; }
-keep class androidx.room.** { *; }
-keep class * extends androidx.room.RoomDatabase { *; }
-keep class androidx.startup.** { *; }
-keep class * implements androidx.startup.Initializer { *; }
-dontwarn androidx.work.**
