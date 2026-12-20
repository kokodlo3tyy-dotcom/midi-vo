# CMakeLists.txt
cmake_minimum_required(VERSION 3.22)
project(MidoMazzika VERSION 0.1.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_OSX_DEPLOYMENT_TARGET "11.0" CACHE STRING "")
set(CMAKE_OSX_ARCHITECTURES "arm64;x86_64" CACHE STRING "")   # universal macOS build

include(FetchContent)
FetchContent_Declare(JUCE
    GIT_REPOSITORY https://github.com/juce-framework/JUCE.git
    GIT_TAG        8.0.4
    GIT_SHALLOW    ON)
FetchContent_MakeAvailable(JUCE)

# --- SQLite (amalgamation) ---
add_library(sqlite3 STATIC third_party/sqlite3.c)
target_include_directories(sqlite3 PUBLIC third_party)
target_compile_definitions(sqlite3 PRIVATE SQLITE_THREADSAFE=1 SQLITE_OMIT_LOAD_EXTENSION)

# --- Core engine (no GUI) ---
file(GLOB_RECURSE CORE_SOURCES CONFIGURE_DEPENDS core/*.cpp)
add_library(MidoMazzikaCore STATIC ${CORE_SOURCES})
target_include_directories(MidoMazzikaCore PUBLIC core)
target_link_libraries(MidoMazzikaCore
    PUBLIC  juce::juce_audio_basics juce::juce_audio_formats juce::juce_dsp sqlite3
    PRIVATE juce::juce_recommended_config_flags juce::juce_recommended_warning_flags)
target_compile_definitions(MidoMazzikaCore PUBLIC JUCE_USE_FLAC=1 JUCE_USE_OGGVORBIS=1)

# --- Plugin + Standalone (one target, two formats) ---
juce_add_plugin(MidoMazzika
    COMPANY_NAME              "Mido Mazzika"
    BUNDLE_ID                 "com.midomazzika.midomazzika"
    PLUGIN_MANUFACTURER_CODE  Mdmz
    PLUGIN_CODE               Mmz1
    FORMATS                   VST3 Standalone   # add AU for Logic on macOS
    PRODUCT_NAME              "Mido Mazzika"
    IS_SYNTH                  TRUE
    NEEDS_MIDI_INPUT          TRUE
    NEEDS_MIDI_OUTPUT         TRUE
    VST3_CATEGORIES           Instrument Drum
    COPY_PLUGIN_AFTER_BUILD   FALSE)        # the installer handles placement

file(GLOB_RECURSE PLUGIN_SOURCES CONFIGURE_DEPENDS plugin/*.cpp)
target_sources(MidoMazzika PRIVATE ${PLUGIN_SOURCES})
target_compile_definitions(MidoMazzika PUBLIC
    JUCE_WEB_BROWSER=0 JUCE_USE_CURL=0 JUCE_VST3_CAN_REPLACE_VST2=0)
target_link_libraries(MidoMazzika PRIVATE
    MidoMazzikaCore juce::juce_audio_utils juce::juce_gui_extra
    juce::juce_recommended_config_flags juce::juce_recommended_lto_flags)

# --- Tests ---
option(LOCALLOOP_TESTS "Build unit tests" OFF)
if (LOCALLOOP_TESTS)
    FetchContent_Declare(Catch2 GIT_REPOSITORY https://github.com/catchorg/Catch2.git GIT_TAG v3.5.4)
    FetchContent_MakeAvailable(Catch2)
    file(GLOB TEST_SOURCES tests/*.cpp)
    add_executable(MidoMazzikaTests ${TEST_SOURCES})
    target_link_libraries(MidoMazzikaTests PRIVATE MidoMazzikaCore Catch2::Catch2WithMain)
    include(CTest)
    add_test(NAME core COMMAND MidoMazzikaTests)
endif()
