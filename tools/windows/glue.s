.text
.globl __chkstk
__chkstk:
  jmp ___chkstk_ms
.data
.globl _fltused
_fltused: .long 0x9875
.weak __image_base__
.set __image_base__, __ImageBase
