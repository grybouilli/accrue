#include "../android_log.hpp"
#include "../convtasnet_online_service/convtasnet_processor.hpp"
#include "flutter_cpp_bridge/service_helpers.h"
#include <arduous/api/arduous_plugin_api.hpp>
#include <arduous/apps/offline_inferences_app.hpp>
#include <arduous/models/models_registry.hpp>
#include <cxxopts.hpp>
#include <dlfcn.h>
#include <filesystem>
#include <memory>
#include <oboe_utils/oboe_utils.hpp>
#include <oboe_utils/shared_audio_file.hpp>

namespace fs = std::filesystem;

obut::SharedAudioFile<float> shared_source1;
obut::IOStreamHandler<oboe::AudioFormat::Float> io_source1(
    cvt_io_config.sample_rate, cvt_io_config.audio_in.length, shared_source1, oboe::SharingMode::Shared);

obut::SharedAudioFile<float> shared_source2;
obut::IOStreamHandler<oboe::AudioFormat::Float> io_source2(
    cvt_io_config.sample_rate, cvt_io_config.audio_in.length, shared_source2, oboe::SharingMode::Shared);

obut::SharedAudioFile<float> shared_output;
obut::IOStreamHandler<oboe::AudioFormat::Float> io_output(
    cvt_io_config.sample_rate, cvt_io_config.audio_out.length, shared_output, oboe::SharingMode::Shared);

obut::SharedAudioFile<float> mix;
obut::IOStreamHandler<oboe::AudioFormat::Float> io_mix(
    cvt_io_config.sample_rate, cvt_io_config.audio_in.length, mix, oboe::SharingMode::Shared);

arduous::ArduousOutput separated_audio;

std::unique_ptr<OfflineInferenceApp> offline_inferences_app;

static void anchor() { }

std::string get_lib_dir()
{
    Dl_info info;
    if (dladdr(reinterpret_cast<void*>(&anchor), &info) && info.dli_fname) {
        std::string path = info.dli_fname;
        auto slash = path.find_last_of('/');
        return slash == std::string::npos ? "" : path.substr(0, slash);
    }
    return "";
}

void start_fn()
{
    LOGI("Starting convtasnet");
    LOGI("%s", std::filesystem::current_path().string().c_str());
    std::error_code ec;
    std::filesystem::current_path(get_lib_dir(), ec);
    char const* argv[] = { "app", "-a", "liboffline_convtasnet_config.json.so", "-i", "none", "-o", "none" };
    auto options = OfflineInferenceApp::get_options();
    auto args = options.parse(7, argv);

    auto [new_argc, std_new_argv] = AppBase::get_options_from_config_file(args);
    std_new_argv.insert(std_new_argv.begin(), argv[0]);
    new_argc++;

    std::vector<const char*> new_argv;
    new_argv.reserve(std_new_argv.size());
    for (const auto& s : std_new_argv)
        new_argv.push_back(s.c_str());
    for (const auto e : new_argv) {
        std::cout << e << " ";
    }

    std::cout << std::endl;
    args = options.parse(new_argc, new_argv.data());
    offline_inferences_app = std::make_unique<OfflineInferenceApp>(args);
    separated_audio.info.data = nullptr;
}

void stop_fn()
{
}

void sync_mix()
{
    const size_t prev_source1_read_pos = shared_source1.read_pos.load();
    const size_t prev_source2_read_pos = shared_source2.read_pos.load();

    mix.clear();
    std::vector<float> s1(shared_source1.size(), 0.f);
    std::vector<float> s2(shared_source2.size(), 0.f);

    shared_source1.read_pos = 0;
    shared_source2.read_pos = 0;

    shared_source1.read(s1.data(), shared_source1.size());
    shared_source2.read(s2.data(), shared_source2.size());

    shared_source1.read_pos = prev_source1_read_pos;
    shared_source2.read_pos = prev_source2_read_pos;

    const size_t final_sample_count = std::max(s1.size(), s2.size());

    for (auto s = 0; s < final_sample_count; ++s) {
        const float s1_contrib = s >= s1.size() ? 0.f : s1[s];
        const float s2_contrib = s >= s2.size() ? 0.f : s2[s];
        const float res = (s1_contrib + s2_contrib)/2.f;
        mix.write(&res, 1);
    }
}

