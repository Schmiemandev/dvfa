# Release builds are shrunk and obfuscated by R8. Keep the classes targeted by
# Challenges 11 and 12 readable so the dynamic-instrumentation exercises stay at
# their intended difficulty (remove these rules for an extra-hard mode).
-keep class com.schmiemandev.dvfa.** { *; }
-keep class io.flutter.plugins.localauth.** { *; }
