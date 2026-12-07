#include <stdint.h>

extern "C" int main() {
    volatile uint32_t a = 5;
    volatile uint32_t b = 7;
    volatile uint32_t suma = a + b;
    volatile uint32_t resultado = suma + 0;

    while (1) {
    }
}