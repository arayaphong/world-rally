#ifndef WRF_DOS_LE_H
#define WRF_DOS_LE_H

static int dos_call(unsigned ax, unsigned bx, unsigned cx, const void *dx)
{
    unsigned carry;
    __asm__ volatile ("int $0x21" : "+a"(ax), "+b"(bx), "+c"(cx), "+d"(dx), "=@ccc"(carry)
                      : : "memory");
    const unsigned result = ax & 0xffff;
    return carry ? -(int)result : (int)result;
}

#endif
