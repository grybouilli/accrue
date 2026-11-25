cmake_minimum_required(VERSION 3.13)
project(alone_service LANGUAGES CXX)

add_library(alone_service SHARED alone_service.cpp)
target_compile_features(alone_service PRIVATE cxx_std_17)
target_include_directories(alone_service PRIVATE "${FCB_CPP_INCLUDE}")
target_link_libraries(alone_service PRIVATE log)
set_target_properties(alone_service PROPERTIES
  CXX_VISIBILITY_PRESET default
)