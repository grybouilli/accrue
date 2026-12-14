#include "../android_log.hpp"
#include "convtasnet_processor.hpp"
#include "flutter_cpp_bridge/service_helpers.h"
#include <memory>
#include <oboe_utils/oboe_utils.hpp>

obut::SharedProcessedBuffer<float> shared_buffer((size_t)8000 * cvt_io_config.audio_in.length * 4);
std::unique_ptr<ConvtasnetProcessor> convtasnet { };

obut::IOStreamHandler<oboe::AudioFormat::Float> io_streams(
    8000, cvt_io_config.audio_in.length, shared_buffer);

void start_fn()
{
    LOGI("Starting convtasnet");
    convtasnet = std::make_unique<ConvtasnetProcessor>();
    convtasnet->start(shared_buffer);
}

void stop_fn() {
}

FCB_EXPORT void start_streams()
{

    LOGI("Starting streams...");
    if (io_streams.start_streams()) {
        LOGI("Streams started.");
    } else {
        LOGI("Error while starting streams.");
    }
}

FCB_EXPORT void stop_streams()
{
    LOGI("Stopping streams...");
    io_streams.stop_streams();
    LOGI("Streams stopped.");
}

FCB_EXPORT void select_voice(int idx)
{
    LOGI("Selecting voice %d", idx);
    convtasnet->set_selected_voice(idx);
}

FCB_EXPORT void set_io_devices(int in_id, int out_id)
{
    io_streams.set_input_device(in_id);
    io_streams.set_output_device(out_id);
}

FCB_EXPORT_STANDALONE(start_fn, stop_fn)
