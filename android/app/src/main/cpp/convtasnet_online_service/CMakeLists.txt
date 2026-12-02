cmake_minimum_required(VERSION 3.13)
project(convtasnet_online_service LANGUAGES CXX)

include(cmake/FetchOboeUtils.cmake)
include(cmake/FetchArduous.cmake)

add_library(convtasnet_online_service SHARED convtasnet_online_service.cpp)
target_compile_features(convtasnet_online_service PRIVATE cxx_std_23)
target_compile_options(convtasnet_online_service PRIVATE
  -fexperimental-library
)
target_include_directories(convtasnet_online_service PRIVATE "${FCB_CPP_INCLUDE}")
target_link_libraries(convtasnet_online_service
  PRIVATE log
  PRIVATE oboe_utils
  PRIVATE arduous
  PRIVATE c++experimental # for std::jthread
)
set_target_properties(convtasnet_online_service PROPERTIES
  CXX_VISIBILITY_PRESET default
)
