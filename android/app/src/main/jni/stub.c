// The speech-engine stub, built when parakeet.cpp's sources were not fetched.
//
// It exists so `System.loadLibrary("openmaps_speech")` still succeeds and the
// app can report the engine as unavailable (the JNI entry points SpeechNative
// declares are simply absent, so the first call fails cleanly with
// UnsatisfiedLinkError and is caught there).
int openmaps_speech_stub(void) {
    return 0;
}
