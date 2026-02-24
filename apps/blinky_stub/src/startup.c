#include <stdint.h>

extern int main(void);

extern uint32_t _estack;
extern uint32_t _sidata;
extern uint32_t _sdata;
extern uint32_t _edata;
extern uint32_t _sbss;
extern uint32_t _ebss;

void Reset_Handler(void);
void Default_Handler(void);
void Runtime_Init(void);

__attribute__((section(".isr_vector")))
const uintptr_t g_vectors[] = {
  (uintptr_t)&_estack,
  (uintptr_t)Reset_Handler,
  (uintptr_t)Default_Handler,
  (uintptr_t)Default_Handler,
  (uintptr_t)Default_Handler,
  (uintptr_t)Default_Handler,
  (uintptr_t)Default_Handler,
  0U,
  0U,
  0U,
  0U,
  (uintptr_t)Default_Handler,
  (uintptr_t)Default_Handler,
  0U,
  (uintptr_t)Default_Handler,
  (uintptr_t)Default_Handler
};

__attribute__((naked, noreturn))
void Reset_Handler(void) {
  __asm volatile(
    "ldr r0, =_estack\n"
    "msr msp, r0\n"
    "bl Runtime_Init\n"
    "b .\n"
  );
}

__attribute__((noinline))
void Runtime_Init(void) {
  uint32_t *src = &_sidata;
  uint32_t *dst = &_sdata;
  while (dst < &_edata) {
    *dst++ = *src++;
  }

  dst = &_sbss;
  while (dst < &_ebss) {
    *dst++ = 0U;
  }

  (void)main();
  while (1) {
  }
}

__attribute__((noreturn))
void Default_Handler(void) {
  while (1) {
  }
}
