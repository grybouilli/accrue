// ignore_for_file: non_constant_identifier_names

import 'dart:ffi';

import 'package:flutter_cpp_bridge/standalone_service.dart';

class ConvtasnetOffline extends StandaloneService {
  ConvtasnetOffline(super.libname) {
    set_io_devices = lib
        .lookup<NativeFunction<Void Function(Int, Int)>>('set_io_devices')
        .asFunction<void Function(int, int)>();
    start_record_source = lib
        .lookup<NativeFunction<Void Function(Int)>>('record_source')
        .asFunction<void Function(int)>();
    stop_source_recording = lib
        .lookup<NativeFunction<Void Function(Int)>>('stop_source_recording')
        .asFunction<void Function(int)>();
    start_source_playback = lib
        .lookup<NativeFunction<Void Function(Int)>>('start_source_playback')
        .asFunction<void Function(int)>();
    stop_source_playback = lib
        .lookup<NativeFunction<Void Function(Int)>>('stop_source_playback')
        .asFunction<void Function(int)>();
    start_voice_playback = lib
        .lookup<NativeFunction<Void Function(Int)>>('start_voice_playback')
        .asFunction<void Function(int)>();
    stop_voice_playback = lib
        .lookup<NativeFunction<Void Function(Int)>>('stop_voice_playback')
        .asFunction<void Function(int)>();
    separate = lib
        .lookup<NativeFunction<Void Function()>>('separate')
        .asFunction<void Function()>();
  }
  late Function set_io_devices;
  late Function start_record_source;
  late Function stop_source_recording;
  late Function start_source_playback;
  late Function start_voice_playback;
  late Function stop_voice_playback;
  late Function stop_source_playback;
  late Function separate;
}
