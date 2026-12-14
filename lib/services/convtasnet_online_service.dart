// ignore_for_file: non_constant_identifier_names

import 'dart:ffi';

import 'package:flutter_cpp_bridge/standalone_service.dart';

class ConvtasnetOnline extends StandaloneService {
  ConvtasnetOnline(super.libname) {
    set_io_devices = lib
        .lookup<NativeFunction<Void Function(Int, Int)>>('set_io_devices')
        .asFunction<void Function(int, int)>();
    select_voice = lib
        .lookup<NativeFunction<Void Function(Int)>>('select_voice')
        .asFunction<void Function(int)>();
    start_streams = lib
        .lookup<NativeFunction<Void Function()>>('start_streams')
        .asFunction<void Function()>();
    stop_streams = lib
        .lookup<NativeFunction<Void Function()>>('stop_streams')
        .asFunction<void Function()>();
  }
  late Function set_io_devices;
  late Function select_voice;
  late Function start_streams;
  late Function stop_streams;
}