void record_source(obut::IOStreamHandler<oboe::AudioFormat::Float>& io_handler, const size_t idx)
{
    LOGI("Starting input %zu...", idx);
    if (io_handler.start_input_stream()) {
        LOGI("Input %zu started.", idx);
    } else {
        LOGI("Error while starting input %zu.", idx);
    }
}

FCB_EXPORT void record_source(int source)
{

    if (source == 1) {
        shared_source1.clear();
        record_source(io_source1, source);
    } else {
        shared_source2.clear();
        record_source(io_source2, source);
    }
}

void stop_source_recording(obut::IOStreamHandler<oboe::AudioFormat::Float>& io_handler, const size_t idx)
{
    LOGI("Stopping input %zu...", idx);
    if (io_handler.stop_input_stream()) {
        LOGI("Input %zu stopped.", idx);
    } else {
        LOGI("Error while stopping input %zu.", idx);
    }
    sync_mix();
}

FCB_EXPORT void stop_source_recording(int idx)
{
    if (idx == 1) {
        stop_source_recording(io_source1, idx);
    } else {
        stop_source_recording(io_source2, idx);
    }
}

void start_source_playback(obut::IOStreamHandler<oboe::AudioFormat::Float>& io_handler, const size_t idx)
{
    LOGI("Starting output %zu...", idx);
    if (io_handler.start_output_stream()) {
        LOGI("Output %zu started.", idx);
    } else {
        LOGI("Error while starting output %zu.", idx);
    }
}

FCB_EXPORT void start_source_playback(int source)
{

    if (source == 1) {
        start_source_playback(io_source1, source);
    } else if (source == 2) {
        start_source_playback(io_source2, source);
    } else {
        start_source_playback(io_mix, source);
    }
}

FCB_EXPORT void start_voice_playback(int voice)
{
    if (separated_audio.info.data != nullptr) {
        shared_output.read_pos = 0;
        shared_output.clear();
        const auto clip_length = separated_audio.data.size() / 2;
        shared_output.write(separated_audio.data.data() + voice * clip_length, clip_length);
        start_source_playback(io_output, voice);
    }
}

void stop_source_playback(obut::IOStreamHandler<oboe::AudioFormat::Float>& io_handler, const size_t idx)
{
    LOGI("Stopping output %zu...", idx);
    if (io_handler.stop_output_stream()) {
        LOGI("Input %zu stopped.", idx);
    } else {
        LOGI("Error while stopping output %zu.", idx);
    }
    if (idx == 1) {
        shared_source1.read_pos = 0;
    } else if (idx == 2) {
        shared_source2.read_pos = 0;
    } else {
        mix.read_pos = 0;
    }
}

FCB_EXPORT void stop_voice_playback(int voice)
{
    stop_source_playback(io_output, voice);
}

FCB_EXPORT void stop_source_playback(int idx)
{
    if (idx == 1) {
        stop_source_playback(io_source1, idx);
    } else if (idx == 2) {
        stop_source_playback(io_source2, idx);
    } else {
        stop_source_playback(io_mix, idx);
    }
}

FCB_EXPORT void separate()
{
    std::vector<int64_t> latencies;
    std::vector<float> input_audio(mix.size(), 0);
    mix.read_pos = 0;
    mix.read(input_audio.data(), input_audio.size());
    mix.read_pos = 0;
    arduous::ArduousInputView model_in_buffer;
    model_in_buffer.data = input_audio.data();
    model_in_buffer.channels = cvt_io_config.audio_in.channels;
    model_in_buffer.frames = input_audio.size();
    model_in_buffer.sample_rate = cvt_io_config.sample_rate;
    model_in_buffer.layout = cvt_io_config.audio_in.layout;
    separated_audio = offline_inferences_app->process_audio(model_in_buffer, latencies);
    separated_audio.info.data = separated_audio.data.data();
    LOGI("Separating audio of length %d", model_in_buffer.frames);
    LOGI("Separation done");
}

FCB_EXPORT_STANDALONE(start_fn, stop_fn)
