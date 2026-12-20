// plugin/PluginProcessor.cpp
#include "PluginProcessor.h"

// JUCE بتنادي الدالة دي عشان تعمل نسخة من البلاجين (VST3 أو Standalone)
juce::AudioProcessor* JUCE_CALLTYPE createPluginFilter()
{
    return new LocalLoopProcessor();
}
