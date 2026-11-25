#include "../android_log.hpp"
#include "flutter_cpp_bridge/service_helpers.h"
#include <memory>
#include <oboe_utils/oboe_utils.hpp>
#include "convtasnet_streamer.hpp"

FCB_EXPORT_STANDALONE_NOOP()

ConvtasnetStreamer io_streams(8000, 128, 4);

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
    io_streams.set_selected_voice(idx);
}
