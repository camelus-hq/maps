// JNI bridge from SpeechNative.kt to parakeet.cpp's flat C API.
//
// The model is loaded once per process into a `parakeet_ctx` and reused across
// utterances; every call is serialised by a mutex, so a decode can never run
// concurrently with a load/unload (or with another decode). No exception ever
// crosses the boundary: a failure is reported as null/false with the reason in
// `lastError`.
#include <jni.h>

#include <mutex>
#include <string>

#include "parakeet_capi.h"

namespace {

parakeet_ctx* g_ctx = nullptr;
std::mutex g_mutex;
std::string g_error;

std::string take_error(const char* text) {
    return text != nullptr ? std::string(text) : std::string();
}

}  // namespace

extern "C" {

JNIEXPORT jint JNICALL Java_app_camelus_maps_SpeechNative_nativeAbiVersion(JNIEnv*, jobject) {
    return parakeet_capi_abi_version();
}

JNIEXPORT jboolean JNICALL Java_app_camelus_maps_SpeechNative_nativeLoad(
    JNIEnv* env, jobject, jstring path) {
    std::lock_guard<std::mutex> lock(g_mutex);
    g_error.clear();
    if (g_ctx != nullptr) {
        return JNI_TRUE;  // already resident
    }
    if (path == nullptr) {
        g_error = "no model path";
        return JNI_FALSE;
    }
    const char* c_path = env->GetStringUTFChars(path, nullptr);
    if (c_path == nullptr) {
        g_error = "no model path";
        return JNI_FALSE;
    }
    parakeet_ctx* ctx = parakeet_capi_load(c_path);
    env->ReleaseStringUTFChars(path, c_path);
    if (ctx == nullptr) {
        g_error = take_error(parakeet_capi_load_error());
        if (g_error.empty()) {
            g_error = "the model could not be loaded";
        }
        return JNI_FALSE;
    }
    g_ctx = ctx;
    return JNI_TRUE;
}

JNIEXPORT void JNICALL Java_app_camelus_maps_SpeechNative_nativeUnload(JNIEnv*, jobject) {
    std::lock_guard<std::mutex> lock(g_mutex);
    if (g_ctx != nullptr) {
        parakeet_capi_free(g_ctx);
        g_ctx = nullptr;
    }
    g_error.clear();
}

JNIEXPORT jboolean JNICALL Java_app_camelus_maps_SpeechNative_nativeIsLoaded(
    JNIEnv*, jobject) {
    std::lock_guard<std::mutex> lock(g_mutex);
    return g_ctx != nullptr ? JNI_TRUE : JNI_FALSE;
}

// Transcribes mono float PCM. `sample_rate` is 16000 in practice; a different
// rate is resampled by the library. Returns the transcript (possibly empty) or
// null on failure (see lastError).
JNIEXPORT jstring JNICALL Java_app_camelus_maps_SpeechNative_nativeTranscribe(
    JNIEnv* env, jobject, jfloatArray samples, jint n_samples, jint sample_rate) {
    std::lock_guard<std::mutex> lock(g_mutex);
    if (g_ctx == nullptr) {
        g_error = "the model is not loaded";
        return nullptr;
    }
    if (samples == nullptr || n_samples <= 0) {
        g_error = "no audio";
        return nullptr;
    }
    jfloat* pcm = env->GetFloatArrayElements(samples, nullptr);
    if (pcm == nullptr) {
        g_error = "no audio";
        return nullptr;
    }
    char* text = parakeet_capi_transcribe_pcm(g_ctx, pcm, n_samples, sample_rate, 0);
    env->ReleaseFloatArrayElements(samples, pcm, JNI_ABORT);
    if (text == nullptr) {
        g_error = take_error(parakeet_capi_last_error(g_ctx));
        if (g_error.empty()) {
            g_error = "transcription failed";
        }
        return nullptr;
    }
    jstring out = env->NewStringUTF(text);
    parakeet_capi_free_string(text);
    return out;
}

JNIEXPORT jstring JNICALL Java_app_camelus_maps_SpeechNative_nativeLastError(
    JNIEnv* env, jobject) {
    return env->NewStringUTF(g_error.c_str());
}

}  // extern "C"
