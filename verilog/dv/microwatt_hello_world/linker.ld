MEMORY
{
  RAM (rwx) : ORIGIN = 0x38000000, LENGTH = 4K
}

SECTIONS
{
  .text : { *(.text*) } > RAM
  .data : { *(.data*) } > RAM
  .bss  : { *(.bss*)  } > RAM
}
