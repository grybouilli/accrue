#include "../android_log.hpp"
#include "../convtasnet_online_service/convtasnet_processor.hpp"
#include "flutter_cpp_bridge/service_helpers.h"
#include <arduous/api/arduous_plugin_api.hpp>
#include <arduous/apps/offline_inferences_app.hpp>
#include <arduous/models/models_registry.hpp>
#include <cxxopts.hpp>
#include <dlfcn.h>
#include <filesystem>
#include <map>
#include <memory>
#include <oboe_utils/oboe_utils.hpp>
#include <oboe_utils/shared_audio_file.hpp>
#include <optional>
#include <tuple>

namespace fs = std::filesystem;

enum class BufferRole : int
{
    Source1 = 1, // matches the Dart-side ids (1, 2, 3)
    Source2 = 2,
    Mix = 3,
    Output = 4,  // separated-voice output buffer
};

struct AudioBuffer
{
    obut::SharedAudioFile<float> file;
    obut::IOStreamHandler<oboe::AudioFormat::Float> io;

    AudioBuffer(const int32_t sample_rate, const int32_t buffer_size)
        : io(sample_rate, buffer_size, file, oboe::SharingMode::Shared)
    {
    }
};

std::map<BufferRole, AudioBuffer> buffers = [] {
    std::map<BufferRole, AudioBuffer> b;
    const auto emplace = [&](const BufferRole role, const int32_t buffer_size) {
        b.emplace(std::piecewise_construct, std::forward_as_tuple(role),
                  std::forward_as_tuple(cvt_io_config.sample_rate, buffer_size));
    };
    emplace(BufferRole::Source1, cvt_io_config.audio_in.length);
    emplace(BufferRole::Source2, cvt_io_config.audio_in.length);
    emplace(BufferRole::Mix, cvt_io_config.audio_in.length);
    emplace(BufferRole::Output, cvt_io_config.audio_out.length);
    return b;
}();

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

FCB_EXPORT void set_io_devices(int in_id, int out_id){
    for(auto& [role, buffer]: buffers){
        buffer.io.set_input_device(in_id);
        buffer.io.set_output_device(out_id);
    }
}

std::optional<BufferRole> playback_role(const int id)
{
    switch (id) {
    case 1:
        return BufferRole::Source1;
    case 2:
        return BufferRole::Source2;
    case 3:
        return BufferRole::Mix;
    default:
        return std::nullopt;
    }
}

void sync_mix()
{
    auto& s1 = buffers.at(BufferRole::Source1);
    auto& s2 = buffers.at(BufferRole::Source2);
    auto& mix = buffers.at(BufferRole::Mix);

    const size_t prev_source1_read_pos = s1.file.read_pos.load();
    const size_t prev_source2_read_pos = s2.file.read_pos.load();

    mix.file.clear();
    std::vector<float> s1_samples(s1.file.size(), 0.f);
    std::vector<float> s2_samples(s2.file.size(), 0.f);

    s1.file.read_pos = 0;
    s2.file.read_pos = 0;

    s1.file.read(s1_samples.data(), s1.file.size());
    s2.file.read(s2_samples.data(), s2.file.size());

    s1.file.read_pos = prev_source1_read_pos;
    s2.file.read_pos = prev_source2_read_pos;

    const size_t final_sample_count = std::max(s1_samples.size(), s2_samples.size());

    for (auto sample = 0; sample < final_sample_count; ++sample) {
        const float s1_contrib = sample >= s1_samples.size() ? 0.f : s1_samples[sample];
        const float s2_contrib = sample >= s2_samples.size() ? 0.f : s2_samples[sample];
        const float res = (s1_contrib + s2_contrib)/2.f;
        mix.file.write(&res, 1);
    }
}

void start_recording(obut::IOStreamHandler<oboe::AudioFormat::Float>& io_handler, const int id)
{
    LOGI("Starting input %d...", id);
    if (io_handler.start_input_stream()) {
        LOGI("Input %d started.", id);
    } else {
        LOGI("Error while starting input %d.", id);
    }
}

FCB_EXPORT void record_source(int id)
{
    const auto role = playback_role(id);
    if (!role) {
        LOGI("Error: unknown input %d.", id);
        return;
    }
    auto& buf = buffers.at(*role);
    buf.file.clear();
    start_recording(buf.io, id);
}

void stop_recording(obut::IOStreamHandler<oboe::AudioFormat::Float>& io_handler, const int id)
{
    LOGI("Stopping input %d...", id);
    if (io_handler.stop_input_stream()) {
        LOGI("Input %d stopped.", id);
    } else {
        LOGI("Error while stopping input %d.", id);
    }
    sync_mix();
}

FCB_EXPORT void stop_source_recording(int id)
{
    const auto role = playback_role(id);
    if (!role) {
        LOGI("Error: unknown input %d.", id);
        return;
    }
    stop_recording(buffers.at(*role).io, id);
}

void start_playback(obut::IOStreamHandler<oboe::AudioFormat::Float>& io_handler, const int id)
{
    LOGI("Starting output %d...", id);
    if (io_handler.start_output_stream()) {
        LOGI("Output %d started.", id);
    } else {
        LOGI("Error while starting output %d.", id);
    }
}

FCB_EXPORT void start_source_playback(int id)
{
    const auto role = playback_role(id);
    if (!role) {
        LOGI("Error: unknown output %d.", id);
        return;
    }
    start_playback(buffers.at(*role).io, id);
}

FCB_EXPORT void start_voice_playback(int voice)
{
    auto& out = buffers.at(BufferRole::Output);
    if (separated_audio.info.data != nullptr) {
        out.file.clear();
        const auto clip_length = separated_audio.data.size() / 2;
        out.file.write(separated_audio.data.data() + voice * clip_length, clip_length);
        start_playback(out.io, voice);
    }
}

void stop_playback(obut::IOStreamHandler<oboe::AudioFormat::Float>& io_handler, const int id)
{
    LOGI("Stopping output %d...", id);
    if (io_handler.stop_output_stream()) {
        LOGI("Output %d stopped.", id);
    } else {
        LOGI("Error while stopping output %d.", id);
    }
}

FCB_EXPORT void stop_voice_playback(int voice)
{
    auto& out = buffers.at(BufferRole::Output);
    stop_playback(out.io, voice);
    out.file.read_pos = 0;
}

FCB_EXPORT void stop_source_playback(int id)
{
    const auto role = playback_role(id);
    if (!role) {
        LOGI("Error: unknown output %d.", id);
        return;
    }
    auto& buf = buffers.at(*role);
    stop_playback(buf.io, id);
    buf.file.read_pos = 0;
}

FCB_EXPORT void separate()
{
    std::vector<int64_t> latencies;
    auto& mix = buffers.at(BufferRole::Mix);
    std::vector<float> input_audio(mix.file.size(), 0);
    mix.file.read_pos = 0;
    mix.file.read(input_audio.data(), input_audio.size());
    mix.file.read_pos = 0;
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
