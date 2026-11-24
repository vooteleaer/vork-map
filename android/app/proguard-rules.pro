# The JNI library calls VorkStorage.connect() by name.
-keep class org.vork.map.VorkStorage { public static int connect(); }
