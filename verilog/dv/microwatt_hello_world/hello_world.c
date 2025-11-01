#include <stdint.h>
// Define memory-mapped registers
#define reg_uart_enable (*(volatile uint32_t*)0x30000008)
#define reg_uart_data   (*(volatile uint32_t*)0x30000004)

void main() {
    // Enable the UART
    reg_uart_enable = 1;

    // Write "Hello!\n"
    char *str = "Hello!\n";
    while (*str) {
        reg_uart_data = *str++;
    }
}
