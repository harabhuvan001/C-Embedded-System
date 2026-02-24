#include "platform/platform.h"

static volatile unsigned int g_tick_counter = 0U;

void platform_init(void) {
  g_tick_counter = 0U;
}

void platform_tick(void) {
  g_tick_counter = g_tick_counter + 1U;
}

unsigned int platform_counter(void) {
  return g_tick_counter;
}
