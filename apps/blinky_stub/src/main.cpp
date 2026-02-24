#include "platform/platform.h"

int main(void) {
  platform_init();

  for (;;) {
    platform_tick();
  }

  return 0;
}
