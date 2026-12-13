#include <stdint.h>
#include "hiscore_scene.h"

extern int run_decoder(uint8_t *, unsigned);
extern void run_mixer(void);
extern void emit(uint8_t *image, const void *bytes, unsigned count);

static void report(uint8_t *im, unsigned value)
{
    emit(im, &value, 4);
}

static void modules(uint8_t *im)
{
    uint8_t data[4400] = {0};
    *word(data,1080) = 0x2e4b2e4d;
    data[950] = 7;
    data[952] = 2;
    for (unsigned i=0; i<31; ++i) {
        uint8_t *e=data+20+30*i;
        e[23]=i+1; e[24]=i; e[25]=64-i;
        e[27]=i%3; e[29]=i%8;
    }
    im[0x39883]=0;
    for (unsigned first=1; first<=33; first+=32) {
        report(im,run_decoder(data,first));
        for (unsigned slot=first; slot<first+31; ++slot) {
            report(im,*word(im,0x39b4c+4*slot)-(uintptr_t)data);
            report(im,*word(im,0x39c4c+4*slot));
            report(im,*word(im,0x39d4c+4*slot));
            report(im,*word(im,0x39e4c+4*slot));
            report(im,im[0x39f4c+slot]);
            report(im,im[0x39f8c+slot]);
        }
    }
    report(im,im[0x398c4]); report(im,im[0x39946]);
    emit(im,im+0x398c6,128);
    for (unsigned i=0;i<3;++i)
        report(im,*word(im,0x39948+4*i)-(uintptr_t)data);
    data[1080]=0;
    report(im,run_decoder(data,1)); report(im,run_decoder(data,33));
}

static void mixers(uint8_t *im)
{
    uint8_t pcm[128], samples[256];
    for (unsigned i=0;i<256;++i) samples[i]=i*13+63;
    /* The game indexes a gain row by replacing AL with the raw sample byte. */
    *word(im,0x39895)=100;
    *word(im,0x39899)=100;
    for(unsigned i=0;i<65*256;++i) im[0x3a400+i]=i*7+(i>>8);
    *word(im,0x38f38)=(uintptr_t)pcm;
    *word(im,0x38f3c)=48;
    *word(im,0x3989d)=0;
    for(unsigned card=0x21;card<=0x22;++card) {
        im[0x39883]=card;
        for(unsigned n=0;n<8;++n) {
            unsigned voices = 1u << (n%4);
            *word(im,0x398a1)=voices;
            for(unsigned i=0;i<sizeof(pcm);++i) pcm[i]=0xa5;
            for(unsigned v=0;v<voices;++v) {
                uint8_t *c=im+0x3a014+74*v;
                unsigned slot=33+v, index=4*slot;
                *word(im,0x39b4c+index)=(uintptr_t)samples;
                *word(im,0x39c4c+index)=240;
                *word(im,0x39d4c+index)=n==6 ? 12 : 0;
                *word(im,0x39e4c+index)=n==6 ? 200 : 0;
                c[0]=n!=1; c[2]=slot; c[0xc]=0;
                c[0x14]=64-v; c[0x1a]=64;
                *word(c,4)=n==4 ? 41 : 3*v+4;
                *word(c,8)=n>=4 ? 39 : 240;
                *word(c,0x10)=n==0 ? 0 : 0x154ab;
            }
            run_mixer();
            emit(im,pcm,sizeof(pcm));
            emit(im,im+0x38f40,96);
            for(unsigned v=0;v<voices;++v) {
                uint8_t *c=im+0x3a014+74*v;
                report(im,c[0]); report(im,c[0xc]); report(im,*word(c,4)); report(im,*word(c,8));
            }
        }
    }
}

void sound_cases(uint8_t *im)
{
    modules(im);
    mixers(im);
}
