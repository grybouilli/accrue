cmake_minimum_required(VERSION 3.13)
project(services LANGUAGES CXX)

set(FCB_CPP_INCLUDE
  "${CMAKE_SOURCE_DIR}/../../../../../linux/flutter/ephemeral/.plugin_symlinks/flutter_cpp_bridge/linux/include"
)

add_subdirectory(alone_service)
add_subdirectory(convtasnet_online_service)