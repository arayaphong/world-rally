#undef HWY_TARGET_INCLUDE
#define HWY_TARGET_INCLUDE "simd_blit.cpp"
#include <hwy/foreach_target.h>
#include <hwy/highway.h>

#include "simd_blit.h"
#include <cstddef>
#include <cstdint>

HWY_BEFORE_NAMESPACE();
namespace wrf_simd {
namespace HWY_NAMESPACE {
namespace hn = hwy::HWY_NAMESPACE;

void BlitMaskedU8(uint8_t* HWY_RESTRICT dst, const uint8_t* HWY_RESTRICT src, size_t count) {
    const hn::ScalableTag<uint8_t> d;
    const size_t n = hn::Lanes(d);
    const auto zero = hn::Zero(d);
    size_t i = 0;
    for (; i + n <= count; i += n) {
        const auto s = hn::LoadU(d, src + i);
        const auto cur = hn::LoadU(d, dst + i);
        hn::StoreU(hn::IfThenElse(hn::Ne(s, zero), s, cur), d, dst + i);
    }
    for (; i < count; ++i) {
        if (src[i]) dst[i] = src[i];
    }
}

void BlendSkyU8(uint8_t* HWY_RESTRICT dst, const uint8_t* HWY_RESTRICT front,
                const uint8_t* HWY_RESTRICT back, size_t count) {
    const hn::ScalableTag<uint8_t> d;
    const size_t n = hn::Lanes(d);
    const auto zero = hn::Zero(d);
    size_t i = 0;
    for (; i + n <= count; i += n) {
        const auto f = hn::LoadU(d, front + i);
        const auto b = hn::LoadU(d, back + i);
        hn::StoreU(hn::IfThenElse(hn::Ne(f, zero), f, b), d, dst + i);
    }
    for (; i < count; ++i) {
        dst[i] = front[i] ? front[i] : back[i];
    }
}

void PaletteU8ToU32(uint32_t* HWY_RESTRICT dst, const uint8_t* HWY_RESTRICT indices,
                    const uint32_t* HWY_RESTRICT lut, size_t count) {
    const hn::ScalableTag<uint32_t> du32;
    const hn::RebindToSigned<decltype(du32)> di32;
    const hn::Rebind<uint8_t, decltype(du32)> du8;
    const size_t n = hn::Lanes(du32);
    size_t i = 0;
    for (; i + n <= count; i += n) {
        const auto idx8 = hn::LoadU(du8, indices + i);
        const auto idx32 = hn::PromoteTo(di32, idx8);
        hn::StoreU(hn::GatherIndex(du32, lut, idx32), du32, dst + i);
    }
    for (; i < count; ++i) {
        dst[i] = lut[indices[i]];
    }
}

const char* TargetNameImpl() {
    return hwy::TargetName(HWY_TARGET);
}

}  // namespace HWY_NAMESPACE
}  // namespace wrf_simd
HWY_AFTER_NAMESPACE();

#if HWY_ONCE
namespace wrf_simd {
HWY_EXPORT(BlitMaskedU8);
HWY_EXPORT(BlendSkyU8);
HWY_EXPORT(PaletteU8ToU32);
HWY_EXPORT(TargetNameImpl);

extern "C" {
void wrf_simd_blit_masked_u8(uint8_t* dst, const uint8_t* src, size_t count) {
    HWY_DYNAMIC_DISPATCH(BlitMaskedU8)(dst, src, count);
}

void wrf_simd_blend_sky_u8(uint8_t* dst, const uint8_t* front, const uint8_t* back, size_t count) {
    HWY_DYNAMIC_DISPATCH(BlendSkyU8)(dst, front, back, count);
}

void wrf_simd_palette_u8_to_u32(uint32_t* dst, const uint8_t* indices,
                                const uint32_t* lut, size_t count) {
    HWY_DYNAMIC_DISPATCH(PaletteU8ToU32)(dst, indices, lut, count);
}

const char* wrf_simd_target_name(void) {
    return HWY_DYNAMIC_DISPATCH(TargetNameImpl)();
}
}  // extern "C"
}  // namespace wrf_simd
#endif
