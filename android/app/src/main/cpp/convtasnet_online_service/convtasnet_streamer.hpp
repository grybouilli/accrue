#pragma once

#include <oboe_utils/oboe_utils.hpp>
#include "convtasnet_player.hpp"

class ConvtasnetStreamer : public obut::IOStreamHandler<oboe::AudioFormat::Float, obut::Recorder, ConvtasnetPlayer>
{
public:
    ConvtasnetStreamer(const int32_t dsp_sample_rate, const int32_t dsp_buffer_size,
        const size_t ring_buffer_scale = 2)
        : obut::IOStreamHandler<oboe::AudioFormat::Float, obut::Recorder, ConvtasnetPlayer>(dsp_sample_rate, dsp_buffer_size, ring_buffer_scale) {

        }

        void set_selected_voice(const size_t idx)
        {
            m_player.set_selected_voice(idx);
        }
};