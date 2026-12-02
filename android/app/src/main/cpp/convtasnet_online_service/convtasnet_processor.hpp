#pragma once

#include <arduous/api/arduous_model_io_config.hpp>
#include <arduous/api/arduous_plugin_api.hpp>
#include <arduous/models/convtasnet/streamable_convtasnet.hpp>
#include <arduous/utils/time_utils.hpp>
#include <oboe_utils/oboe_utils.hpp>
#include <oboe_utils/processor.hpp>
#include <ort_utils/ort_utils.hpp>
#include <vector>

static const arduous::ModelIOConfig cvt_io_config = {
    .audio_in = { .channels = 1, .length = 128, .layout = arduous::ChannelLayout::Interleaved },
    .audio_out = { .channels = 2, .length = 128, .layout = arduous::ChannelLayout::Planar }
};

class ConvtasnetProcessor : public obut::Processor<float> {
public:
    ConvtasnetProcessor()
        : obut::Processor<float>((size_t)cvt_io_config.audio_in.length, (size_t)cvt_io_config.audio_in.length * 4)
        , _selected_voice_index { 0 }
        , _output_buffer_memory(cvt_io_config.audio_out.channels * cvt_io_config.audio_out.length, 0)
        , _session { "/data/local/tmp/arduous/models/convtasnet/streamable_B_bn_baseline_with_l1.onnx", "QNN", {
                                                                                                                   { "backend_path", "libQnnHtp.so" },
                                                                                                                   { "htp_performance_mode", "burst" },
                                                                                                                   { "htp_graph_finalization_optimization_mode", "3" },
                                                                                                                   { "enable_htp_fp16_precision", "0" },
                                                                                                                   { "qnn_context_priority", "high" },
                                                                                                               } }
        , _convtasnet { _session.session(), cvt_io_config }
    {
        LOGI("Constructing ConvtasnetProcessor");
        _convtasnet_output_buffer.data = _output_buffer_memory.data();
        _convtasnet_output_buffer.capacity_frames = _output_buffer_memory.size();
        _convtasnet_output_buffer.frames_written = 0;
        _convtasnet_output_buffer.channels = 1;
        _convtasnet_output_buffer.sample_rate = 8000;
        _convtasnet_output_buffer.layout = arduous::ChannelLayout::Planar;

        _convtasnet_input_buffer.data = 0;
        _convtasnet_input_buffer.frames = cvt_io_config.audio_in.length;
        _convtasnet_input_buffer.channels = cvt_io_config.audio_in.channels;
        _convtasnet_input_buffer.sample_rate = 8000;
        _convtasnet_input_buffer.layout = cvt_io_config.audio_in.layout;
    }

    void set_selected_voice(const size_t idx)
    {
        _selected_voice_index = idx % 2;
    }

protected:
    virtual void do_process(std::span<float> samples) override
    {
        static int cb_count = 0;
        auto b = tic();
        _convtasnet_input_buffer.data = samples.data();
        _convtasnet_input_buffer.frames = samples.size();
        auto bb = tic();
        _convtasnet.process(_convtasnet_input_buffer, _convtasnet_output_buffer);
        auto ee = toc(bb);
        std::memcpy(
            samples.data(),
            _convtasnet_output_buffer.data + _selected_voice_index * samples.size(),
            samples.size() * sizeof(float));
        auto e = toc(b);
        if (cb_count % 100 == 0)
            LOGI("Latency: %dms (%d)", e, ee);
        cb_count++;
    }

private:
    std::atomic<size_t> _selected_voice_index;
    arduous::ArduousInputView _convtasnet_input_buffer;
    arduous::ArduousOutputView _convtasnet_output_buffer;
    std::vector<float> _output_buffer_memory;
    OrtSessionHandler _session;
    arduous::StreamableConvtasnet _convtasnet;
};