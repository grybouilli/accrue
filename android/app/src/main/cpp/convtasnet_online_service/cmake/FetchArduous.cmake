include(FetchContent)

set(ARDUOUS_AS_HEADER_ONLY ON)
set(ONNX_USE_QNN ON)
set(ORT_UTILS_USE_QNN_EP_PLUGIN ON)
set(ORT_UTILS_QNN_EP_PLUGIN_PATH libonnxruntime_providers_qnn.so)
set(BUILD_TESTING OFF)
FetchContent_Declare(
    arduous
    GIT_REPOSITORY https://github.com/grybouilli/arduous
    GIT_TAG main
)

FetchContent_MakeAvailable(arduous)

